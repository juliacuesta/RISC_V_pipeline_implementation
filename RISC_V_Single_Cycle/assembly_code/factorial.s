# ================================================================
# Practica 3 - Arquitectura de Computadoras
# Factorial con perifericos: GPIO + UART
#
# Descripcion:
#   - Lee SW0-SW6 como el numero N a calcular (mascara 0x7F)
#   - Espera a que SW7 = 1 para iniciar el calculo (polling)
#   - Calcula N!
#   - Envia el resultado por UART serial a Docklight
#   - Mientras SW7 = 1 no vuelve a calcular (espera que baje)
#   - Cuando SW7 baja, regresa al inicio para un nuevo calculo
#
# Mapa de perifericos:
#   GPIO entrada  : 0x10011020  (SW0-SW7)
#   GPIO salida   : 0x10011024  (LED0-LED7)
#   UART TX datos : 0x10011028  (escribe byte a transmitir, THR)
#   UART TX start : 0x1001102C  (escribe PWREMU_MGMT, inicia TX)
#   UART estado   : 0x10011010  (lee LSR, bit 5 = THRE listo)
#
# Convenciones de registros:
#   a0 = numero N leido de switches
#   a1 = resultado factorial
#   a2 = base de perifericos GPIO entrada
#   a3 = base de perifericos GPIO salida
#   a4 = valor leido de GPIO
#   a5 = mascara / temporal
#   t0 = contador del loop factorial
#   t1 = temporal UART
#   t2 = base UART TX datos
#   t3 = base UART TX start
#   t4 = base UART estado
# ================================================================

.data

.text
.globl _start

_start:
    # ---------------------------------------------------------
    # Inicializar direcciones de perifericos
    # ---------------------------------------------------------
    lui   a2, 0x10011          # a2 = 0x10011000
    addi  a2, a2, 0x020        # a2 = 0x10011020  (GPIO entrada)

    lui   a3, 0x10011
    addi  a3, a3, 0x024        # a3 = 0x10011024  (GPIO salida)

    lui   t2, 0x10011
    addi  t2, t2, 0x028        # t2 = 0x10011028  (UART TX datos)

    lui   t3, 0x10011
    addi  t3, t3, 0x02C        # t3 = 0x1001102C  (UART TX start)

    lui   t4, 0x10011
    addi  t4, t4, 0x010        # t4 = 0x10011010  (UART estado LSR)

    # ---------------------------------------------------------
    # Configurar UART: habilitar transmisor (PWREMU_MGMT)
    # UTRST = bit 14 = 1 -> habilita TX
    # Valor: 0x00004000
    # ---------------------------------------------------------
    lui   t1, 0x4               # t1 = 0x00004000
    sw    t1, 0(t3)             # Escribir en UART_TX_START (PWREMU_MGMT)

# =============================================================
# LOOP PRINCIPAL: esperar SW7 = 0 y leer nuevo N
# =============================================================
main_loop:

    # ---------------------------------------------------------
    # Leer GPIO entrada para obtener SW0-SW7
    # ---------------------------------------------------------
    lw    a4, 0(a2)            # a4 = valor de switches SW0-SW7

    # ---------------------------------------------------------
    # Enmascarar SW7 (bit 7): si SW7=1 esperar (no calcular)
    # ---------------------------------------------------------
    andi  a5, a4, 0x80         # a5 = SW7 aislado
    bne   a5, x0, main_loop    # Si SW7=1, seguir esperando

    # ---------------------------------------------------------
    # SW7 = 0: leer N de SW0-SW6 (bits [6:0])
    # ---------------------------------------------------------
    andi  a0, a4, 0x7F         # a0 = N (SW0-SW6, mascara 7 bits)

    # Mostrar N en LEDs como confirmacion de lectura
    sw    a0, 0(a3)            # Escribir N en GPIO salida (LEDs)

    # ---------------------------------------------------------
    # Esperar a que SW7 se ponga en 1 para iniciar calculo
    # ---------------------------------------------------------
