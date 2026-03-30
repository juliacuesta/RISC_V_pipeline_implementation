.text
addi x1, x0, 0x200     # x1 = direccion base
addi x2, x0, 0xFF      # x2 = dato a guardar
sw   x2, 0(x1)         # memoria[x1 + 0] = x2
sw   x2, 4(x1)         # memoria[x1 + 4] = x2
lw   x3, 0(x1)         # verificar: x3 debe ser 0xFF