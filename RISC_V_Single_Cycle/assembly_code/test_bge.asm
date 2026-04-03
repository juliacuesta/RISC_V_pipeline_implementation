.text

addi t1,zero,2
addi t2,zero,4

FOR: bge t1,t2, EXIT
	addi t1,t1,1
jal ra, FOR
EXIT:
addi t2,t2,1



