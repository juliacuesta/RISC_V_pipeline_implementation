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
	input [7:0] data_in,		 	
	input [31:0] Address_in,	 		// Lectura del Address bus 
	input mem_write,
	input mem_read,
	
	output reg we,							// Mandar señal Write enable
	output reg re,							// Mandar señal Read Enable
	output reg [8:0] w
);

localparam GPIO_in =  32'h10010024;	// Direccion de switch de Inicio
localparam GPIO_T1_1 = 32'h10010000;
localparam GPIO_T1_2 = 32'h10010004;
localparam GPIO_T1_3 = 32'h10010008;
localparam GPIO_T2_1 = 32'h1001000c;
localparam GPIO_T2_2 = 32'h10010010;
localparam GPIO_T2_3 = 32'h10010014;
localparam GPIO_T3_1 = 32'h10010018;
localparam GPIO_T3_2 = 32'h1001001c;
localparam GPIO_T3_3 = 32'h10010020;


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

always @(posedge clk or negedge reset) begin
if (reset==0) begin
w<=9'b0;
we<=1'b0;
end else begin
	if(mem_write && Address_in == GPIO_T1_1) begin
		w[0] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else if (mem_write && Address_in == GPIO_T1_2) begin
		w[1] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else if (mem_write && Address_in == GPIO_T1_3) begin
		w[2] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else if (mem_write && Address_in == GPIO_T2_1) begin
		w[3] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else if (mem_write && Address_in == GPIO_T2_2) begin
		w[4] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else if (mem_write && Address_in == GPIO_T2_3) begin
		w[5] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else if (mem_write && Address_in == GPIO_T3_1) begin
		w[6] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else if (mem_write && Address_in == GPIO_T3_2) begin
		w[7] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else if (mem_write && Address_in == GPIO_T3_3) begin
		w[8] <= (data_in > 0)? 1'b1 : 1'b0;
		we <= 1'b1;
	end else begin
		we <= 1'b0;
	end 
end	
end

endmodule 