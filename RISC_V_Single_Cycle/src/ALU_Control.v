/******************************************************************
* Description
*	This is the control unit for the ALU. It receves a signal called 
*	ALUOp from the control unit and signals called funct7 and funct3  from
*	the instruction bus.
* Version:
*	1.0
* Author:
*	Dr. José Luis Pizano Escalante
* email:
*	luispizano@iteso.mx
* Date:
*	16/08/2021
******************************************************************/
module ALU_Control
(
	input funct7_i, 
	input [2:0] ALU_Op_i,
	input [2:0] funct3_i,
	

	output [3:0] ALU_Operation_o

);

localparam R_Type_ADD		= 7'b0_000_000;
localparam I_Type_ADDI		= 7'bx_001_000;
localparam I_Type_SLLI		= 7'b0_001_001; // slli
localparam I_Type_LOAD		= 7'bx_001_011; // lw
localparam B_Type_BEQ		= 7'bx_100_000;
localparam B_Type_BNE		= 7'bx_100_001;
localparam B_Type_BGE		= 7'bx_100_101;
localparam S_Type_SW			= 7'bx_010_010; // sw
localparam U_Type_LUI		= 7'bx_110_xxx; // lui
localparam J_Type				= 7'bx_101_xxx; // jal
localparam I_Type_JAL		= 7'bx_101_000; // jalr


reg [3:0] alu_control_values;
wire [6:0] selector;

assign selector = {funct7_i, ALU_Op_i, funct3_i};

always@(selector)begin
	casex(selector)
		R_Type_ADD: 	alu_control_values = 4'b0000;
		I_Type_ADDI:   alu_control_values = 4'b0000;
		I_Type_LOAD:	alu_control_values = 4'b0000; // lw usa ADD
		S_Type_SW:		alu_control_values = 4'b0000; // sw usa ADD
		I_Type_SLLI:	alu_control_values = 4'b0001; // slli
		B_Type_BNE: 	alu_control_values = 4'b1001;	// 4'b1xxx se aparta para instrucciones Tipo B
		B_Type_BGE: 	alu_control_values = 4'b1011;
		B_Type_BEQ: 	alu_control_values = 4'b1000;
		U_Type_LUI:		alu_control_values = 4'b1110; // lui
		J_Type:			alu_control_values = 4'b1101; // jal
		I_Type_JAL: 	alu_control_values = 4'b1101; // jalr
		
		default: alu_control_values = 4'b00_00;	
	endcase
end


assign ALU_Operation_o = alu_control_values;



endmodule
