/******************************************************************
* Description
*	Modulo de control Hazard Control Unit para hazards de control.
*  Desactiva y activa señales de control para evitar errores en dependencias
*  por acceso a memoria
* Version:
*	1.0
* Author:
*	Villaseñor Espinosa y Cuesta Quezada
* Date:
*	11/05/2026
******************************************************************/

module Hazard_Control_Unit
(
	// registros de entrada
	input [4:0] rd_EX,
	
	input [4:0] rs1,
	input [4:0] rs2,
	
	// señales de control 
	input mem_read_EX,
	
	// salidas 
	output reg stall
);

//control para scr 1
always @(mem_read_EX,rs1,rs2,rd_EX) begin
	if(mem_read_EX && (rd_EX == rs1 || rd_EX == rs2))begin
		stall = 1'b1;
	end else begin
		stall = 1'b0;
	end
end

endmodule 