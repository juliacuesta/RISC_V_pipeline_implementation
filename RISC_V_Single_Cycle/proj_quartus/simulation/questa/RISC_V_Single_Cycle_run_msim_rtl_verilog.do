transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/RISC_V_Single_Cycle.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/Register_File.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/Register.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/PC_Register.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/MUX_Register_File.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/Multiplexer_2_to_1.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/Immediate_Unit.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/Decoder_Register_File.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/Control.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/ALU_Control.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/ALU.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/Adder_32_Bits.v}
vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/src {C:/PROJECTS/RISC_V_Single_Cycle/src/Program_Memory.v}

vlog  -work work +incdir+C:/PROJECTS/RISC_V_Single_Cycle/proj_quartus/../src {C:/PROJECTS/RISC_V_Single_Cycle/proj_quartus/../src/RISC_V_Single_Cycle_TB.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L fiftyfivenm_ver -L rtl_work -L work -voptargs="+acc"  RISC_V_Single_Cycle

add wave *
view structure
view signals
run -all
