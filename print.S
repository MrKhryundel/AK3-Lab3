.syntax unified @ Yedynyi syntaksys ARM/Thumb
.cpu cortex-m4 @ Tsilovyi protsesor Cortex-M4
.thumb @ Vykorystovuietsia Thumb-rezhym

#define SEMIHOSTING_SYS_WRITE0 #0x04 @ Kod operatsii semihosting dlia vyvedennia riadka
#define SEMIHOSTING #0xAB @ Kod vyklyku BKPT dlia semihosting

.section .data @ Sektsiia zminnykh danykh
str_hex: .asciz "0xXXXXXXXX\n" @ Bufer dlia vyvedennia chysla u hex
_newline_sym: .asciz "\n\r" @ Symvoly perekhodu na novyi riadok

.section .text @ Sektsiia vykonuvanoho kodu
.global dbgput @ Robymo funktsiiu vyvedennia riadka hlobalnoiu
.global dbgput_line @ Robymo funktsiiu vyvedennia riadka z perekhodom hlobalnoiu
.global newline @ Robymo funktsiiu perekhodu na novyi riadok hlobalnoiu
.global dbgput_num @ Robymo funktsiiu vyvedennia chysla hlobalnoiu

dbgput:
push {lr}
mov r1, r0
mov r0, SEMIHOSTING_SYS_WRITE0
bkpt SEMIHOSTING
pop {pc}

dbgput_line:
push {lr}
mov r1, r0
mov r0, SEMIHOSTING_SYS_WRITE0
bkpt SEMIHOSTING
ldr r1, =_newline_sym
mov r0, SEMIHOSTING_SYS_WRITE0
bkpt SEMIHOSTING
pop {pc}

newline:
push {lr}
ldr r1, =_newline_sym
mov r0, SEMIHOSTING_SYS_WRITE0
bkpt SEMIHOSTING
pop {pc}

dbgput_num:
push {lr}
mov r2, #9
mov r3, #0x0F
ldr r1, =str_hex

next_digit:
push {r0}
and r0, r3
add r0, #48
cmp r0, #58
blo store_digit
add r0, #7

store_digit:
strb r0, [r1, r2]
pop {r0}
lsr r0, r0, #4
sub r2, #1
cmp r2, #2
bge next_digit

ldr r1, =str_hex
mov r0, SEMIHOSTING_SYS_WRITE0
bkpt SEMIHOSTING
pop {pc}
