.text
addi t2, zero, 3
addi t1, zero, 2 

BUCLE: beq t1,t2, SALTO
addi t1,t1,1
jal zero, BUCLE
SALTO:
add t1, t1, t2		# 2+3=5 
add t2, t2, t1		# 3+5=8



