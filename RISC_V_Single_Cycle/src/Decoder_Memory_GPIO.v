/******************************************************************
* Description
*	Modulo de control de GPIO y UART mapeados en memoria.
*	Decodifica las direcciones del bus y genera señales de control
*	para habilitar escritura/lectura en GPIO y en el modulo UART.
*
*	Mapa de direcciones:
*		0x10011020 -> GPIO entrada  (re_gpio)
*		0x10011024 -> GPIO salida   (we_gpio)
*		0x10011028 -> UART TX datos (we_uart, addr_uart = 0x00)
*		0x1001102C -> UART TX start (we_uart, addr_uart = 0x30) PWREMU_MGMT
*		0x10011010 -> UART estado   (re_uart, addr_uart = 0x14) LSR
*
* Modificacion respecto a version anterior:
*	- Se actualizo el mapa de direcciones para la practica 3
*	- Se agrego soporte completo de UART (we_uart, re_uart, addr_uart)
*	- Se habilito re_gpio para lectura de switches SW0-SW7
*
* Version: 2.0
* Authors: Villaseñor Espinosa y Cuesta Quezada
* Date: 11/05/2026
******************************************************************/

module Decoder_Memory_GPIO
(
	input  clk,
	input  reset,
	input  [31:0] Address_in,   // Bus de direcciones desde etapa MEM
	input  mem_write,           // Señal de escritura del pipeline
	input  mem_read,            // Señal de lectura del pipeline

	// GPIO
	output reg we_gpio,         // Write enable para GPIO salida (LEDs)
	output reg re_gpio,         // Read enable para GPIO entrada (switches)

	// UART
	output reg        we_uart,  // Write enable para modulo UART
	output reg        re_uart,  // Read enable para modulo UART
	output reg [5:0]  addr_uart // Offset interno del registro UART
);

// ---------------------------------------------------------------
// Direcciones base de los perifericos (practica 3)
// ---------------------------------------------------------------
localparam GPIO_IN_ADDR    = 32'h10011020; // Lectura switches SW0-SW7
localparam GPIO_OUT_ADDR   = 32'h10011024; // Escritura LEDs
localparam UART_TX_DATA    = 32'h10011028; // Escribir byte a transmitir (THR, offset 0x00)
localparam UART_TX_START   = 32'h1001102C; // Escribir PWREMU_MGMT para iniciar TX (offset 0x30)
localparam UART_BAUD_DLH	= 32'h1001101C; // Escribir Divisor latch DLH (offset 0x24)
localparam UART_BAUD_DLL	= 32'h10011018; // Escribir Divisor latch DLL (offset 0x20)
localparam UART_TX_CONTROL = 32'h10011014; // Escribir LCR (offset 0x0C)
localparam UART_STATUS     = 32'h10011010; // Leer LSR (offset 0x14)

// ---------------------------------------------------------------
// Decodificacion de escritura
// ---------------------------------------------------------------
always @(*) begin
	// Valores por defecto
	we_gpio  = 1'b0;
	we_uart  = 1'b0;
	re_gpio  = 1'b0;
	re_uart  = 1'b0;
	addr_uart = 6'h00;

	if (mem_write) begin
		case (Address_in)
			GPIO_OUT_ADDR: begin
				// Escribir en LEDs
				we_gpio   = 1'b1;
			end
			UART_TX_DATA: begin
				// Escribir dato en THR (offset 0x00 del UART)
				we_uart   = 1'b1;
				addr_uart = 6'h00;
			end
			UART_BAUD_DLH: begin
				// Escribir en DLH para configurar baud rate (offset 0x24)
				we_uart   = 1'b1;
				addr_uart = 6'h24;
			end
			UART_BAUD_DLL: begin
				// Escribir en DLL para configurar baud rate (offset 0x20)
				we_uart   = 1'b1;
				addr_uart = 6'h20;
			end
			UART_TX_CONTROL: begin
				// Escribir en LCR para configurar trama de bits (offset 0x0C)
				we_uart   = 1'b1;
				addr_uart = 6'h0C;
			end
			UART_TX_START: begin
				// Escribir en PWREMU_MGMT para habilitar/iniciar TX (offset 0x30)
				we_uart   = 1'b1;
				addr_uart = 6'h30;
			end
			default: ; // Acceso a memoria de datos normal, no hacer nada
		endcase
	end

	if (mem_read) begin
		case (Address_in)
			GPIO_IN_ADDR: begin
				// Leer switches SW0-SW7
				re_gpio   = 1'b1;
			end
			UART_STATUS: begin
				// Leer LSR para saber si TX esta listo (offset 0x14)
				re_uart   = 1'b1;
				addr_uart = 6'h14;
			end
			default: ; // Lectura normal de memoria de datos
		endcase
	end
end

endmodule
