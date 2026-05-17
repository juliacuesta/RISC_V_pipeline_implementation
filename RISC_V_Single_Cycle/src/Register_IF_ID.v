/******************************************************************
* Description
* Registro IF/ID del pipeline. Se encarga de guardar las señales y
* datos del estado actual de IF para pasarlos a la etapa de ID
******************************************************************/
module Register_IF_ID
(
	input clk,
	input reset,
	input flush,
	input stall,

	// Data inputs
	input [31:0] pc_if,
	input [31:0] instruction_if,

	// Data outputs
	output reg [31:0] pc_id_o,
	output reg [31:0] instruction_id_o
);

always@(posedge clk or negedge reset) begin

	if(reset == 0) begin
		pc_id_o <= 32'b0;
		instruction_id_o <= 32'b0;
	end else begin
		if(flush) begin
			pc_id_o <= 32'b0;
			instruction_id_o <= 32'h00000013;
		end else if(stall)begin
			pc_id_o <= pc_id_o;
			instruction_id_o <= instruction_id_o;
		end else begin
			pc_id_o <= pc_if;
			instruction_id_o <= instruction_if;
		end
	end

end

endmodule
