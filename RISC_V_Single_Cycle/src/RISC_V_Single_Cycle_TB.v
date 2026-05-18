/******************************************************************
* Description
*	This is the verifaction envioroment for testeting the basic RISC-V
*	Microprocesor.
* Version:
*	1.0
* Author:
*	Dr. José Luis Pizano Escalante
* email:
*	luispizano@iteso.mx
* Date:
*	16/08/2021
******************************************************************/

module RISC_V_Single_Cycle_TB();
reg clk_tb=0;
reg reset_tb=0;
// Se agregar entrada y salida de GPIO
reg [7:0] gpio_port_in_tb=0;
wire [7:0] gpio_port_out_tb;
wire uart_tx_tb;
  
  
  
RISC_V_Single_Cycle
DUV
(
	.clk(clk_tb),
	.reset(reset_tb),
	.gpio_port_in(gpio_port_in_tb),
	.gpio_port_out(gpio_port_out_tb),
	.uart_tx(uart_tx_tb)

);

/*********************************************************/
initial begin // reset generator
	
	#5 reset_tb = 1;
		// 		  Bandera_Factorial
		gpio_port_in_tb=8'b1_0000011;
	
end

/*********************************************************/
initial // Clock generator
  begin
    forever #2 clk_tb = !clk_tb;
  end
/*********************************************************/

endmodule