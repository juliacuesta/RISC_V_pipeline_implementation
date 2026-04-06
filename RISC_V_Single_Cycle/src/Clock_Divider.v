/******************************************************************
* Description
*	Este modulo divide la frecuencia de entrada de 50MHz a 1Hz
*	La señal de salida se conecta al clk del procesador y a LEDR9
******************************************************************/
module Clock_Divider
(
	input clk_i,      // Reloj de 50MHz de la FPGA
	input reset,      // Reset activo en bajo

	output reg clk_o  // Reloj de 1Hz
);

localparam MAX_COUNT = 25_000_000; // 50MHz / 2 = 25MHz ciclos para 1Hz

reg [32:0] counter;

always@(posedge clk_i or negedge reset) begin
	if(reset == 0) begin
		counter <= 0;
		clk_o   <= 0;
	end
	else begin
		if(counter == MAX_COUNT - 1) begin
			counter <= 0;
			clk_o   <= ~clk_o; // Voltear señal
		end
		else
			counter <= counter + 1;
	end
end

endmodule