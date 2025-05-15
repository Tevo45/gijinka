bits 16

section .text.vbr

    ; load the rest of the program into memory, then jump to the
    ; 16-bit entry point.
load:
    ; set up stack and segment registers
    jmp 0:.next
.next:
    xor bx, bx
    mov ds, bx
    mov es, bx
    mov ss, bx
    mov sp, load

    mov bx, load_base
    call load_all
    jc lose

    jmp boot

lose:
    mov si, error
    call putln

halt:
    cli
    hlt
    jmp halt


load_all:
    ; TODO
    mov al, 1
    mov ch, 0
    mov cl, 2
    mov dh, 0
    ; mov bx, load_base
    mov ah, 0x2
    int 0x13

    ret


    ; print an ASCII character
    ; wants: al = character to print
    ; clobbers: ah
putc:
    mov ah, 0xe
    int 0x10
    ret


    ; print a null-terminated string
    ; wants: si = string to print
    ; clobbers: ax, si
puts:
    lodsb
    cmp al, 0
    je .end
    call putc
    jmp puts
.end:
    ret


    ; print a null-terminated string followed by a newline
    ; wants: si = string to print
    ; clobbers: ax, si
putln:
    call puts
    mov si, crlf
    call puts
    ret


    ; print a nibble in hex format
    ; wants: al = nibble to print
putx:
    push ax
    and al, 0xf
    cmp al, 9
    jg .alpha

    add al, '0'
    jmp .put
.alpha:
    add al, 'A'-10
.put:
    call putc
    pop ax
    ret


    ; print a byte in hex format
    ; wants: al = byte to print
putb:
    ror al, 4
    call putx
    ror al, 4
    call putx
    ret


    ; print a word in hex format
    ; wants: ax = word to print
putw:
    ror ax, 8
    call putb
    ror ax, 8
    call putb
    ret


    ; assume a 1.44MB floppy disk
    ; TODO attempt to get drive geometry from int 0x13/ah=0x8 instead
cylinders: db 80
heads: db 2
sectors: db 18

extern load_base
extern size_in_blocks

crlf: db 0xa, 0xd, 0
error: db "Eh?", 0


section .text.boot
boot:
    mov si, hello
    call putln
    call halt

hello:
    db "Hello from the second-stage bootloader!", 0

; global hello
; hello:
;     mov ah, 0x0e
;     mov si, message

; .loop:
;     lodsb
;     cmp al, 0
;     je .end
;     int 0x10
;     jmp .loop

; .end:
;     ret

; message:
;     db "Hello, BIOS!", 0x0d, 0x0a, 0
