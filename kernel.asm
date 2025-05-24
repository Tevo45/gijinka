bits 32

section .text

global kernel$main
kernel$main:
    mov byte [0xb8000], '!'
.halt:
    hlt
    jmp .halt
