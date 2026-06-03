.syntax unified @ Yedynyi syntaksys ARM/Thumb
.cpu cortex-m4 @ Tsilovyi protsesor Cortex-M4
.thumb @ Vykorystovuietsia Thumb-rezhym

.global vtable_kernel @ Robymo tablytsiu vektoriv kernel hlobalnoiu
.global __kernel_reset__ @ Robymo RESET-obrobnyk kernel hlobalnym

.type vtable_kernel, %object @ Typ symvolu yak obiekt
.type __kernel_reset__, %function @ Typ symvolu yak funktsiiu

.section .interrupt_vector @ Sektsiia tablytsi vektoriv kernel
vtable_kernel: @ Pochatok tablytsi vektoriv kernel
.word __stack_start @ Pochatkove znachennia stekovoho pokazhchyka kernel
.word __kernel_reset__ + 1 @ Adresa RESET-obrobnyka kernel z Thumb-bitom
.size vtable_kernel, .-vtable_kernel @ Rozmir tablytsi vektoriv kernel

.section .rodata @ Sektsiia konstantnykh riadkiv
kernel_msg: .asciz "kernel started" @ Povidomlennia pro start kernel
result_msg: .asciz "result in r0: " @ Pidpys pered rezultatom

.section .text @ Sektsiia vykonuvanoho kodu
__kernel_reset__: @ Tochka vkhodu kernel pislia RESET
ldr r0, =__stack_start @ Zavantazhuemo adresu vershyny steka kernel
mov sp, r0 @ Initsializuiemo stek kernel

ldr r0, =kernel_msg @ Zavantazhuemo adresu startovoho povidomlennia
bl dbgput_line @ Vyvodymo povidomlennia v konsol

mov r4, #16 @ r4 = a
mov r5, #6 @ r5 = b
mov r6, #3 @ r6 = c

sub r1, r4, r5 @ r1 = a - b
mov r2, #3 @ r2 = mnozhnyk 3
mul r1, r1, r2 @ r1 = (a - b) * 3

mov r2, #1 @ r2 = pochatkove znachennia dlia 2^c
mov r3, r6 @ r3 = lichylnyk stepenia

pow_loop: @ Tsykl obchyslennia 2^c
cmp r3, #0 @ Pereviriaiemo zavershennia tsyklu
beq pow_done @ Yakshcho tak, zavershuiuemo tsykl
lsls r2, r2, #1 @ r2 = r2 * 2
subs r3, r3, #1 @ Zmenshuiuemo lichylnyk
b pow_loop @ Povtoriuiemo tsykl

pow_done: @ Stepin obchysleno
add r0, r1, r2 @ r0 = (a - b) * 3 + 2^c

print_result: @ Vyvedennia tekstu i rezultatu
push {r0} @ Tymchasovo zberihaiemo rezultat
ldr r0, =result_msg @ Zavantazhuemo adresu tekstovoho pidpysu
bl dbgput @ Vyvodymo pidpys bez perekhodu na novyi riadok
pop {r0} @ Povernutayemo rezultat u r0
bl dbgput_num @ Vyvodymo rezultat u shistnadtsiatkovomu formati

kernel_end: @ Kintseva mitka kernel
b kernel_end @ Pislia zavershennia roboty zalyshaiemosia u tsykli
.size __kernel_reset__, .-__kernel_reset__ @ Rozmir RESET-obrobnyka kernel
