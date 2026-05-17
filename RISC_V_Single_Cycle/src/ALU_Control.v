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
	input funct7_ext_i,
	input [2:0] ALU_Op_i,
	input [2:0] funct3_i,
	

	output [3:0] ALU_Operation_o

);

localparam R_Type_ADD		= 8'b00_000_000;
localparam R_Type_SLL		= 8'b00_000_001; //sll
localparam R_Type_SRL		= 8'b00_000_101; //srl
localparam R_Type_SUB		= 8'b10_000_000;
localparam R_Type_MUL		= 8'b01_000_000;
localparam R_Type_OR			= 8'b00_000_110; // or
localparam R_Type_AND		= 8'b00_000_111; // and
localparam R_Type_XOR		= 8'b00_000_100; // xor
localparam I_Type_ADDI		= 8'bxx_001_000;
localparam I_Type_SLLI		= 8'b00_001_001; // slli
localparam I_Type_ORI		= 8'bxx_001_110; // ori
localparam I_Type_ANDI		= 8'bxx_001_111; // andi
localparam I_Type_XORI		= 8'bxx_001_100; // xori
localparam I_Type_SLTI		= 8'bxx_001_010; // slti
localparam I_Type_LOAD		= 8'bxx_010_010; // lw
localparam S_Type_SW			= 8'bxx_011_010; // sw
localparam B_Type_BEQ		= 8'bxx_100_000;
localparam B_Type_BNE		= 8'bxx_100_001;
localparam B_Type_BGE		= 8'bxx_100_101;
localparam I_Type_JAL		= 8'bxx_101_000; // jalr
localparam J_Type				= 8'bxx_101_xxx; // jal
localparam U_Type_LUI		= 8'bxx_110_xxx; // lui
localparam U_Type_AUIPC		= 8'bxx_111_xxx; // auipc


reg [3:0] alu_control_values;
wire [7:0] selector;

assign selector = {funct7_i, funct7_ext_i, ALU_Op_i, funct3_i};

always@(selector)begin
	casex(selector)
		R_Type_ADD: 	alu_control_values = 4'b0000;
		R_Type_SLL: 	alu_control_values = 4'b0001; // sll
		R_Type_SRL: 	alu_control_values = 4'b0101; // srl
		R_Type_SUB:    alu_control_values = 4'b1000; // sub
		R_Type_MUL:		alu_control_values = 4'b1001; // mul
		R_Type_OR:		alu_control_values = 4'b0010; // or
		R_Type_AND:		alu_control_values = 4'b0011; // and
		R_Type_XOR:		alu_control_values = 4'b0100; // xor
		I_Type_ADDI:   alu_control_values = 4'b0000;
		I_Type_SLLI:	alu_control_values = 4'b0001; // slli
		I_Type_ORI:		alu_control_values = 4'b0010; // ori
		I_Type_ANDI:	alu_control_values = 4'b0011; // andi
		I_Type_XORI:	alu_control_values = 4'b0100; // xori
		I_Type_SLTI:	alu_control_values = 4'b0111; // slti
		I_Type_LOAD:	alu_control_values = 4'b0000; // lw usa ADD
		S_Type_SW:		alu_control_values = 4'b0000; // sw usa ADD
		B_Type_BEQ: 	alu_control_values = 4'b1010; // beq 1010 incio de tipo B
		B_Type_BNE: 	alu_control_values = 4'b1011;	// bne
		B_Type_BGE: 	alu_control_values = 4'b1101; // bge
		J_Type:			alu_control_values = 4'b1110; // jal
		I_Type_JAL: 	alu_control_values = 4'b1110; // jalr
		U_Type_LUI:		alu_control_values = 4'b1111; // lui
		U_Type_AUIPC:	alu_control_values = 4'b0000; // auipc usa ADD
		
		
		default: alu_control_values = 4'b00_00;	
	endcase
end


assign ALU_Operation_o = alu_control_values;



endmodule
