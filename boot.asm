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

    jmp gdt.kcode:pmode


bits 32

pmode:
    mov ax, gdt.kdata
    mov ss, ax
    mov ds, ax
    mov es, ax

    hlt
    jmp pmode


%include "descriptor.inc"

gdt:
    times 8 db 0
    GDTENTRY .kcode, 0, 0xfffff, D_PRESENT | D_GRANULAR | D_RING(0) | D_CODE | DX_READABLE
    GDTENTRY .kdata, 0, 0xfffff, D_PRESENT | D_GRANULAR | D_RING(0) | D_DATA | DD_WRITABLE
gdtr:
    dw (gdtr - gdt) - 1
    dd gdt
