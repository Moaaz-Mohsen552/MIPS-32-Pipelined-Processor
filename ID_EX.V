module ID_EX (
    input clk,
    input reset,
    input flush,

     // Data inputs
     input [31:0] pc4_in,
input [31:0] rd1_in,
input [31:0] rd2_in,
input [31:0] imm_in,
input [31:0] jump_target_in,

// Register inputs
input [4:0] rs_in,
input [4:0] rt_in,
input [4:0] rd_in,

// Instruction fields
input [5:0] opcode_in,
input [5:0] funct_in,

// Control signals from ID
input RegWrite_in,
input MemRead_in,
input MemWrite_in,
input MemtoReg_in,
input Branch_in,
input ALUSrc_in,
input [1:0] RegDst_in,
input [1:0] Jump_in,
input sign_ext_in,
input is_swi_in,
input is_pmc_in,
input is_jmn_in,
input sel_mux2_in,
input sel_mux3_in,

// Outputs
output reg [31:0] pc4,
output reg [31:0] rd1,
output reg [31:0] rd2,
output reg [31:0] imm,
output reg [31:0] jump_target,

output reg [4:0] rs,
output reg [4:0] rt,
output reg [4:0] rd,

output reg [5:0] opcode,
output reg [5:0] funct,

output reg RegWrite,
     output reg MemRead,
     output reg MemWrite,
     output reg MemtoReg,
     output reg Branch,
     output reg ALUSrc,
     output reg [1:0] RegDst,
     output reg [1:0] Jump,
     output reg sign_ext,
     output reg is_swi,
     output reg is_pmc,
     output reg is_jmn,
     output reg sel_mux2,
     output reg sel_mux3
);

     always @(posedge clk) begin
         if (reset || flush) begin
             // Reset data paths
             pc4 <= 32'b0;
             rd1 <= 32'b0;
             rd2 <= 32'b0;
             imm <= 32'b0;
             jump_target <= 32'b0;

            rs <= 5'b0;
            rt <= 5'b0;
            rd <= 5'b0;

            opcode <= 6'b0;
            funct <= 6'b0;

            // Reset control signals
            RegWrite <= 1'b0;
            MemRead <= 1'b0;
            MemWrite <= 1'b0;
            MemtoReg <= 1'b0;
            Branch <= 1'b0;
            ALUSrc <= 1'b0;
            RegDst <= 2'b00;
            Jump <= 2'b00;
            sign_ext <= 1'b0;
            is_swi <= 1'b0;
            is_pmc <= 1'b0;
            is_jmn <= 1'b0;
            sel_mux2 <= 1'b0;
                sel_mux3 <= 1'b0;
          end
          else begin
              // Pass through data
              pc4 <= pc4_in;
              rd1 <= rd1_in;
              rd2 <= rd2_in;
              imm <= imm_in;
              jump_target <= jump_target_in;

                rs <= rs_in;
                rt <= rt_in;
                rd <= rd_in;

                opcode <= opcode_in;
                funct <= funct_in;

                // Pass through control signals
                RegWrite <= RegWrite_in;
                MemRead <= MemRead_in;
                MemWrite <= MemWrite_in;
                MemtoReg <= MemtoReg_in;
                Branch <= Branch_in;
                ALUSrc <= ALUSrc_in;
                RegDst <= RegDst_in;
                Jump <= Jump_in;
                sign_ext <= sign_ext_in;
                is_swi <= is_swi_in;
                is_pmc <= is_pmc_in;
                is_jmn <= is_jmn_in;
                sel_mux2 <= sel_mux2_in;
                sel_mux3 <= sel_mux3_in;
          end
    end

endmodule
