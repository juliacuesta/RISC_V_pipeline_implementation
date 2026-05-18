/******************************************************************
* Description
*	Top-level del procesador RISC-V Pipeline con perifericos integrados.
*	Instrucciones soportadas:
*		add  xor  and  srl  xori  andi  lw    bne  bge  jalr  auipc
*		sub  or   sll  addi ori   slli  sw    beq  jal  lui
*
* Modificaciones respecto a version anterior (practica 3):
*	- Se integro el modulo UART completo (uart.sv) al bus del procesador
*	- Se actualizo Decoder_Memory_GPIO para manejar 5 direcciones de perifericos
*	- Se conecto GPIO entrada (SW0-SW7) a la direccion 0x10011020
*	- Se amplio GPIO salida a 8 bits para LED0-LED7 (0x10011024)
*	- Se agrego multiplexor de 4 entradas para seleccion de dato de lectura
*	  (memoria datos / GPIO entrada / UART)
*	- Se habilito el PLL a 10 MHz para sintesis en FPGA
*	- El reset del procesador se conecta a SW9 del GPIO
*
* Version: 2.0
* Authors: Villaseñor Espinosa y Cuesta Quezada
* Date: 11/05/2026
******************************************************************/

module RISC_V_Single_Cycle
#(
	parameter PROGRAM_MEMORY_DEPTH = 128,
	parameter DATA_MEMORY_DEPTH = 32
)
(
	// Entradas
	input        clk,
	input        reset,
	input  [7:0] gpio_port_in,   // SW0-SW7 conectados al GPIO del FPGA

	// Salidas
	output       led,            // Muestra el clk dividido (debug)
	output [7:0] gpio_port_out,  // LED0-LED7
	output       uart_tx         // Pin UART TX -> GPIO[0] FPGA (PIN_V10)
);

//******************************************************************/
// Señales internas
//******************************************************************/

/**Clock**/
wire clk_w;
wire clk_pll_w;

/**Control**/
wire alu_src1_w;
wire alu_src2_w;
wire reg_write_w;
wire mem_to_reg_w;
wire mem_write_w;
wire mem_read_w;
wire jalr_w;
wire [2:0] alu_op_w;

/** Program Counter**/
wire [31:0] pc_w;

/**PC Adder**/
wire [31:0] pc_plus_imm_w;
wire [31:0] pc_plus_4_w;

/**Register File**/
wire [31:0] read_data_1_w;
wire [31:0] read_data_2_w;

/**Immediate Unit**/
wire [31:0] inmmediate_data_w;

/**Shift Immediate**/
wire [31:0] shift_value_w;

/**ALU**/
wire        zero_w;
wire        branch_w;
wire [31:0] alu_result_w;

/**MUX ALU operandos**/
wire [31:0] read_data_2_or_imm_w;
wire [31:0] read_data_1_or_pc_w;

/**MUX PC**/
wire [31:0] pc_sum_w;
wire [31:0] pc_next_w;

/**ALU Control**/
wire [3:0] alu_operation_w;

/**Instruction Bus**/
wire [31:0] instruction_bus_w;

//********* IF/ID **************************************************/
wire [31:0] pc_id_w;
wire [31:0] instruction_id_w;

//********* ID *****************************************************/
wire reg_write_id_ex_w;
wire mem_to_reg_id_ex_w;
wire mem_write_id_ex_w;
wire mem_read_id_ex_w;
wire alu_src1_id_ex_w;
wire alu_src2_id_ex_w;
wire jalr_id_ex_w;
wire [2:0]  alu_op_id_ex_w;
wire [31:0] pc_id_ex_w;
wire [31:0] read_data_1_id_ex_w;
wire [31:0] read_data_2_id_ex_w;
wire [31:0] immediate_id_ex_w;
wire [4:0]  write_register_id_ex_w;
wire [2:0]  funct3_id_ex_w;
wire        funct7_id_ex_w;
wire        funct7_ext_id_ex_w;

/**Hazard**/
wire        stall_w;

/**Control MUX**/
wire [31:0] control_if_w;
wire [9:0]  control_id_w;
wire [3:0]  control_ex_w;

