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
    mov ax, sectors_to_load
    call set_up_drive_parameters
    call load_bootstrap
    jc lose

    jmp boot

lose:
    mov si, error
    call putln

halt:
    cli
    hlt
    jmp halt


    ; configure drive parameters as appropriate for calling
    ; load_bootstrap
    ; wants: dl = drive number
    ; clobbers: cx, dh
set_up_drive_parameters:
    ; TODO if loading from a hard drive, adjust starting CHS based on
    ; MBR partition location
    mov ch, 0
    mov cl, 2
    mov dh, 0
    ret


    ; read a sector into memory, retrying multiple times if needed.
    ; wants:
    ;   al = sector count
    ;   ch = cylinder offset
    ;   cl = sector offset
    ;   dh = head offset
    ;   dl = drive number
    ; clobbers: ax, si, bp
    ; flags: carry on error
load_sector:
    mov si, 3                   ; retries
    mov ah, 0x2
    mov bp, ax
.try:
    int 0x13
    jnc .end
    dec si                      ; dec doesn't affect cf
    jz .end
    mov ah, 0
    int 0x13                    ; reset drive before retrying
    mov ax, bp
    jmp .try
.end:
    ret


    ; load the bootstrap code into memory
    ; wants:
    ;   ax = sector count
    ;   bx = target address
    ;   dl = drive number
    ;   ch = initial cylinder offset
    ;   cl = initial sector offset
    ;   dh = initial head offset
    ; clobbers: ax, bx, cx, si, di, bp, dh
load_bootstrap:
    ; mov al, 1
    ; call load_sector
    ; ret
    ; TODO take into account initial sector offset
    div byte [sectors]
    movzx di, al
    shr ax, 8
    dec di
.loop:
    mov al, [sectors]
.call:
    push al
    call load_sector
    jc .end

    ; TODO increment target addr., sector, cylinder, head as needed
    ; pop al
    ; add cl, al
    ; shl ax, 9
    ; add bx, ax                  ; what it this overflows the segment?

    dec di
    jc .loop
.end:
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
extern sectors_to_load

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
