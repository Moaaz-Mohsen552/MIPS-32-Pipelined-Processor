// Self-checking testbench for the pipelined processor.
// Each program runs on the RTL and on an instruction-level reference model;
// all 32 registers and all 256 data-memory words are then compared.
`timescale 1ns/1ps
module tb_random;
    localparam PROGS = 2000, LEN = 60, END = 200;   // word address of the final "j self"
    reg clk = 0, reset = 1;
    wire [31:0] pc, ir; wire stall; wire [1:0] fa, fb;
    top_processor_pipelined_with_hazards uut (.clk(clk), .reset(reset), .pc_out_debug(pc),
        .current_instr_debug(ir), .stall_debug(stall), .forwardA_debug(fa), .forwardB_debug(fb));
    always #5 clk = ~clk;

    reg [31:0] R [0:31], M [0:255];
    reg [31:0] mpc, I, a, b, simm, t;
    integer p, k, n, steps, errors = 0, seed = 32'd2300399, bad;
    integer cnt [0:13], total [0:13];
    integer n_stall = 0, n_fwd_mem = 0, n_fwd_wb = 0, n_taken = 0, n_ntaken = 0, n_cycles = 0;

    function [4:0] rr(input integer x); rr = ($random(seed) & 7); endfunction
    function [31:0] ity(input [5:0] op, input [4:0] rs, input [4:0] rt, input [15:0] im); ity = {op, rs, rt, im}; endfunction
    function [31:0] rty(input [4:0] rs, input [4:0] rt, input [4:0] rd, input [5:0] f); rty = {6'd0, rs, rt, rd, 5'd0, f}; endfunction

    always @(posedge clk) if (!reset) begin
        n_cycles = n_cycles + 1;
        if (stall) n_stall = n_stall + 1;
        if (fa == 2'b10 || fb == 2'b10) n_fwd_mem = n_fwd_mem + 1;
        if (fa == 2'b01 || fb == 2'b01) n_fwd_wb = n_fwd_wb + 1;
        if (uut.IDEX_Branch) begin if (uut.branch_taken_EX) n_taken = n_taken + 1; else n_ntaken = n_ntaken + 1; end
    end

    task build;   // random program: few registers, so hazards are frequent; control flow only goes forward
        begin
            for (k = 0; k < 256; k = k + 1) uut.IM.mem[k] = {6'b000010, 26'd200};
            k = 0;
            while (k < LEN) begin
                n = $random(seed) & 15;
                case (n)
                    0: uut.IM.mem[k] = rty(rr(0), rr(0), rr(0), 6'b100000);
                    1: uut.IM.mem[k] = rty(rr(0), rr(0), rr(0), 6'b100010);
                    2: uut.IM.mem[k] = rty(rr(0), rr(0), rr(0), 6'b100100);
                    3: uut.IM.mem[k] = rty(rr(0), rr(0), rr(0), 6'b100101);
                    4: uut.IM.mem[k] = rty(rr(0), rr(0), rr(0), 6'b101010);
                    5, 6: uut.IM.mem[k] = ity(6'b001000, rr(0), rr(0), $random(seed));
                    7: uut.IM.mem[k] = ity(6'b001100, rr(0), rr(0), $random(seed));
                    8, 9: uut.IM.mem[k] = ity(6'b100011, rr(0), rr(0), ($random(seed) & 16'h00fc));
                    10: uut.IM.mem[k] = ity(6'b101011, rr(0), rr(0), ($random(seed) & 16'h00fc));
                    11: uut.IM.mem[k] = ity(6'b100010, rr(0), rr(0), ($random(seed) & 16'h00fc));
                    12: uut.IM.mem[k] = ity(6'b000100, rr(0), rr(0), ($random(seed) & 3));
                    13: uut.IM.mem[k] = {6'b000010, 26'd0} | (k + 1 + ($random(seed) & 3));
                    14: begin  // target to memory, then jmn; the gap lets the load of the target follow the store closely
                        uut.IM.mem[k]   = ity(6'b001000, 5'd0, 5'd8, (k + 3 + ($random(seed) & 3)) * 4);
                        uut.IM.mem[k+1] = ity(6'b101011, 5'd0, 5'd8, 16'h0200);
                        uut.IM.mem[k+2] = ity(6'b100001, 5'd0, $random(seed), 16'h0200);
                        k = k + 2; end
                    15: begin  // pmc (r9), imm(rs)
                        uut.IM.mem[k]   = ity(6'b001000, 5'd0, 5'd8, (k + 4 + ($random(seed) & 3)) * 4);
                        uut.IM.mem[k+1] = ity(6'b001000, 5'd0, 5'd9, 16'h0204);
                        uut.IM.mem[k+2] = ity(6'b101011, 5'd9, 5'd8, 16'h0000);
                        uut.IM.mem[k+3] = ity(6'b100000, rr(0), 5'd9, ($random(seed) & 16'h00fc));
                        k = k + 3; end
                endcase
                k = k + 1;
            end
        end
    endtask

    task model;   // instruction-level reference
        begin
            for (k = 0; k < 32; k = k + 1) R[k] = 0;
            for (k = 0; k < 256; k = k + 1) M[k] = 0;
            for (k = 0; k < 14; k = k + 1) cnt[k] = 0;
            mpc = 0; steps = 0;
            while (mpc[9:2] != END && steps < 400) begin
                I = uut.IM.mem[mpc[9:2]]; a = R[I[25:21]]; b = R[I[20:16]];
                simm = {{16{I[15]}}, I[15:0]}; t = a + simm; steps = steps + 1; mpc = mpc + 4;
                case (I[31:26])
                    6'b000000: case (I[5:0])
                        6'b100000: begin R[I[15:11]] = a + b; cnt[0] = cnt[0] + 1; end
                        6'b100010: begin R[I[15:11]] = a - b; cnt[1] = cnt[1] + 1; end
                        6'b100100: begin R[I[15:11]] = a & b; cnt[2] = cnt[2] + 1; end
                        6'b100101: begin R[I[15:11]] = a | b; cnt[3] = cnt[3] + 1; end
                        6'b101010: begin R[I[15:11]] = ($signed(a) < $signed(b)); cnt[4] = cnt[4] + 1; end
                    endcase
                    6'b001000: begin R[I[20:16]] = t; cnt[5] = cnt[5] + 1; end
                    6'b001100: begin R[I[20:16]] = a & {16'd0, I[15:0]}; cnt[6] = cnt[6] + 1; end
                    6'b100011: begin R[I[20:16]] = M[t[9:2]]; cnt[7] = cnt[7] + 1; end
                    6'b101011: begin M[t[9:2]] = b; cnt[8] = cnt[8] + 1; end
                    6'b000100: begin if (a == b) mpc = mpc + (simm << 2); cnt[9] = cnt[9] + 1; end
                    6'b000010: begin mpc = {mpc[31:28], I[25:0], 2'b00}; cnt[10] = cnt[10] + 1; end
                    6'b100001: begin mpc = M[t[9:2]]; cnt[11] = cnt[11] + 1; end
                    6'b100010: begin M[t[9:2]] = b; R[I[25:21]] = t; cnt[12] = cnt[12] + 1; end
                    6'b100000: begin a = mpc; mpc = M[b[9:2]]; M[t[9:2]] = a; cnt[13] = cnt[13] + 1; end
                endcase
                R[0] = 0;
            end
        end
    endtask

    initial begin
        for (k = 0; k < 14; k = k + 1) total[k] = 0;
        for (p = 0; p < PROGS; p = p + 1) begin
            reset = 1; steps = 1000;
            while (steps >= 400) begin build; model; end   // keep only programs that reach the end
            for (k = 0; k < 256; k = k + 1) uut.DM.mem[k] = 0;
            repeat (3) @(negedge clk); reset = 0;
            repeat (5 * steps + 20) @(negedge clk);
            bad = 0;
            for (k = 0; k < 14; k = k + 1) total[k] = total[k] + cnt[k];
            for (k = 0; k < 32; k = k + 1) if (uut.RF.regs[k] !== R[k]) bad = bad + 1;
            for (k = 0; k < 256; k = k + 1) if (uut.DM.mem[k] !== M[k]) bad = bad + 1;
            if (bad) begin errors = errors + 1; if (errors <= 5) $display("program %0d: %0d mismatches, %0d instructions", p, bad, steps); end
        end
        $display("programs %0d, failed %0d", PROGS, errors);
        $display("executed: add %0d sub %0d and %0d or %0d slt %0d addi %0d andi %0d lw %0d sw %0d beq %0d j %0d jmn %0d swi %0d pmc %0d",
            total[0],total[1],total[2],total[3],total[4],total[5],total[6],total[7],total[8],total[9],total[10],total[11],total[12],total[13]);
        $display("cycles with: stall %0d, forward from EX/MEM %0d, forward from MEM/WB %0d, branch taken %0d, not taken %0d", n_stall, n_fwd_mem, n_fwd_wb, n_taken, n_ntaken);
        $finish;
    end
endmodule