//********* EX *****************************************************/
wire        reg_write_ex_w;
wire        mem_to_reg_ex_w;
wire        mem_write_ex_w;
wire        mem_read_ex_w;
wire [4:0]  read_register_1_ex_w;
wire [4:0]  read_register_2_ex_w;
wire [4:0]  write_register_ex_w;
wire [31:0] read_data_2_ex_w;

/**Forwarding**/
wire [1:0]  src1_w;
wire [1:0]  src2_w;
wire [1:0]  src3_w;

//********* MEM ****************************************************/
wire        reg_write_mem_w;
wire        mem_to_reg_mem_w;
wire        mem_write_mem_w;
wire        mem_read_mem_w;
wire        branch_mem_w;
wire [31:0] pc_branch_mem_w;
wire [31:0] read_data_2_mem_w;
wire [31:0] alu_result_mem_w;
wire [4:0]  write_register_mem_w;

/**Data Memory**/
wire [31:0] read_data_mem_w;

/**Decoder GPIO/UART**/
wire        we_gpio_w;
wire        re_gpio_w;
wire        we_uart_w;
wire        re_uart_w;
wire [5:0]  addr_uart_w;

/**GPIO entrada**/
wire [31:0] gpio_in_w;

/**UART lectura**/
wire [31:0] uart_r_data_w;

/**MUX lectura: memoria / GPIO / UART**/
wire [31:0] read_mem_or_periph_w;

//********* WB *****************************************************/
wire        reg_write_wb_w;
wire        mem_to_reg_wb_w;
wire [31:0] read_data_wb_w;
wire [31:0] alu_result_wb_w;
wire [4:0]  write_register_wb_w;

wire [31:0] read_data_or_alu_result_w;

//******************************************************************/
// ETAPA IF
//******************************************************************/

Adder_32_Bits
PC_PLUS_4
(
	.Data0(pc_w),
	.Data1(4),
	.Result(pc_plus_4_w)
);

Multiplexer_2_to_1
#(.NBits(32))
MUX_PC4_OR_IMM_FOR_NEXTPC
(
	.Selector_i(branch_mem_w),
	.Mux_Data_0_i(pc_plus_4_w),
	.Mux_Data_1_i(pc_branch_mem_w),
	.Mux_Output_o(pc_next_w)
);

PC_Register
PROGRAM_COUNTER
(
	.clk(clk_pll_w),
	.reset(reset),
	.stall(stall_w),
	.Next_PC(pc_next_w),
	.PC_Value(pc_w)
);

Program_Memory
#(.MEMORY_DEPTH(PROGRAM_MEMORY_DEPTH))
PROGRAM_MEMORY
(
	.Address_i(pc_w),
	.Instruction_o(instruction_bus_w)
);

