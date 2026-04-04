/******************************************************************
* Description
*	GPIO
* Version:
*	1.0
* Author:
*	Villaseñor Espinosa y Cuesta Quezada
* Date:
*	29/03/2026
******************************************************************/

module Decoder_Memory_GPIO
(
	input [7:0] data_in,		 			// Lectura del gpio_port_in
	input [31:0] Address_in,	 		// Lectura del Address bus 
	input mem_write,
	input mem_read,
	
	output reg we,							// Mandar señal Write enable
	output reg re							// Mandar señal Read Enable	
);

localparam GPIO_in =  32'h10010024;	// Direccion de switch de Inicio
localparam GPIO_out = 32'h10010028;

always @(mem_read,Address_in) begin
	if(Address_in == GPIO_in) begin
		re = 1'b1;
	end else begin
		re = 1'b0;
	end
end

// Idea para lectura de leds y torres hanoi
// agregar variable w(write)[9] que sera data_in de gpio
// if adrress torreN_celdaN==gpio_inN entonces se analiza el dato que contiene
// if data_in > 0 (hay un disco en torre) w[N] == 1

always @(mem_write,Address_in) begin 
	if(Address_in == GPIO_out)begin
		we = 1'b1;
	end else begin
		we = 1'b0;
	end
end

endmodule 