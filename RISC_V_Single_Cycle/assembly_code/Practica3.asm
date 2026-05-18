.text
MAIN:

	# Inicializar programa en FPGA
	lui  s0, 0x10011

	lw t1, 32(s0)		# address 0x10011020 switch en GPIO	
	andi s1, t1, 0x41	# Enmascarar switch para iniciar programa
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File
	andi a2, t1, 0X7F	# Enmascarar switches en GPIO para Valor Factorial (n)
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File
	beq s1, zero, MAIN   	# if (s1==0) Salir Programa (No hay switch activado)


	addi sp, s0, 512  	# Inicializar sp para simulacion
	jal  ra, FACTORIAL 	# Llamada a funcion
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File

	#Inicializar UART
	INICIO_UART:
	
		addi t0, zero, 0x03 	 # Guardar line Control 
		sw   t0, 20(s0)        # Address 0x10011014 LCR
	
		addi t0,zero, 0x82 	# Divisor latch LBS
		sw t0, 24(s0)		# Address 0X10011018 DLL
	
		addi t0,zero, 0 	# Divisor latch MBS
		sw t0, 28(s0)		# Address 0X1001101C DLH
	
		lui t0, 0x4		# Power para Iniciar Transmicion 
		sw t0, 44(s0)		# Address 0x1001102C PWREMU_MGMT
	
		sw a0, 40(s0)		# Address 0x10011028 THR write register

		lw t2, 16(s0)		# Address 0x10011010 Leer LSR
		andi t2, t2, 1		# Enmascarar Para lectura 
		beq t2, zero, INICIO_UART	# Espera Dato para inciar Escritura
		addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File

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
	addi zero,zero,0 	# Nop - Evita Hazard estructural en Register File
	sw a0, 36(s0) 		# address 0x10011024 Leds en GPIO
	jalr ra 			# Retorno funcion 

EXIT:
