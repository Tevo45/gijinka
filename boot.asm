bits 16

section .text.boot

extern bios.lose

    ; attempt to enable the A20 line
    ; clobbers: ax, cx, si, di, fs, gs
enable_a20:
    mov ax, 0
    mov fs, ax
    not ax
    mov gs, ax

    mov si, 0x7dfe
    mov di, 0x7e0e

    ; check if it isn't already enabled
    call test_a20
    jne .end

    ; try asking the BIOS to enable it for us
    mov ax, 0x2401
    int 0x15

    call test_a20
    jne .end

    ; try asking the keyboard controller instead
    call .flush_8042
    mov al, 0xd1
    out 0x64, al
    call .flush_8042
    mov al, 0xdf
    out 0x60, al
    call .flush_8042

    mov cx, 32
.test_kbd:
    call test_a20
    jne .end
    loop .test_kbd

    ; try IO port 0x92
    in al, 0x92
    test al, 0b10               ; avoid writing if it's already set
    jnz .no_92
    or al, 0b10
    and al, 0xfe                ; avoid writing bit 0
    out 0x92, al

    mov cx, 32
.test_92:
    call test_a20
    jne .end
    loop .test_92

.no_92:

    ; not much else to try
    mov si, no_a20
    jmp bios.lose
.end:
    ret

.flush_8042:                    ; stolen from https://aeb.win.tue.nl/linux/kbd/A20.html
    in al, 0x64
    test al, 0x2
    jnz .flush_8042
    ret

test_a20:
    mov ax, [fs:si]
    cmp [gs:di], ax
    jne .end

    not word [fs:si]
    mov ax, [fs:si]
    cmp [gs:di], ax

    not word [fs:si]
.end:
    ret

section .data.boot

no_a20:
    db "A20 disabled", 0


%define CR0_PROTECTED_MODE (1<<0)
%define CR0_PAGING         (1<<31)

section .text.boot

global boot
boot:
    cli

    call enable_a20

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

    sti

    hlt
    jmp pmode


%include "descriptor.inc"

section .data.boot

gdt:
    times 8 db 0
    GDTENTRY .kcode, 0, 0xfffff, D_PRESENT | D_GRANULAR | D_RING(0) | D_CODE | DX_READABLE
    GDTENTRY .kdata, 0, 0xfffff, D_PRESENT | D_GRANULAR | D_RING(0) | D_DATA | DD_WRITABLE
gdtr:
    dw (gdtr - gdt) - 1
    dd gdt
