.text
# Codigo Prueba de Codependencias
addi t2, zero, 3
auipc s0, 0xFC10
addi t1, zero, 2 
sw t1, 0(s0)
add t1, t1, t2		# 2+3=5 
add t2, t2, t1		# 3+5=8
lw t2, 0(s0)

mul t2, t2, t1
