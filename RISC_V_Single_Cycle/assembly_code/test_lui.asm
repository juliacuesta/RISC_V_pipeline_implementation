.text

lui  s0, 0x10010  # Direccion base
addi t1,zero, 3	  # Dato a cargar 
sw t1,0(s0)	  # Guardar dato en direccion de memoria
lw t2, 0(s0)	  # Cargar dato guardado en t2

