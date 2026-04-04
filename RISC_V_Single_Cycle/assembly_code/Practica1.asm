# Elaborado por Ernesto Villaseñor Espinosa y Julia Elizabeth Cuesta Quezada
.text

# Registro de inicio indicador para definir el numero de discos para el programa
MAIN:
	lui  s0, 0x10010               # s0 = 0x10010000 (Base del Data Segment -> Base de la Torre A)

	# Inicializar programa en FPGA

	lw t0, 36(s0)		       # address 0x10010024 switch en GPIO

	beq t0, zero, EXIT 	       # if (t0==0) Salir Programa (No hay switch activado)

	addi a0, zero, 3               # <- CONSTANTE N discos (imm)

	add  s3, a0, zero              # s3 = N (constante para toda la ejecucion, a0 será modificado)
	
	addi sp, s0, 512  	       # Inicializar sp para simulacion

	# Inicializa direcciones de torres en base a N -> Reserva de N bloques del Data Segment por torre en función de N
	jal  ra, INIT_MEM              # s0 = Torre A, s1 = Torre B, s2 = Torre C

	# Limpiar N bloques de cada torre, evitar datos basura 
	add t0, zero, zero             # indice que recorre las celdas de cada torre
CLEAR_MEM:
	bge  t0, a0, MEM_READY         # if (indice >= N) Fin limpieza
	
	slli t1, t0, 2                 # t1 -> offset = indice * 4
	
	add  t2, s0, t1                # &(direccion) Torre A [indice]
	sw   zero, 0(t2)               # Torre A [indice] = 0
	
	add  t3, s1, t1                # &(direccion) TorreB [indice]
	sw   zero, 0(t3)               # Torre B [indice] = 0
	
	add  t3, s2, t1                # &(direccion) Torre C [indice]
	sw   zero, 0(t3)               # Torre C [indice] = 0
	
	addi t0, t0, 1                 # indice++
	jal  zero, CLEAR_MEM

MEM_READY:
	# Almacenamiento de discos iniciales en Torre A
	# Disco mayor en [0], disco menor en [N-1]
	add  t0, zero, s3              # indice(diametro del disco) = N (disco mayor), contador N a 0, ...
	                               # ... se encarga de que se carguen los discos de mayor a menor diametro
	                               
	addi t1, zero, 0               # indice(posicion -> bloque) = 0, contador de 0 a N, ...
	                               # ...se encarga de que se coloquen los discos en el bloque correcto de cada torre
FOR:
	beq  t0, zero, EXITFOR         # if (t0 == 0) Fin del almacenamiento inicial
	slli t2, t1, 2                 # t2 -> offset = indice * 4
	
	add  t2, t2, s0                # &TorreA[indice]
	sw   t0, 0(t2)                 # TorreA[indice] = disco
	
	addi t0, t0, -1                # disco(t0)--
	addi t1, t1, 1                 # posicion(t1)++
	jal  zero, FOR
EXITFOR:
	# Llamada inicial HANOI(n, origen = 0 = A, destino = 2 = C, auxiliar = 1 = B)
	addi a1, zero, 0               # origen   = Torre A
	addi a2, zero, 2               # destino  = Torre C
	addi a3, zero, 1               # auxiliar = Torre B
	jal  ra, HANOI                 # llamado a funcion
	jal  zero, EXIT

INIT_MEM:
	addi sp, sp, -4		       # Reservamos 1 bloque de Stack para el Return Address
	sw   ra, 0(sp)                 # Guardamos el Return Address (ra) en el stack
	
	# s0 ya tiene la base 0x10010000 (Torre A), calculamos la base para las torres B y C
	
	addi t1, zero, 4	       # t1 -> offset = 4
	
	mul  t0, a0, t1                # t0 = N * 4 (bytes que cada torre necesitara). ...
				       # ... mul no acepta imm para hacer operacines	
	
	add  s1, s0, t0                # s1 = base Torre B
	
	add  s2, s1, t0                # s2 = base Torre C
	
	lw   ra, 0(sp)                 # Restaura ra
	addi sp, sp, 4		       # Liberamos el bloque de Stack utilizado
	jalr zero, 0(ra)               # return

