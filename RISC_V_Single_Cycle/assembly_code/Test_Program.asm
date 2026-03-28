.text
MAIN:
	auipc s0, 0xFC10
	addi t1,zero,3
	addi t2,zero,7
	addi t3,zero,1
	bne t3,t2, SECOND		
	
	add t1,t1,t1
	add t2,t2,t1
SECOND:
	add t3,t2,t1
	
