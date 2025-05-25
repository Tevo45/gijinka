bits 16

section .text.boot

extern bios$lose

extern descriptor$set_base
extern descriptor$set_limit

extern kernel$main
extern kernel$kernel_base
extern kernel$page_count

extern phys$zero_base
extern vmm$zero_length

extern phys$page_directory
extern phys$page_tables
extern vmm$page_table_count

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
    and al, 0xfe                ; avoid writing bit 0 (fast reset)
    out 0x92, al

    mov cx, 32
.test_92:
    call test_a20
    jne .end
    loop .test_92

.no_92:

    ; not much else to try
    mov si, no_a20
    jmp bios$lose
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
    mov fs, ax
    mov gs, ax

    ; does the 16-bit SP value remain valid here?

    ; we'll have to zero the PD/PT storage anyway; might as well do
    ; everything now
    call zero_heap

    call set_up_paging

    mov byte [0xb8000], '?'

    jmp kernel$main


zero_heap:
    push edi
    cld

    mov edi, phys$zero_base
    mov ecx, vmm$zero_length

    rep stosb

    pop edi
    ret

%define P_PRESENT    (1<<0)
%define P_READ_WRITE (1<<1)
%define P_USER_MODE  (1<<2)

set_up_paging:
    ; r/w identity map the first megabyte
    mov eax, phys$page_tables
    mov ecx, 0
    or ecx, P_PRESENT | P_READ_WRITE
.make_identity_map:
    mov [eax], ecx
    add eax, 0x4
    add ecx, 0x1000
    cmp ecx, 0x400000
    jl .make_identity_map

    ; map the kernel at kernel$virtual_base
    mov edx, 0
    mov ecx, kernel$kernel_base
    or ecx, P_PRESENT | P_READ_WRITE
.make_kernel_map:
    mov [eax+edx*4], ecx
    add ecx, 0x1000
    inc edx
    cmp edx, kernel$page_count
    jl .make_kernel_map

    ; set up page directory
    mov edx, 0
    mov eax, phys$page_directory
    mov ecx, phys$page_tables
    or ecx, P_PRESENT
.make_directory_entry:
    mov [eax+edx*4], ecx
    add ecx, 0x1000
    inc edx
    cmp edx, vmm$page_table_count
    jl .make_directory_entry

    ; load the mappings and enable paging
    mov cr3, eax

    mov eax, cr0
    or eax, CR0_PAGING
    mov cr0, eax

    ret

%include "descriptor.inc"

section .data.boot

gdt:
    times 8 db 0
    GDTENTRY .kcode, 0, 0xfffff, D_PRESENT | D_GRANULAR | D_RING(0) | D_CODE | DX_READABLE | DX_32BIT
    GDTENTRY .kdata, 0, 0xfffff, D_PRESENT | D_GRANULAR | D_RING(0) | D_DATA | DD_WRITABLE

    ; the address of a label isn't known until link time, so we'll
    ; have to patch it in at runtime
    GDTENTRY .ktask, 0, 0, D_GRANULAR | D_RING(0) | D_TASK

gdtr:
    dw (gdtr - gdt) - 1
    dd gdt


ktask:
    times 103 db 0
.size: equ $ - ktask
