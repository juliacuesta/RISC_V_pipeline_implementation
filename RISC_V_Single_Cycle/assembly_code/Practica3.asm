.text

MAIN:
	# Inicializar programa en FPGA
	lui  s0, 0x10011

	lw t1, 32(s0)		# address 0x10011020 switch en GPIO
	
	andi s1, t1, 0x80	# Enmascarar switch para iniciar programa 
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File
	andi a2, t1, 0X7F	# Enmascarar switches en GPIO para Valor Factorial (n)

	beq s1, zero, MAIN   	# if (s1==0) Salir Programa (No hay switch activado)


	addi sp, s0, 512  	# Inicializar sp para simulacion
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
	jalr ra 			# Retorno funcion 

EXIT:

