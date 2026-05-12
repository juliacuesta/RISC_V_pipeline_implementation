/******************************************************************
* Description
*	This is the top-level of a RISC-V Microprocessor that can execute the next set of instructions:
*		add	xor	and	srl	xori	andi	lw		bne	bge	jalr	auipc
*		sub	or		sll	addi	ori	slli	sw		beq	jal	lui	
* This processor is written Verilog-HDL. It is synthesizabled into hardware.
* Parameter MEMORY_DEPTH configures the program memory to allocate the program to
* be executed. If the size of the program changes, thus, MEMORY_DEPTH must change.
* This processor was made for computer organization class at ITESO.
* Version:
*	1.0																																																																																		
* Author:
*	Dr. José Luis Pizano Escalante
* email:
*	luispizano@iteso.mx
* Date:
*	16/08/2021
******************************************************************/

module RISC_V_Single_Cycle
#(
	parameter PROGRAM_MEMORY_DEPTH = 128,
	parameter DATA_MEMORY_DEPTH = 32
)

(
	// Inputs
	input clk,
	input reset,
	input gpio_port_in,
	
	// Outputs
	output led,
	output [4:0] gpio_port_out
	
);
//******************************************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/
/* Signals to connect modules*/

/*gpio*/
wire [31:0] gpio_port_in_w;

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

/**Program Counter Adder Options**/
wire [31:0] pc_plus_imm_w;
wire [31:0] pc_plus_4_w;

/**Register File**/
wire [31:0] read_data_1_w;
wire [31:0] read_data_2_w;

/**Inmmediate Unit**/
wire [31:0] inmmediate_data_w;

/**Shift Inmmediate Unit**/
wire [31:0] shift_value_w;

/**ALU**/
wire zero_w;
wire branch_w;
wire [31:0] alu_result_w;

/**Multiplexer MUX_DATA_OR_IMM_FOR_ALU**/
wire [31:0] read_data_2_or_imm_w;

/**Multiplexer MUX_DATA_OR_PC_FOR_ALU**/
wire [31:0] read_data_1_or_pc_w;


/**Multiplexer MUX_PC_OR_RS1_FOR_PCSUM**/
wire [31:0] pc_sum_w;

/**Multiplexer MUX_PC4_OR_PCIMM_FOR_NEXTPC**/
wire [31:0] pc_next_w;

/**ALU Control**/
wire [3:0] alu_operation_w;

/**Instruction Bus**/	
wire [31:0] instruction_bus_w;

//****************** IF/ID STAGE ***********************************/
//******************************************************************/

/**IF/ID Register**/
wire [31:0] pc_id_w;
wire [31:0] instruction_id_w;

//****************** ID STAGE ***********************************/
//******************************************************************/

/**ID/EX Register**/
wire reg_write_id_ex_w;
wire mem_to_reg_id_ex_w;
wire mem_write_id_ex_w;
wire mem_read_id_ex_w;
wire alu_src1_id_ex_w;
wire alu_src2_id_ex_w;
wire jalr_id_ex_w;
wire [2:0] alu_op_id_ex_w;
wire [31:0] pc_id_ex_w;
wire [31:0] read_data_1_id_ex_w;
wire [31:0] read_data_2_id_ex_w;
wire [31:0] immediate_id_ex_w;
wire [4:0] write_register_id_ex_w;
wire [2:0] funct3_id_ex_w;
wire funct7_id_ex_w;
wire funct7_ext_id_ex_w;

/**Hazard_Control_Unit**/
wire stall_w;

/**Multiplexer MUX_CONTROL_OR_0**/
wire [9:0] control_id_w;

//****************** EX STAGE *************************************/ 
//******************************************************************/
wire reg_write_ex_w;
wire mem_to_reg_ex_w;
wire mem_write_ex_w;
wire mem_read_ex_w;
wire [4:0] read_register_1_ex_w;
wire [4:0] read_register_2_ex_w;
wire [4:0] write_register_ex_w;

/**Forwarding Unit**/
wire [1:0] src1_w;
wire [1:0] src2_w;

//****************** MEM STAGE *************************************/ 
//******************************************************************/

/**EX/MEM Register**/
wire reg_write_mem_w;
wire mem_to_reg_mem_w;
wire mem_write_mem_w;
wire mem_read_mem_w;
wire branch_mem_w;
wire [31:0] pc_branch_mem_w;
wire [31:0] read_data_2_mem_w;
wire [31:0] alu_result_mem_w;
wire [4:0] write_register_mem_w;

/**Data Memory**/
wire [31:0] read_data_mem_w;

/**Decoder GPIO**/
wire re_w;
wire we_w;