# ============================================================
# HANOI(n(numero de discos a mover en el nivel actual de recursion) = a0, ... 
# ... origen = a1(Torre A), destino = a2(Torre B), auxiliar = a3(Torre C))
#
# Caso base (n==1): mueve disco de origen a destino
# Caso recursivo (n>1):
#   UPPER_DISK - Hanoi(n-1, origen, auxiliar, destino)
#   Mover disco base de origen a destino
#   LOWER_DISK - Hanoi(n-1, auxiliar, destino, origen)
#
# Stack(20 bytes):
# sp + 16 = ra
# sp + 12 = n
# sp + 8 = origen
# sp + 4 = destino
# sp + 0 = auxiliar
# ============================================================
HANOI:
	addi sp, sp, -20               # Reservamos espacio en el stack (5 bloques)
	# Guardamos distintos datos en el stack
	sw   ra, 16(sp)                # Return Address
	sw   a0, 12(sp)                # Valor de n = a0
	sw   a1, 8(sp)                 # Identificador Torre A
	sw   a2, 4(sp)                 # Identificador Torre B
	sw   a3, 0(sp)                 # Identificador Torre C

	addi t0, zero, 1	       # t0 = 1 para usar bne y comparar con a0   
	bne  a0, t0, RECURSIVIDAD      # if (n != 1) realiza llamada recursiva

	# Caso base: mover un solo disco 
	# QUITAR_DISCO: Busca primer disco diferente de 0 desde [N-1] hacia [0]
	# offset de torre = indice * N * 4 = iindiced * (s1 - s0)
	addi t1, zero, 4	       # t1 -> offset = 4
	mul  t0, a1, s3                # t0 = origen * N
	mul  t0, t0, t1                # t0 = origen * N * 4 (bytes)
	add  t0, t0, s0                # t0 = &TorreOrigen[0]

	addi t1, s3, -1                # indice = N-1 (tope)
QUITAR_DISCO:
	slli t2, t1, 2                 # offset = indice * 4
	add  t2, t2, t0                # &TorreOrigen[indice]
	lw   t3, 0(t2)                 # t3 = valor celda
	beq  t3, zero, QUITAR_NEXT     # si esta vacio -> baja un nivel
	sw   zero, 0(t2)               # limpia celda origen
	jal  zero, PONER_DISCO         # disco en t3 -> ir a PONER_DISCO
QUITAR_NEXT:
	addi t1, t1, -1                # indice--
	jal  zero, QUITAR_DISCO

	# PONER_DISCO: busca primer cero desde [0] hacia [N-1]
PONER_DISCO:
	addi t1, zero, 4
	mul  t0, a2, s3                # t0 = destino * N
	mul  t0, t0, t1                # t0 = destino * N * 4 (bytes)
	add  t0, t0, s0                # t0 = &TorreDestino[0]

	addi t1, zero, 0               # indice = 0
PONER_LOOP:
	slli t2, t1, 2                 # offset = indice * 4
	add  t2, t2, t0                # &TorreDestino[indice]
	lw   t4, 0(t2)                 # t4 = valor celda
	bne  t4, zero, PONER_NEXT      # si ocupado -> sube un nivel
	sw   t3, 0(t2)                 # coloca disco en celda vacia
	jal  zero, HANOI_RET           # <- BREAKPOINT
PONER_NEXT:
	addi t1, t1, 1                 # indice++
	jal  zero, PONER_LOOP

RECURSIVIDAD:
	# UPPER_DISK: Hanoi(n-1, origen, auxiliar, destino)
	lw   a0, 12(sp)
	lw   a1,  8(sp)                # origen
	lw   a2,  0(sp)                # nuevo destino  = auxiliar
	lw   a3,  4(sp)                # nuevo auxiliar = destino
	addi a0, a0, -1                # n--
	jal  ra, HANOI                 # Llamada recursiva a disco superior

	# Mover disco base de origen a destino
	addi a0, zero, 1               # fuerza caso base
	lw   a1,  8(sp)                # restaura origen
	lw   a2,  4(sp)                # restaura destino
	jal  ra, HANOI                 # mueve disco mayor

	# LOWER_DISK: Hanoi(n-1, auxiliar, destino, origen)
	lw   a0, 12(sp)
	lw   a1,  0(sp)                # nuevo origen   = auxiliar
	lw   a2,  4(sp)                # destino
	lw   a3,  8(sp)                # nuevo auxiliar = origen
	addi a0, a0, -1                # n--
	jal  ra, HANOI                 # llamada recursiva disco inferior

HANOI_RET:
	lw   ra,  16(sp)               # restaura ra
	addi sp, sp, 20                # libera stack
	jalr zero, 0(ra)               # Salida funcion recursiva

EXIT: addi zero, zero, 0               # NOP - Fin del programa
