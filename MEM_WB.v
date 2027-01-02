module MEM_WB (

     input clk,
     input reset,

     // Control signals from MEM
     input RegWrite_in,
     input MemtoReg_in,
     input is_swi_in,
     input is_pmc_in,
     input is_jmn_in,

     // Data from MEM
     input [31:0] mem_data_in,
     input [31:0] alu_res_in,
     input [31:0] swi_result_in,
     input [31:0] jump_from_mem_in,
     input [4:0] write_reg_in,

     // Outputs
     output reg RegWrite,
     output reg MemtoReg,
     output reg is_swi,
     output reg is_pmc,
     output reg is_jmn,

     output reg [31:0] mem_data,
     output reg [31:0] alu_res,
     output reg [31:0] swi_result,
     output reg [31:0] jump_from_mem,
     output reg [4:0] write_reg
);

     always @(posedge clk) begin
         if (reset) begin
             // Reset control signals
             RegWrite <= 1'b0;
                MemtoReg <= 1'b0;
                is_swi <= 1'b0;
                is_pmc <= 1'b0;
                is_jmn <= 1'b0;

                // Reset data
                mem_data <= 32'b0;
                alu_res <= 32'b0;
                swi_result <= 32'b0;
                jump_from_mem <= 32'b0;
                write_reg <= 5'b0;
          end
          else begin
              // Pass through control signals
              RegWrite <= RegWrite_in;
              MemtoReg <= MemtoReg_in;
              is_swi <= is_swi_in;
              is_pmc <= is_pmc_in;
              is_jmn <= is_jmn_in;

                // Pass through data
                mem_data <= mem_data_in;
                alu_res <= alu_res_in;
                swi_result <= swi_result_in;
                jump_from_mem <= jump_from_mem_in;
                write_reg <= write_reg_in;
          end
    end

endmodule
