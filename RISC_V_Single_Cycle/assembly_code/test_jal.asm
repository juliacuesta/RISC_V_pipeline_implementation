.text

addi t1,zero,1
addi t2,zero,1

LABEL2: bne t1,t2 LABEL1
addi t1,t1,1
jal ra, LABEL2
LABEL1:
addi t2,t2,1