/**Multiplexer MUX_READ_MEM_OR_READ_GPIO_FOR_MEMORY**/
wire [31:0] read_mem_or_gpio_w;

//****************** WB STAGE **************************************/ 
//******************************************************************/

/**MEM/WB Register**/
wire reg_write_wb_w;
wire mem_to_reg_wb_w;
wire [31:0] read_data_wb_w;
wire [31:0] alu_result_wb_w;
wire [4:0] write_register_wb_w;

/**Multiplexer MUX_DATA_OR_ALU_RESULT_FOR_REGISTER**/
wire [31:0] read_data_or_alu_result_w;

//***********Core Risc V********************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/


//******** Etapa de IF *********************************************/
//******************************************************************/
//******************************************************************/

Adder_32_Bits
PC_PLUS_4
(
	.Data0(pc_w),
	.Data1(4),
	
	.Result(pc_plus_4_w)
);


/** Multiplexor de saltos **/
Multiplexer_2_to_1
#(
	.NBits(32)
)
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
	.clk(clk),
	.reset(reset),
	.stall(stall_w),
	.Next_PC(pc_next_w),
	.PC_Value(pc_w)
);


Program_Memory
#(
	.MEMORY_DEPTH(PROGRAM_MEMORY_DEPTH)
)
PROGRAM_MEMORY
(
	.Address_i(pc_w),
	.Instruction_o(instruction_bus_w)
);

//*********** Etapa ID *********************************************/
//******************************************************************/
//******************************************************************/
/** Registro IF/ID **/
Register_IF_ID
REGISTER_IF_ID_UNIT
(
	.clk(clk),
	.reset(reset | stall_w),
	.pc_if(pc_w),
	.instruction_if(instruction_bus_w),

	.pc_id_o(pc_id_w),
	.instruction_id_o(instruction_id_w)
);

Register_File
REGISTER_FILE_UNIT
(
	.clk(clk),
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
(  .op_i(instruction_id_w[6:0]),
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
	/****/
	.OP_i(instruction_id_w[6:0]),
	/** outputus**/
	.ALU_Op_o(alu_op_w),
	.ALU_Src1_o(alu_src1_w),
	.ALU_Src2_o(alu_src2_w),
	.Reg_Write_o(reg_write_w),
	.Mem_to_Reg_o(mem_to_reg_w),
	.Mem_Read_o(mem_read_w),
	.Mem_Write_o(mem_write_w),
	.Jalr_o(jalr_w)
);

/** Multiplexor control de señales **/
Multiplexer_2_to_1
#(
	.NBits(10)
)
MUX_CONTROL_OR_0
(
	.Selector_i(stall_w),
	.Mux_Data_0_i({reg_write_w, mem_to_reg_w, mem_write_w, mem_read_w, alu_src1_w, alu_src2_w, jalr_w, alu_op_w}),
	.Mux_Data_1_i(10'b0000000000),
	
	.Mux_Output_o(control_id_w)

);

//*********** Etapa EX *********************************************/
//******************************************************************/
//******************************************************************/
/** Registro ID/EX **/
Register_ID_EX
REGISTER_ID_EX_UNIT
(
	.clk(clk),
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


/** Suma de PC para saltos **/
Adder_32_Bits
PC_PLUS_IMM
(
	.Data0(pc_sum_w),
	.Data1(shift_value_w),
	
	.Result(pc_plus_imm_w)
);

/** Multiplexor para salto de instruccion JALR **/
Multiplexer_2_to_1
#(
	.NBits(32)
)
MUX_PC_OR_RS1_FOR_SUMPC
(
	.Selector_i(jalr_id_ex_w),
	.Mux_Data_0_i(pc_id_ex_w),
	.Mux_Data_1_i(read_data_1_id_ex_w),
	
	.Mux_Output_o(pc_sum_w)

);


/** Desplazamiento de Inmediato **/
Shift_left_1
#(
	.N(32)
)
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


/** Multiplexor de Rs2**/
Multiplexer_4_to_1
#(
	.NBits(32)
)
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
#(
	.NBits(32)
)

/** Multiplexor de Rs1 **/
MUX_DATA_1
(
	.Selector_i(src1_w),
	.Mux_Data_0_i(read_data_1_id_ex_w),
	.Mux_Data_1_i(pc_id_ex_w),
	.Mux_Data_2_i(alu_result_mem_w),
	.Mux_Data_3_i(read_data_or_alu_result_w),
	
	.Mux_Output_o(read_data_1_or_pc_w)

);

ALU
ALU_UNIT(

	.ALU_Operation_i(alu_operation_w),
	.A_i(read_data_1_or_pc_w),
	.B_i(read_data_2_or_imm_w),
	.Zero_o(zero_w),
	.Branch_o(branch_w),
	.ALU_Result_o(alu_result_w)
);

Forwarding_Unit
FORWARDING_UNIT(
	.rd_MEM(write_register_mem_w),
	.rd_WB(write_register_wb_w),
	.rs1(read_register_1_ex_w),
	.rs2(read_register_2_ex_w),
	.alusrc1(alu_src1_id_ex_w),
	.alusrc2(alu_src2_id_ex_w),
	.reg_write_MEM(reg_write_mem_w),
	.reg_write_WB(reg_write_wb_w),
	.src1(src1_w),
	.src2(src2_w)
);

//*********** Etapa MEM *********************************************/
//******************************************************************/
//******************************************************************/
/** Registro EX/MEM **/
Register_EX_MEM
REGISTER_MEM_UNIT
(
	.clk(clk),
	.reset(reset),
	
	.reg_write_ex(reg_write_id_ex_w),
	.mem_to_reg_ex(mem_to_reg_id_ex_w),
	.mem_write_ex(mem_write_id_ex_w),
	.mem_read_ex(mem_read_id_ex_w),
	.branch_ex(branch_w),
	.pc_branch_ex(pc_plus_imm_w),
	.read_data_2_ex(read_data_2_or_imm_w),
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

//*********** Etapa WB *********************************************/
//******************************************************************/
//******************************************************************/

/** Registro MEM/WB **/
Register_MEM_WB
REGISTER_MEM_WB_UNIT
(
	.clk(clk),
	.reset(reset),
	.reg_write_mem(reg_write_mem_w),
	.mem_to_reg_mem(mem_to_reg_mem_w),
	.read_data_mem(read_mem_or_gpio_w),
	.alu_result_mem(alu_result_mem_w),
	.write_register_mem(write_register_mem_w),
	
	.reg_write_wb_o(reg_write_wb_w),
	.mem_to_reg_wb_o(mem_to_reg_wb_w),
	.read_data_wb_o(read_data_wb_w),
	.alu_result_wb_o(alu_result_wb_w),
	.write_register_wb_o(write_register_wb_w)
);

/** Multiplexor para seleccion de Memoria o ALU **/
Multiplexer_2_to_1
#(
	.NBits(32)
)
MUX_MEMORY_OR_ALU_FOR_REGISTERFILE
(
	.Selector_i(mem_to_reg_wb_w), 
	.Mux_Data_1_i(read_data_wb_w),
	.Mux_Data_0_i(alu_result_wb_w),
	
	.Mux_Output_o(read_data_or_alu_result_w)
);

//***********Modulos de Perifericos*********************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/


Data_Memory
#(	.DATA_WIDTH(32),
	.MEMORY_DEPTH(1024)
)
DATA_MEMORY
(
	.clk(clk),
	.Mem_Write_i(mem_write_mem_w),
	.Mem_Read_i(mem_read_mem_w),
	.Write_Data_i(read_data_2_mem_w),
	.Address_i(alu_result_mem_w),

	.Read_Data_o(read_data_mem_w)
);

GPIO
GPIO_UNIT
(
	.clk(clk),
	.reset(reset),
	.gpio_port_in(gpio_port_in),  
	.data_in(read_data_2_mem_w[4:0]), 
	.we(we_w),                    

	.gpio_port_out(gpio_port_out),
	.gpio_in(gpio_port_in_w)
);

/** Unidad de control GPIO y memoria **/
Decoder_Memory_GPIO
DECODER_UNIT
(
	.clk(clk),
	.reset(reset),	
	.Address_in(alu_result_mem_w),	 		
	.mem_write(mem_write_mem_w),
	.mem_read(mem_read_mem_w),
	
	.we(we_w),								    
	.re(re_w)
);

Multiplexer_2_to_1
#(
	.NBits(32)
)
/** Multiplexor de bus de datos de entrada **/
MUX_MEMORY_OR_GPIO
(
	.Selector_i(re_w),
	.Mux_Data_1_i(gpio_port_in_w),
	.Mux_Data_0_i(read_data_mem_w),
	
	.Mux_Output_o(read_mem_or_gpio_w)

);

//***********Relojes************************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/
//******************************************************************/

/* 
clock_pll	
clock_pll_inst 
(
	.inclk0 (clk),
	.c0 (clk_pll_w)
);
*/
/*
clock_pll_10M	
clock_pll_10M_inst 
(
	.inclk0 (clk),
	.c0 (clk_pll_w)
);

Clock_Divider
CLOCK_DIVIDER
(
	.clk_i(clk_pll_w),  
	.reset(reset), 

	.clk_o(clk_w) 
);
*/

assign led = clk_w;

endmodule

