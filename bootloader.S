.syntax unified @ Yedynyi syntaksys ARM/Thumb
.cpu cortex-m4 @ Tsilovyi protsesor Cortex-M4
.thumb @ Vykorystovuietsia Thumb-rezhym

.global bootload @ Robymo bootloader vydymym dlia inshykh moduliv

.section .rodata @ Sektsiia konstantnykh danykh
image: .incbin "kernel.bin" @ Vbudovuiemo dviikovyi obraz kernel
end_of_image: @ Mitka pislia kintsia obrazu
boot_done_msg: .asciz "bootloader finished" @ Povidomlennia pro zavershennia kopiiuvannia

.section .text @ Sektsiia vykonuvanoho kodu
bootload: @ Pochatok kodu bootloader
ldr r5, =image @ r5 = pochatok vbudovanoho obrazu
ldr r6, =end_of_image @ r6 = kinets vbudovanoho obrazu
ldr r7, =_ram_start @ r7 = pochatok oblasti RAM dlia kernel

copy_loop: @ Tsykl kopiiuvannia dlia variantu 6
cmp r5, r6 @ Pereviriaiemo, chy ne diishly do kintsia obrazu
bhs copy_done @ Yakshcho tak, zavershujemo kopiiuvannia
ldrb r4, [r5], #1 @ Chytaiemo bait z inkrementom adresy dzherela
strb r4, [r7], #1 @ Zapysuiemo bait z inkrementom adresy pryznachennia
b copy_loop @ Povtoriuiemo kopiiuvannia

copy_done: @ Mitka zavershennia kopiiuvannia
ldr r0, =boot_done_msg @ Zavantazhuemo adresu povidomlennia
bl dbgput_line @ Vyvodymo povidomlennia v konsol

ldr r1, =_ram_start @ r1 = baza zavantazhenoho kernel u RAM
ldr r0, [r1] @ Zchytuemo pochatkove znachennia MSP iz tablytsi vektoriv kernel
msr msp, r0 @ Peremykaiemo stek na stek kernel

ldr r0, =0xE000ED08 @ Adresa reiestru SCB->VTOR
ldr r2, =_ram_start @ Nova baza tablytsi vektoriv
str r2, [r0] @ Pereadresovuemo VTOR na tablytsiu kernel
dsb @ Zavershennia operatsii zapysu pered perekhodom
isb @ Onovlennia konveiera komand pered perekhodom

ldr lr, =bootload_end @ Hotuiemo rezervnu adresu povernennia
add lr, lr, #1 @ Dodaiemo Thumb-bit do LR

ldr r0, [r1, #4] @ Zchytuemo adresu RESET-obrobnyka kernel
bx r0 @ Peredaiemo keruvannia zavantazhenii prohrami

bootload_end: @ Mitka na vypadok povernennia z kernel
b bootload_end @ Yakshcho kernel povernuvsia, zatsykliuemosia
