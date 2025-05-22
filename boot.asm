bits 16

%define CR0_PROTECTED_MODE (1<<0)
%define CR0_PAGING         (1<<31)

section .text.boot
global boot
boot:
    cli

    lgdt [gdtr]

    mov eax, cr0
    or eax, CR0_PROTECTED_MODE
    mov cr0, eax

    jmp 0x8:pmode_boot


bits 32

pmode_boot:
    mov ax, 0x10
    mov ss, ax
    mov ds, ax
    mov es, ax

    hlt
    jmp boot


gdt:
    times 8 db 0

    ; flat 4gb code, ring 0
    dw 0xffff                   ; limit 15..0
    dw 0                        ; base 15..0
    db 0                        ; base 23..16
    db 0b10011010               ; present, ring 0, code segment, readable
    db 0b10001111               ; limit 19..16, 4kb granularity
    db 0                        ; base 31..24

    ; flat 4gb data, ring 0
    dw 0xffff                   ; limit 15..0
    dw 0                        ; base 15..0
    db 0                        ; base 23..16
    db 0b10010010               ; present, ring 0, data segment, writable
    db 0b10001111               ; limit 19..16, 4kb granularity
    db 0                        ; base 31..24

gdtr:
    dw (gdtr - gdt) - 1
    dd gdt