wait_sw7:
    lw    a4, 0(a2)            # Leer switches
    andi  a5, a4, 0x80         # Aislar SW7
    beq   a5, x0, wait_sw7    # Si SW7=0, seguir esperando

    # ---------------------------------------------------------
    # SW7 = 1: calcular N!
    # ---------------------------------------------------------
    # Caso especial: 0! = 1
    addi  a1, x0, 1            # a1 = 1 (acumulador resultado)
    addi  t0, a0, 0            # t0 = N (contador)

    beq   t0, x0, send_result  # Si N=0, resultado ya es 1

factorial_loop:
    # a1 = a1 * t0  (multiplicacion por sumas repetidas)
    # RISC-V sin extension M -> implementar mul manualmente
    # Usamos el algoritmo de suma repetida: result = result * t0
    addi  t1, x0, 0            # t1 = acumulador parcial = 0
    addi  a5, x0, 0            # a5 = contador de sumas

mul_loop:
    beq   a5, t0, mul_done     # Si a5 == t0, terminamos las sumas
    add   t1, t1, a1           # t1 += a1
    addi  a5, a5, 1            # a5++
    jal   x0, mul_loop

mul_done:
    add   a1, x0, t1           # a1 = resultado parcial

    addi  t0, t0, -1           # t0-- (decrementar contador)
    bne   t0, x0, factorial_loop  # Si t0 != 0, continuar

# =============================================================
# Enviar resultado por UART
# El resultado puede ser de 32 bits; enviamos byte a byte
# de mayor a menor peso (big-endian para legibilidad en terminal)
# =============================================================
send_result:

    # Mostrar resultado en LEDs (byte bajo)
    andi  t1, a1, 0xFF
    sw    t1, 0(a3)

    # ---------------------------------------------------------
    # Enviar byte 3 (bits [31:24])
    # ---------------------------------------------------------
    srli  t1, a1, 24           # t1 = byte alto
    andi  t1, t1, 0xFF
    jal   ra, uart_send_byte

    # ---------------------------------------------------------
    # Enviar byte 2 (bits [23:16])
    # ---------------------------------------------------------
    srli  t1, a1, 16
    andi  t1, t1, 0xFF
    jal   ra, uart_send_byte

    # ---------------------------------------------------------
    # Enviar byte 1 (bits [15:8])
    # ---------------------------------------------------------
    srli  t1, a1, 8
    andi  t1, t1, 0xFF
    jal   ra, uart_send_byte

    # ---------------------------------------------------------
    # Enviar byte 0 (bits [7:0])
    # ---------------------------------------------------------
    andi  t1, a1, 0xFF
    jal   ra, uart_send_byte

    # ---------------------------------------------------------
    # Enviar salto de linea (0x0A) para separar en terminal
    # ---------------------------------------------------------
    addi  t1, x0, 0x0A
    jal   ra, uart_send_byte

    # ---------------------------------------------------------
    # Esperar a que SW7 vuelva a 0 antes de un nuevo calculo
    # ---------------------------------------------------------
wait_sw7_low:
    lw    a4, 0(a2)
    andi  a5, a4, 0x80
    bne   a5, x0, wait_sw7_low  # Mientras SW7=1, esperar

    # Regresar al inicio para nuevo calculo
    jal   x0, main_loop

# =============================================================
# Subrutina: uart_send_byte
#   Envia el byte en t1 por UART
#   Espera a que THRE (bit 5 del LSR) sea 1 antes de escribir
# =============================================================
uart_send_byte:
    # Esperar a que el transmisor este listo (THRE = LSR[5])
uart_wait:
    lw    a5, 0(t4)            # Leer registro de estado LSR
    andi  a5, a5, 0x20         # Aislar bit 5 (THRE)
    beq   a5, x0, uart_wait    # Si THRE=0, UART ocupada, esperar

    # UART lista: escribir byte en THR
    sw    t1, 0(t2)            # Escribir byte en UART_TX_DATA (THR)

    jalr  x0, ra, 0            # Retornar

