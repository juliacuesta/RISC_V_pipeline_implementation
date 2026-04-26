.text
MAIN:	
	auipc s0, 0xFC10
	addi zero,zero,0
	addi zero,zero,0
	addi zero,zero,0
	addi s1, s0, 0x0024
	addi s2, s0, 0x0028
	addi s3, zero, 0
	addi s4, zero, 16
	addi zero,zero,0
	addi zero,zero,0
LOOP_1:
	addi s3, s3, 1
	addi zero,zero,0
	addi zero,zero,0
	addi zero,zero,0
	sw s3, 0(s1)
	addi s4, s4, -1
       	addi zero,zero,0
        addi zero,zero,0
	bne s4, zero, LOOP_1
	addi zero,zero,0
	addi zero,zero,0
        addi zero,zero,0
EXIT:
jal MAIN
addi zero,zero,0
addi zero,zero,0
addi zero,zero,0