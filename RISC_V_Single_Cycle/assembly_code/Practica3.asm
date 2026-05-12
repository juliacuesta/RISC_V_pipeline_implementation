.text

MAIN:
	addi a2, zero, 3  	# Valor del factorial (n)
	jal FACTORIAL 	  	# Llamada a funcion
	jal EXIT	  	# Salida de Programa

FACTORIAL:
	slti t0, a2, 1    	# if n < 1 -> 1
	beq t0, zero, LOOP 	# salto a bucle
	addi a0, zero, 1	# Guardar Factorial de 0
	jalr ra 		# Retorno de llamada

LOOP:
	addi sp, sp, -8 	# Decrementar Stack Pointer
	sw ra, 4(sp)		# Guardar Return Address
	sw a2, 0(sp) 		# Guardar n	
	addi a2, a2, -1 	# n--
	jal FACTORIAL 		# Llamada recursiva

	# Retorno de llamada
	lw a2, 0(sp)
	lw ra, 4(sp)
	addi sp, sp, 8 		# Restaurar Stack Pointer
	
	mul a0, a2, a0 		# n*Factorial(n-1)
	jal ra 			# Retorno funcion 


