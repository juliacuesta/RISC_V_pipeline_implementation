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

localparam GPIO_in =  32'h10010028;
localparam GPIO_out = 32'h10010024;

always @(mem_read,Address_in) begin
	if(Address_in == GPIO_in) begin
		re = 1'b1;
	end else begin
		re = 1'b0;
	end
end

always @(mem_write,Address_in) begin
// agregar senal de w- write para escribir en el gpio
// datain[9:0] case if data_in >0 w[1] = 1, else =0
// se repite para cada address 
	if(Address_in == GPIO_out)begin
		we = 1'b1;
	end else begin
		we = 1'b0;
	end
end

endmodule 