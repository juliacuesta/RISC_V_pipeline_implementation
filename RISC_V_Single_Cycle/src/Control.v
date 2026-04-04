/******************************************************************
* Description
*	This is control unit for the RISC-V Microprocessor. The control unit is 
*	in charge of generation of the control signals. Its only input 
*	corresponds to opcode from the instruction bus.
*	1.0
* Author:
*	Dr. José Luis Pizano Escalante
* email:
*	luispizano@iteso.mx
* Date:
*	16/08/2021
******************************************************************/
module Control
(
	input [6:0]OP_i,
	
	output Jalr_o,
	output Mem_Read_o,
	output Mem_to_Reg_o,
	output Mem_Write_o,
	output ALU_Src1_o,
	output ALU_Src2_o,
	output Reg_Write_o,
	output [2:0]ALU_Op_o
);

localparam R_Type				= 7'h33;
localparam I_Type_LOGIC		= 7'h13;
localparam I_Type_LOAD		= 7'h03;   // lw
localparam I_Type_JAL		= 7'h67;
localparam S_Type			   = 7'h23;   // sw
localparam B_Type			   = 7'h63;
localparam U_Type_AUIPC 	= 7'h17;   // auipc
localparam U_Type_LUI	   = 7'h37;   // lui
localparam J_Type				= 7'h6f;   // jal


reg [9:0] control_values;

// Se acomodan los casos por orden en el ISA
always@(OP_i) begin
	casex(OP_i)//                             76_54_3_210     
		R_Type:				control_values = 10'b0_01_00_00_000; //	R 		opcode 000
		I_Type_LOGIC:		control_values = 10'b0_01_00_01_001; //	I 		opcode 001
		I_Type_LOAD:		control_values = 10'b0_11_10_01_001; //   lw 	opcode 001
		S_Type:				control_values = 10'b0_00_01_01_011; //   sw 	opcode 010
		B_Type:			   control_values = 10'b0_x0_00_00_100; //	B 		opcode 100
		I_Type_JAL:			control_values = 10'b1_01_00_10_101; //   jalr	opcode 101 
		J_Type:				control_values = 10'b0_01_00_10_101; //   jal 	opcode 101
		U_Type_LUI:			control_values = 10'b0_01_00_01_110; //   lui 	opcode 110
		U_Type_AUIPC:		control_values = 10'b0_01_00_11_111; //   auipc opcode 111
		default:
			control_values= 10'b000_00_000;
		endcase
end	

assign Jalr_o = control_values[9];

assign Mem_to_Reg_o = control_values[8];

assign Reg_Write_o = control_values[7];

assign Mem_Read_o = control_values[6];

assign Mem_Write_o = control_values[5];

assign ALU_Src1_o = control_values[4];

assign ALU_Src2_o = control_values[3];

assign ALU_Op_o = control_values[2:0];	

endmodule
