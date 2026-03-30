/******************************************************************
* Description
*	Este modulo implementa el GPIO para la tarjeta DE2-115.
*	Contiene un puerto de salida para los LEDs y un puerto de 
*	entrada para los switches.
******************************************************************/
module GPIO
(
	input clk,
	input reset,
	input [7:0] gpio_port_in,    // Switches SW0-SW7
	input [7:0] data_in,         // Dato que viene del Core
	input we,                    // Write Enable: 1 = escribir en LEDs

	output reg [7:0] data_out,
	output reg [7:0] gpio_port_out  // LEDs LEDR0-LEDR7
);

always@(posedge clk or negedge reset) begin
	if(reset == 0)
		gpio_port_out <= 8'b0;      // Apagar todos los LEDs en reset
	else begin
		data_out <= gpio_port_in;
		if(we)
			gpio_port_out <= data_in; // Escribir dato en LEDs
	end
end

endmodule