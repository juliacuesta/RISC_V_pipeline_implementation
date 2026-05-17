/******************************************************************
* Description
*	Modulo de control Forwarding Unit para hazards de datos. Se
*  conecta con etapas MEM Y WB en EX para manejar dependencias 
* Version:
*	1.0
* Author:
*	Villaseñor Espinosa y Cuesta Quezada
* Date:
*	11/05/2026
******************************************************************/

module Forwarding_Unit
(
	// registros de entrada
	input [4:0] rd_MEM,
	input [4:0] rd_WB,
	
	input [4:0] rs1,
	input [4:0] rs2,
	
	// señales de control 
	input alusrc1,
	input alusrc2,
	
	input reg_write_MEM,
	input reg_write_WB,
	
	// salidas 
	output reg [1:0] src1,
	output reg [1:0] src2
);

//control para scr 1
always @(*) begin 
	src1 = (alusrc1) ? 2'b01 : 2'b00;	
	if (reg_write_MEM && rs1 != 0 && rs1 == rd_MEM) begin
		src1 = 2'b10;
	end else if (reg_write_WB && rs1 != 0 && rs1 == rd_WB) begin
		src1 = 2'b11;
	end else begin 
			src1 = 2'b00;
	end
end

//control para scr 2
always @(*) begin
	if(alusrc2) begin
		src2 = 2'b01;
	end else if(reg_write_MEM && rs2 != 0 && rs2 == rd_MEM && !alusrc2) begin
		src2 = 2'b10;
	end else if(reg_write_WB && rs2 != 0 && rs2 == rd_WB && !alusrc2) begin
		src2 = 2'b11;
	end else begin
		src2 = 2'b00;
	end

end
endmodule 