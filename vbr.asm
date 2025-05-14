bits 16
; org 0x7c00

extern main

section .text.vbr
global start
start:
    call main


global halt
halt:
    cli
    hlt
    jmp halt


global hello
hello:
    mov ah, 0x0e
    mov si, message

.loop:
    lodsb
    cmp al, 0
    je .end
    int 0x10
    jmp .loop

.end:
    ret

message:
    db "Hello, BIOS!", 0x0d, 0x0a, 0
