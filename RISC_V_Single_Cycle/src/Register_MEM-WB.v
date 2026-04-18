/******************************************************************
* Description
* Registro MEM/WB del pipeline. Se encarga de guardar las señales y
* datos del estado actual de MEM para pasarlos a la etapa de WB
******************************************************************/
module Register_MEM_WB
(
	input clk,
	input reset,

	// Control inputs
	input reg_write_mem,
	input mem_to_reg_mem,
		
	// Data inputs
	input [31:0] read_data_mem,
	input [31:0] alu_result_mem,
	input [4:0] write_register_mem,
	
	// Control outputs
	output reg reg_write_wb_o,
	output reg mem_to_reg_wb_o,
	output reg [31:0] read_data_wb_o,
	output reg [31:0] alu_result_wb_o,
	output reg [4:0] write_register_wb_o
);

always@(posedge clk or negedge reset) begin
	if(reset == 0) begin
		reg_write_wb_o <= 0;
		mem_to_reg_wb_o <= 0;
		read_data_wb_o <= 32'b0;
		alu_result_wb_o <= 32'b0;
		write_register_wb_o <= 5'b0;
	end else begin
		reg_write_wb_o <= reg_write_mem;
		mem_to_reg_wb_o <= mem_to_reg_mem;
		read_data_wb_o <= read_data_mem;
		alu_result_wb_o <= alu_result_mem;
		write_register_wb_o <= write_register_mem;	
	end
	
end

endmodule
