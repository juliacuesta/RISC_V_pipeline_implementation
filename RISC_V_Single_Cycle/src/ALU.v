/******************************************************************
* Description
*	This is an 32-bit arithetic logic unit that can execute the next set of operations:
*		add

* This ALU is written by using behavioral description.
* Version:
*	1.0
* Author:
*	Dr. José Luis Pizano Escalante
* email:
*	luispizano@iteso.mx
* Date:
*	16/08/2021
******************************************************************/

module ALU 
(
	input [3:0] ALU_Operation_i,
	input signed [31:0] A_i,
	input signed [31:0] B_i,
	output reg Zero_o,
	output reg Branch_o,
	output reg [31:0] ALU_Result_o
);

localparam ADD		= 4'b0000;
localparam SLLI	= 4'b0001; // slli
localparam MUL    = 4'b0111; // mul
localparam BEQ		= 4'b1000;
localparam BNE    = 4'b1001;
localparam BGE		= 4'b1011;
localparam JAL		= 4'b1101; //jal
localparam ADD0   = 4'b1110; //lui

   
   always @ (A_i or B_i or ALU_Operation_i) 	
     begin
		case (ALU_Operation_i)						// Operaciones Aritmeticas
		ADD: 		ALU_Result_o = A_i + B_i; 
		SLLI: 	ALU_Result_o = A_i << B_i[4:0]; 	// slli
		MUL:		ALU_Result_o = A_i * B_i;
		JAL: 		ALU_Result_o = A_i + 4;
		ADD0: 	ALU_Result_o = B_i;
		default:
			ALU_Result_o = 0;
		endcase // case(control)
		

		case (ALU_Operation_i)						// Operaciones Salto
		JAL: Branch_o = 1'b1;						// Salto incondicional en jal
		BEQ: Branch_o = (A_i == B_i) ? 1'b1 : 1'b0; 
		BNE: Branch_o = (A_i != B_i) ? 1'b1 : 1'b0; 
		BGE: Branch_o = (A_i >= B_i) ? 1'b1 : 1'b0; 
		default:
			Branch_o = 1'b0;
		endcase // case(control)
		
		Zero_o = (ALU_Result_o == 0) ? 1'b1 : 1'b0;
		
     end // always @ (A or B or control)
endmodule // ALU
