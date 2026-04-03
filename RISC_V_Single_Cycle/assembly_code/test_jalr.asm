.text

MAIN:
addi t1,zero,0
addi t2,zero,0
jal ra, SUMA

jal EXIT

SUMA:
add t1,t1,t2
jalr ra, ra, 0
EXIT: