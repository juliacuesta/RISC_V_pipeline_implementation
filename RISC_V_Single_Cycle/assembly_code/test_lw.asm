.text
lui x1, 0x10010	       # x1 = direccion base
addi x3,x0,5
addi x2,x0,3
sw x3,0(x1)
sw x2,4(x1)
lw   x2, 0(x1)         # x2 = memoria[x1 + 0]
lw   x3, 4(x1)         # x3 = memoria[x1 + 4]
