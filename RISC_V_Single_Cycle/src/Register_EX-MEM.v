/******************************************************************
* Description
* Registro MEM/WB del pipeline. Se encarga de guardar las señales y
* datos del estado actual de MEM para pasarlos a la etapa de WB
******************************************************************/
module Register_EX_MEM
(
	input clk,
	input reset,
	input flush,

	// Control inputs
	input reg_write_ex,
	input mem_to_reg_ex,
	input mem_write_ex,
	input mem_read_ex,
	input branch_ex,
		
	// Data inputs
	input [31:0] pc_branch_ex,
	input [31:0] read_data_2_ex,
	input [31:0] alu_result_ex,
	input [4:0] write_register_ex,
	
	// Outputs
	output reg reg_write_mem_o,
	output reg mem_to_reg_mem_o,
	output reg mem_write_mem_o,
	output reg mem_read_mem_o,
	output reg branch_mem_o,
	output reg [31:0] pc_branch_mem_o,
	output reg [31:0] read_data_2_mem_o,
	output reg [31:0] alu_result_mem_o,
	output reg [4:0] write_register_mem_o
);

always@(posedge clk or negedge reset) begin
	if(reset == 0) begin
		reg_write_mem_o <= 0;
		mem_to_reg_mem_o <= 0;
		mem_write_mem_o <= 0;
		mem_read_mem_o <= 0;
		branch_mem_o <= 0;
		pc_branch_mem_o <= 32'b0;
		read_data_2_mem_o <= 32'b0;
		alu_result_mem_o <= 32'b0;
		write_register_mem_o <= 5'b0;
	end else begin
		if(flush) begin
		reg_write_mem_o <= 0;
		mem_to_reg_mem_o <= 0;
		mem_write_mem_o <= 0;
		mem_read_mem_o <= 0;
		branch_mem_o <= 0;
		pc_branch_mem_o <= 32'b0;
		read_data_2_mem_o <= 32'b0;
		alu_result_mem_o <= 32'b0;
		write_register_mem_o <= 5'b0;
		end else begin
		reg_write_mem_o <= reg_write_ex;
		mem_to_reg_mem_o <= mem_to_reg_ex;
		mem_write_mem_o <= mem_write_ex;
		mem_read_mem_o <= mem_read_ex;
		branch_mem_o <= branch_ex;
		pc_branch_mem_o <= pc_branch_ex;
		read_data_2_mem_o <= read_data_2_ex;
		alu_result_mem_o <= alu_result_ex;
		write_register_mem_o <= write_register_ex;	
	end
end	
end

endmodule
