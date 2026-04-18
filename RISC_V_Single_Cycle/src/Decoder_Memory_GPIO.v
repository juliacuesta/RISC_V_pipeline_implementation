/******************************************************************
* Description
*	Modulo de control de GPIO y memoria, al dectectar predeterminadas direcciones
*  de memoria, la unidad de control activa la escritura del GPIO o habilita el 
*  multiplexor para mandar en el bus de entrada los valores obtenidos por  el GPIO
* Version:
*	1.0
* Author:
*	Villaseñor Espinosa y Cuesta Quezada
* Date:
*	29/03/2026
******************************************************************/

module Decoder_Memory_GPIO
(
	input clk,
	input reset,	 	
	input [31:0] Address_in,	 		// Lectura del Address bus 
	input mem_write,
	
	output reg we,							// Mandar señal Write enable
	output re  						// Mandar señal Read Enable
);

// localparam GPIO_in =  32'h10010024; En T8 no hay lectura de memoria

localparam GPIO_out = 32'h10010024;

assign re = 1'b0;
/*
always @(mem_read,Address_in) begin
	if(Address_in == GPIO_in) begin
		re = 1'b1;
	end else begin
		re = 1'b0;
	end
end
*/


always @(posedge clk or negedge reset) begin
	if (reset == 0) begin
		we <= 0;
	end else begin
		if(Address_in == GPIO_out && mem_write) begin
			we <= 1'b1;
		end else begin
			we <= 0;
		end
	end	
end

endmodule 