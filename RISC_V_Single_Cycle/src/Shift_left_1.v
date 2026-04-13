/******************************************************************
* Description
*	El modulo genera un shift de bits a la izquierda segun el tipo de instruccion
*  en caso de no requerirlo, no se realiza ningun cambio en la salida
* Version:
*	1.0
* Authors:
*	Ernesto Villaseñor Espinosa y Julia Elizabeth Cuesta Quezada
* Date:
*	25/03/2026
******************************************************************/
module Shift_left_1
#(
	parameter N=32
)
(
	input  [N-1:0] Imm_i,		// Señal de entrada del Inmediato
	input  [2:0]   Alu_Op_i,   // Señal de control Alu Opcode 
	
	
	output reg [N-1:0] shift_value_o		// Valor desplazado
);

localparam B_Type       = 3'b100;  // Alu Opcode para instrucciones Tipo B
localparam J_Type 		= 3'b101;  // Alu Opcode para instrucciones Tipo J
localparam U_Type_LUI   = 3'b110;  // Alu Opcode para instrucciones Tipo U lui
localparam U_Type_AUIPC = 3'b111;  // Alu Opcode para instrucciones Tipo U auipc

always@(Alu_Op_i or Imm_i) begin
	casex(Alu_Op_i)
		J_Type:				shift_value_o = Imm_i << 1;  // Desplazamiento de 1 bit en Tipo J
		B_Type:  			shift_value_o = Imm_i << 1;  // Desplazamiento de 1 bit en Tipo B
		U_Type_AUIPC:  	shift_value_o = Imm_i << 12; // Desplazamiento de 12 bits en Tipo U
		U_Type_LUI:  		shift_value_o = Imm_i << 12; // Desplazamiento de 12 bits en Tipo U
		
		default: 	shift_value_o=Imm_i; 			// Sin Desplazamiento
		
	endcase
end

endmodule
