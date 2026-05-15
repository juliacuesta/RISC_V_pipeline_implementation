/******************************************************************
* Description
* Registro ID/EX del pipeline. Se encarga de guardar las señales y
* datos del estado actual de ID para pasarlos a la etapa de EX
******************************************************************/
module Register_ID_EX
(
	input clk,
	input reset,
	input flush,

	// Control inputs
	input reg_write_id,
	input mem_to_reg_id,
	input mem_write_id,
	input mem_read_id,
	input alu_src1_id,
	input alu_src2_id,
	input jalr_id,
	input [2:0] alu_op_id,

	// Data inputs
	input [31:0] pc_id,
	input [31:0] read_data_1_id,
	input [31:0] read_data_2_id,
	input [31:0] immediate_id,
	input [4:0] read_register_1_id,
	input [4:0] read_register_2_id,
	input [4:0] write_register_id,
	input [2:0] funct3_id,
	input funct7_id,
	input funct7_ext_id,

	// Control outputs
	output reg reg_write_ex_o,
	output reg mem_to_reg_ex_o,
	output reg mem_write_ex_o,
	output reg mem_read_ex_o,
	output reg alu_src1_ex_o,
	output reg alu_src2_ex_o,
	output reg jalr_ex_o,
	output reg [2:0] alu_op_ex_o,

	// Data outputs
	output reg [31:0] pc_ex_o,
	output reg [31:0] read_data_1_ex_o,
	output reg [31:0] read_data_2_ex_o,
	output reg [31:0] immediate_ex_o,
	output reg [4:0] read_register_1_ex_o,
	output reg [4:0] read_register_2_ex_o,
	output reg [4:0] write_register_ex_o,
	output reg [2:0] funct3_ex_o,
	output reg funct7_ex_o,
	output reg funct7_ext_ex_o
);

always@(posedge clk or negedge reset) begin

	if(reset == 0) begin
		reg_write_ex_o <= 0;
		mem_to_reg_ex_o <= 0;
		mem_write_ex_o <= 0;
		mem_read_ex_o <= 0;
		alu_src1_ex_o <= 0;
		alu_src2_ex_o <= 0;
		jalr_ex_o <= 0;
		alu_op_ex_o <= 3'b0;
		pc_ex_o <= 32'b0;
		read_data_1_ex_o <= 32'b0;
		read_data_2_ex_o <= 32'b0;
		immediate_ex_o <= 32'b0;
	   read_register_1_ex_o <= 5'b0;
		read_register_2_ex_o <= 5'b0;
		write_register_ex_o <= 5'b0;
		funct3_ex_o <= 3'b0;
		funct7_ex_o <= 0;
		funct7_ext_ex_o <= 0;
	end else begin
		if(flush) begin
		reg_write_ex_o <= 0;
		mem_to_reg_ex_o <= 0;
		mem_write_ex_o <= 0;
		mem_read_ex_o <= 0;
		alu_src1_ex_o <= 0;
		alu_src2_ex_o <= 0;
		jalr_ex_o <= 0;
		alu_op_ex_o <= 3'b0;
		pc_ex_o <= 32'b0;
		read_data_1_ex_o <= 32'b0;
		read_data_2_ex_o <= 32'b0;
		immediate_ex_o <= 32'b0;
	   read_register_1_ex_o <= 5'b0;
		read_register_2_ex_o <= 5'b0;
		write_register_ex_o <= 5'b0;
		funct3_ex_o <= 3'b0;
		funct7_ex_o <= 0;
		funct7_ext_ex_o <= 0;
	   end else begin
		reg_write_ex_o <= reg_write_id;
		mem_to_reg_ex_o <= mem_to_reg_id;
		mem_write_ex_o <= mem_write_id;
		mem_read_ex_o <= mem_read_id;
		alu_src1_ex_o <= alu_src1_id;
		alu_src2_ex_o <= alu_src2_id;
		jalr_ex_o <= jalr_id;
		alu_op_ex_o <= alu_op_id;
		pc_ex_o <= pc_id;
		read_data_1_ex_o <= read_data_1_id;
		read_data_2_ex_o <= read_data_2_id;
		immediate_ex_o <= immediate_id;
		read_register_1_ex_o <= read_register_1_id;
		read_register_2_ex_o <= read_register_2_id;
		write_register_ex_o <= write_register_id;
		funct3_ex_o <= funct3_id;
		funct7_ex_o <= funct7_id;
		funct7_ext_ex_o <= funct7_ext_id;
	end
end
end

endmodule
