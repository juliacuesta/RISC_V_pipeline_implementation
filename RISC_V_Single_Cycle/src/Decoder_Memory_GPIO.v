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
	input [7:0] data_in,		 			// Escritura del gpio_port_out
	input [7:0] gpio_port_in,	 		// Lectura del gpio_port_in
	input [31:0] Address_in,	 		// Lectura del Address bus 
	input mem_write,
	input mem_read,
	
	output reg we,								// Mandar señal de write enable
	output reg [7:0] data_out,  				// Mandar datos de escritura de gpio_port_in

	
);

localparam GPIO_in =  32'h10010028;
localparam GPIO_out = 32'h10010024;

	always @ (Address_in) begin 
		if(Address_in == GPIO_in)begin
			if(mem_read)
				data_out = gpio_port_in;
		end else if (Address_in == GPIO_out)begin
			if(mem_write)
				we=1'b1;
		end else begin		
			data_out = 8'h00;
		end
	end


endmodule 