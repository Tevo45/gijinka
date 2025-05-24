bits 32

section .text

global kernel$main
kernel$main:
    mov byte [0xb8000], '!'
.halt:
    hlt
    jmp .halt


%include "descriptor.inc"

global kernel$gdt
kernel$gdt:
    times 8 db 0
    GDTENTRY .kcode, 0, 0xfffff, D_PRESENT | D_GRANULAR | D_RING(0) | D_CODE | DX_READABLE
    GDTENTRY .kdata, 0, 0xfffff, D_PRESENT | D_GRANULAR | D_RING(0) | D_DATA | DD_WRITABLE

    ; the address of a label isn't known until link time, so we'll
    ; have to patch it in at runtime
    GDTENTRY .ktask, 0, 0, D_GRANULAR | D_RING(0) | D_TASK


global kernel$gdtr
kernel$gdtr:
    dw (kernel$gdtr - kernel$gdt) - 1
    dd kernel$gdt


global kernel$ktask
kernel$ktask:
    times 103 db 0
global .size
.size: equ $ - kernel$ktask