Multiplexer_2_to_1
#(.NBits(32))
MUX_INSTRUCTION_OR_0
(
	.Selector_i(branch_mem_w),
	.Mux_Data_0_i(instruction_bus_w),
	.Mux_Data_1_i(32'b0),
	.Mux_Output_o(control_if_w)
);


//******************************************************************/
// ETAPA ID
//******************************************************************/

Register_IF_ID
REGISTER_IF_ID_UNIT
(
	.clk(clk_pll_w),
	.reset(reset),
	.stall(stall_w),           // Congela IF/ID cuando hay stall por LW
	.pc_if(pc_w),
	.instruction_if(control_if_w),
	.pc_id_o(pc_id_w),
	.instruction_id_o(instruction_id_w)
);

Register_File
REGISTER_FILE_UNIT
(
	.clk(clk_pll_w),
	.reset(reset),
	.Reg_Write_i(reg_write_wb_w),
	.Write_Register_i(write_register_wb_w),
	.Read_Register_1_i(instruction_id_w[19:15]),
	.Read_Register_2_i(instruction_id_w[24:20]),
	.Write_Data_i(read_data_or_alu_result_w),
	.Read_Data_1_o(read_data_1_w),
	.Read_Data_2_o(read_data_2_w)
);

Immediate_Unit
IMM_UNIT
(
	.op_i(instruction_id_w[6:0]),
	.Instruction_bus_i(instruction_id_w),
	.Immediate_o(inmmediate_data_w)
);

Hazard_Control_Unit
HAZARD_CONTROL
(
	.rd_EX(write_register_id_ex_w),
	.rs1(instruction_id_w[19:15]),
	.rs2(instruction_id_w[24:20]),
	.mem_read_EX(mem_read_id_ex_w),
	.stall(stall_w)
);

Control
CONTROL_UNIT
(
	.OP_i(instruction_id_w[6:0]),
	.ALU_Op_o(alu_op_w),
	.ALU_Src1_o(alu_src1_w),
	.ALU_Src2_o(alu_src2_w),
	.Reg_Write_o(reg_write_w),
	.Mem_to_Reg_o(mem_to_reg_w),
	.Mem_Read_o(mem_read_w),
	.Mem_Write_o(mem_write_w),
	.Jalr_o(jalr_w)
);

// Cuando hay stall, insertar burbuja en las señales de control
Multiplexer_2_to_1
#(.NBits(10))
MUX_CONTROL_OR_0
(
	.Selector_i(stall_w | branch_mem_w),
	.Mux_Data_0_i({reg_write_w, mem_to_reg_w, mem_write_w, mem_read_w,
	               alu_src1_w, alu_src2_w, jalr_w, alu_op_w}),
	.Mux_Data_1_i(10'b0000000000),
	.Mux_Output_o(control_id_w)
);

//******************************************************************/
// ETAPA EX
//******************************************************************/

Register_ID_EX
REGISTER_ID_EX_UNIT
(
	.clk(clk_pll_w),
	.reset(reset),
	.reg_write_id(control_id_w[9]),
	.mem_to_reg_id(control_id_w[8]),
	.mem_write_id(control_id_w[7]),
	.mem_read_id(control_id_w[6]),
	.alu_src1_id(control_id_w[5]),
	.alu_src2_id(control_id_w[4]),
	.jalr_id(control_id_w[3]),
	.alu_op_id(control_id_w[2:0]),
	.pc_id(pc_id_w),
	.read_data_1_id(read_data_1_w),
	.read_data_2_id(read_data_2_w),
	.immediate_id(inmmediate_data_w),
	.read_register_1_id(instruction_id_w[19:15]),
	.read_register_2_id(instruction_id_w[24:20]),
	.write_register_id(instruction_id_w[11:7]),
	.funct3_id(instruction_id_w[14:12]),
	.funct7_id(instruction_id_w[30]),
	.funct7_ext_id(instruction_id_w[25]),

	.reg_write_ex_o(reg_write_id_ex_w),
	.mem_to_reg_ex_o(mem_to_reg_id_ex_w),
	.mem_write_ex_o(mem_write_id_ex_w),
	.mem_read_ex_o(mem_read_id_ex_w),
	.alu_src1_ex_o(alu_src1_id_ex_w),
	.alu_src2_ex_o(alu_src2_id_ex_w),
	.jalr_ex_o(jalr_id_ex_w),
	.alu_op_ex_o(alu_op_id_ex_w),
	.pc_ex_o(pc_id_ex_w),
	.read_data_1_ex_o(read_data_1_id_ex_w),
	.read_data_2_ex_o(read_data_2_id_ex_w),
	.immediate_ex_o(immediate_id_ex_w),
	.read_register_1_ex_o(read_register_1_ex_w),
	.read_register_2_ex_o(read_register_2_ex_w),
	.write_register_ex_o(write_register_id_ex_w),
	.funct3_ex_o(funct3_id_ex_w),
	.funct7_ex_o(funct7_id_ex_w),
	.funct7_ext_ex_o(funct7_ext_id_ex_w)
);

Adder_32_Bits
PC_PLUS_IMM
(
	.Data0(pc_sum_w),
	.Data1(shift_value_w),
	.Result(pc_plus_imm_w)
);

Multiplexer_2_to_1
#(.NBits(32))
MUX_PC_OR_RS1_FOR_SUMPC
(
	.Selector_i(jalr_id_ex_w),
	.Mux_Data_0_i(pc_id_ex_w),
	.Mux_Data_1_i(read_data_1_id_ex_w),
	.Mux_Output_o(pc_sum_w)
);

Shift_left_1
#(.N(32))
SHIFT_INMMEDIATE_UNIT
(
	.Imm_i(immediate_id_ex_w),
	.Alu_Op_i(alu_op_id_ex_w),
	.shift_value_o(shift_value_w)
);

ALU_Control
ALU_CONTROL_UNIT
(
	.funct7_i(funct7_id_ex_w),
	.funct7_ext_i(funct7_ext_id_ex_w),
	.ALU_Op_i(alu_op_id_ex_w),
	.funct3_i(funct3_id_ex_w),
	.ALU_Operation_o(alu_operation_w)
);

Multiplexer_4_to_1
#(.NBits(32))
MUX_DATA_2
(
	.Selector_i(src2_w),
	.Mux_Data_0_i(read_data_2_id_ex_w),
	.Mux_Data_1_i(shift_value_w),
	.Mux_Data_2_i(alu_result_mem_w),
	.Mux_Data_3_i(read_data_or_alu_result_w),
	.Mux_Output_o(read_data_2_or_imm_w)
);

Multiplexer_4_to_1
#(.NBits(32))
MUX_DATA_1
(
	.Selector_i(src1_w),
	.Mux_Data_0_i(read_data_1_id_ex_w),
	.Mux_Data_1_i(pc_id_ex_w),
	.Mux_Data_2_i(alu_result_mem_w),
	.Mux_Data_3_i(read_data_or_alu_result_w),
	.Mux_Output_o(read_data_1_or_pc_w)
);

Multiplexer_4_to_1
#(.NBits(32))
MUX_WRITE_DATA
(
	.Selector_i(src3_w),
	.Mux_Data_0_i(read_data_2_id_ex_w),
	.Mux_Data_1_i(alu_result_mem_w),
	.Mux_Data_2_i(read_data_or_alu_result_w),
	.Mux_Data_3_i(32'b0),
	.Mux_Output_o(read_data_2_ex_w)
);

ALU
ALU_UNIT
(
	.ALU_Operation_i(alu_operation_w),
	.A_i(read_data_1_or_pc_w),
	.B_i(read_data_2_or_imm_w),
	.Zero_o(zero_w),
	.Branch_o(branch_w),
	.ALU_Result_o(alu_result_w)
);

Forwarding_Unit
FORWARDING_UNIT
(
	.rd_MEM(write_register_mem_w),
	.rd_WB(write_register_wb_w),
	.rs1(read_register_1_ex_w),
	.rs2(read_register_2_ex_w),
	.alusrc1(alu_src1_id_ex_w),
	.alusrc2(alu_src2_id_ex_w),
	.reg_write_MEM(reg_write_mem_w),
	.reg_write_WB(reg_write_wb_w),
	.src1(src1_w),
	.src2(src2_w),
	.src3(src3_w)
);

Multiplexer_2_to_1
#(.NBits(4))
MUX_CONTROL_EX_OR_0
(
	.Selector_i(branch_mem_w),
	.Mux_Data_0_i({reg_write_id_ex_w, mem_to_reg_id_ex_w, 
						mem_write_id_ex_w, mem_read_id_ex_w}),
	.Mux_Data_1_i(4'b0000),
	.Mux_Output_o(control_ex_w)
);

//******************************************************************/
// ETAPA MEM
//******************************************************************/

Register_EX_MEM
REGISTER_MEM_UNIT
(
	.clk(clk_pll_w),
	.reset(reset),
	.reg_write_ex(control_ex_w[3]),
	.mem_to_reg_ex(control_ex_w[2]),
	.mem_write_ex(control_ex_w[1]),
	.mem_read_ex(control_ex_w[0]),
	.branch_ex(branch_w),
	.pc_branch_ex(pc_plus_imm_w),
	.read_data_2_ex(read_data_2_ex_w),
	.alu_result_ex(alu_result_w),
	.write_register_ex(write_register_id_ex_w),

	.reg_write_mem_o(reg_write_mem_w),
	.mem_to_reg_mem_o(mem_to_reg_mem_w),
	.mem_write_mem_o(mem_write_mem_w),
	.mem_read_mem_o(mem_read_mem_w),
	.branch_mem_o(branch_mem_w),
	.pc_branch_mem_o(pc_branch_mem_w),
	.read_data_2_mem_o(read_data_2_mem_w),
	.alu_result_mem_o(alu_result_mem_w),
	.write_register_mem_o(write_register_mem_w)
);

//******************************************************************/
// ETAPA WB
//******************************************************************/

Register_MEM_WB
REGISTER_MEM_WB_UNIT
(
	.clk(clk_pll_w),
	.reset(reset),
	.reg_write_mem(reg_write_mem_w),
	.mem_to_reg_mem(mem_to_reg_mem_w),
	.read_data_mem(read_mem_or_periph_w),
	.alu_result_mem(alu_result_mem_w),
	.write_register_mem(write_register_mem_w),

	.reg_write_wb_o(reg_write_wb_w),
	.mem_to_reg_wb_o(mem_to_reg_wb_w),
	.read_data_wb_o(read_data_wb_w),
	.alu_result_wb_o(alu_result_wb_w),
	.write_register_wb_o(write_register_wb_w)
);

Multiplexer_2_to_1
#(.NBits(32))
MUX_MEMORY_OR_ALU_FOR_REGISTERFILE
(
	.Selector_i(mem_to_reg_wb_w),
	.Mux_Data_1_i(read_data_wb_w),
	.Mux_Data_0_i(alu_result_wb_w),
	.Mux_Output_o(read_data_or_alu_result_w)
);

//******************************************************************/
// PERIFERICOS
//******************************************************************/

Data_Memory
#(
	.DATA_WIDTH(32),
	.MEMORY_DEPTH(1200)
)
DATA_MEMORY
(
	.clk(clk_pll_w),
	.Mem_Write_i(mem_write_mem_w),
	.Mem_Read_i(mem_read_mem_w),
	.Write_Data_i(read_data_2_mem_w),
	.Address_i(alu_result_mem_w),
	.Read_Data_o(read_data_mem_w)
);

// GPIO: SW0-SW7 entrada, LED0-LED7 salida
GPIO
GPIO_UNIT
(
	.clk(clk_pll_w),
	.reset(reset),
	.gpio_port_in(gpio_port_in),      // 8 bits: SW0-SW7
	.data_in(read_data_2_mem_w[7:0]), // 8 bits hacia LEDs
	.we(we_gpio_w),

	.gpio_port_out(gpio_port_out),    // LED0-LED7
	.gpio_in(gpio_in_w)               // Valor de switches al bus de datos
);

// UART: conectada a GPIO[0] del FPGA (PIN_V10)
uart
UART_UNIT
(
	.clk(clk_pll_w),
	.rst_n(reset),           // reset activo en bajo (igual que el sistema)
	.we(we_uart_w),
	.re(re_uart_w),
	.addr(addr_uart_w),      // Offset del registro interno UART
	.w_data(read_data_2_mem_w),
	.r_data(uart_r_data_w),
	.uart_txd(uart_tx),
	.uart_rxd(1'b1)          // RX no se usa en esta practica, se fija en idle
);

// Decoder: decodifica direcciones y genera señales para GPIO y UART
Decoder_Memory_GPIO
DECODER_UNIT
(
	.clk(clk_pll_w),
	.reset(reset),
	.Address_in(alu_result_mem_w),
	.mem_write(mem_write_mem_w),
	.mem_read(mem_read_mem_w),

	.we_gpio(we_gpio_w),
	.re_gpio(re_gpio_w),
	.we_uart(we_uart_w),
	.re_uart(re_uart_w),
	.addr_uart(addr_uart_w)
);

// MUX de 4 entradas para bus de lectura:
//   00 -> Memoria de datos
//   01 -> GPIO entrada (switches)
//   10 -> UART (estado o datos RX)
//   11 -> Memoria de datos (reservado)
// Se selecciona con {re_uart_w, re_gpio_w}
Multiplexer_4_to_1
#(.NBits(32))
MUX_READ_SOURCE
(
	.Selector_i({re_uart_w, re_gpio_w}),
	.Mux_Data_0_i(read_data_mem_w),   // 00: RAM
	.Mux_Data_1_i(gpio_in_w),         // 01: GPIO switches
	.Mux_Data_2_i(uart_r_data_w),     // 10: UART
	.Mux_Data_3_i(read_data_mem_w),   // 11: no usado
	.Mux_Output_o(read_mem_or_periph_w)
);

//******************************************************************/
// RELOJ
//******************************************************************/

// PLL a 10 MHz para sintesis en FPGA DE10-Lite
clock_pll_10M
clock_pll_10M_inst
(
	.inclk0(clk),
	.c0(clk_pll_w)
);

assign led = clk_pll_w; // Debug: ver clock en LED

endmodule