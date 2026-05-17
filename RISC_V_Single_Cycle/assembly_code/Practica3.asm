.text

MAIN:
	# Inicializar programa en FPGA
	lui  s0, 0x10011

	lw t1, 32(s0)		# address 0x10011020 switch en GPIO	
	andi s1, t1, 0x80	# Enmascarar switch para iniciar programa
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File
	andi a2, t1, 0X7F	# Enmascarar switches en GPIO para Valor Factorial (n)
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File
	beq s1, zero, MAIN   	# if (s1==0) Salir Programa (No hay switch activado)


	addi sp, s0, 512  	# Inicializar sp para simulacion
	jal  ra, FACTORIAL 	# Llamada a funcion
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File

LECTURA_UART:
	lw t2, 16(s0)		# 0x10011010 Leer Estado Uart
	andi t2, t2, 1		# Enmascarar Para lectura 

	beq t2, zero, LECTURA_UART	# Espera Dato para inciar Escritura

	sw a0, 40(s0)		# 0x10011028 Escribir datos en Uart
	addi t3, zero, 1	# Inicializar Bandera de Transmicion de datos
	sw t3, 44(s0)		# 0x1001102C Inicio Uart

	jal  ra, EXIT	  	# Salida de Programa

FACTORIAL:
	slti t0, a2, 1    	# if n < 1 -> 1
	beq t0, zero, LOOP 	# salto a bucle
	addi a0, zero, 1	# Guardar Factorial de 0
	jalr ra 		# Retorno de llamada

LOOP:
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File
	addi sp, sp, -8 	# Decrementar Stack Pointer
	sw ra, 4(sp)		# Guardar Return Address
	sw a2, 0(sp) 		# Guardar n	
	addi a2, a2, -1 	# n--
	jal ra, FACTORIAL 		# Llamada recursiva

	# Retorno de llamada
	lw a2, 0(sp)
	lw ra, 4(sp)
	addi sp, sp, 8 		# Restaurar Stack Pointer
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File
	mul a0, a2, a0 		# n*Factorial(n-1)

	sw a0, 36(s0) 		# Guardar valor Final en GPIO leds 
	jalr ra 			# Retorno funcion 

EXIT:
