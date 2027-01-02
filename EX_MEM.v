module EX_MEM (
    input clk,
    input reset,
     // Control signals from EX
     input RegWrite_in,
     input MemRead_in,
     input MemWrite_in,
     input MemtoReg_in,
     input Branch_in,
     input [1:0] Jump_in,
     input is_swi_in,
     input is_pmc_in,
     input is_jmn_in,
     input sel_mux2_in,
     input sel_mux3_in,

     // Data from EX
     input [31:0] alu_res_in,
     input [31:0] rd2_in,
     input [31:0] branch_target_in,
     input [31:0] swi_result_in,
     input [31:0] jump_target_in,
     input [31:0] pc4_in,
     input [4:0] write_reg_in,

     // Outputs
     output reg RegWrite,
     output reg MemRead,
     output reg MemWrite,
     output reg MemtoReg,
     output reg Branch,
     output reg [1:0] Jump,
     output reg is_swi,
     output reg is_pmc,
     output reg is_jmn,
     output reg sel_mux2,
     output reg sel_mux3,

     output reg [31:0] alu_res,
     output reg [31:0] rd2,
     output reg [31:0] branch_target,
     output reg [31:0] swi_result,
     output reg [31:0] jump_target,
     output reg [31:0] pc4,
     output reg [4:0] write_reg
);

     always @(posedge clk) begin
if (reset) begin
    // Reset control signals
    RegWrite <= 1'b0;
    MemRead <= 1'b0;
    MemWrite <= 1'b0;
    MemtoReg <= 1'b0;
    Branch <= 1'b0;
    Jump <= 2'b00;
    is_swi <= 1'b0;
    is_pmc <= 1'b0;
    is_jmn <= 1'b0;
    sel_mux2 <= 1'b0;
    sel_mux3 <= 1'b0;

   // Reset data
   alu_res <= 32'b0;
   rd2 <= 32'b0;
   branch_target <= 32'b0;
   swi_result <= 32'b0;
   jump_target <= 32'b0;
   pc4 <= 32'b0;
   write_reg <= 5'b0;
end
else begin
    // Pass through control signals
    RegWrite <= RegWrite_in;
    MemRead <= MemRead_in;
    MemWrite <= MemWrite_in;
    MemtoReg <= MemtoReg_in;
    Branch <= Branch_in;
    Jump <= Jump_in;
    is_swi <= is_swi_in;
    is_pmc <= is_pmc_in;
    is_jmn <= is_jmn_in;
    sel_mux2 <= sel_mux2_in;
    sel_mux3 <= sel_mux3_in;

   // Pass through data
   alu_res <= alu_res_in;
   rd2 <= rd2_in;
   branch_target <= branch_target_in;
   swi_result <= swi_result_in;
   jump_target <= jump_target_in;
   pc4 <= pc4_in;
   write_reg <= write_reg_in;
           end
     end

endmodule
