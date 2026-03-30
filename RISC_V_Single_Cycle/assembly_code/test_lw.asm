.data
.word 0xABCD1234    # dato en memoria

.text
addi x1, x0, 0x200     # x1 = direccion base
lw   x2, 0(x1)         # x2 = memoria[x1 + 0]
lw   x3, 4(x1)         # x3 = memoria[x1 + 4]