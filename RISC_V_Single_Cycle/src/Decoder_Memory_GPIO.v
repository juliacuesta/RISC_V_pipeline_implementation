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
	
	output reg we,								// Mandar señal de write enable
	output reg [7:0] data_out  				// Mandar datos de escritura de gpio_port_OUT

	
);

localparam GPIO_in =  32'h10010028;
localparam GPIO_out = 32'h10010024;

always @ (*) begin 
	we = 1'b0;
	data_out = 8'h00;

	if(Address_in == GPIO_in) begin
		if(mem_read) begin
			data_out = data_in;
		end
	end 
	else if (Address_in == GPIO_out) begin
		if(mem_write) begin
			we = 1'b1;
		end
	end
end


endmodule 