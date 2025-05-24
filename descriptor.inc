;;;; -*- mode: nasm -*-

%define D_PRESENT (1<<7)

%define D_DATA   (0b10<<3)
%define D_CODE   (0b11<<3)
%define D_TASK   (0b01001)
%define D_SYSTEM 0

%define D_RING(n) ((0b11&(n))<<6)

%define D_ACCESSED 1

%define DD_EXPAND_DOWN (1<<2)
%define DD_WRITABLE    (1<<1)

%define DX_CONFORMING (1<<2)
%define DX_READABLE   (1<<1)

%define D_GRANULAR (1<<15)
%define DD_BIG     (1<<14)
%define DX_32BIT   (1<<14)

%macro DTENTRY 3               ; base, limit, flags
    dw (%2) & 0xffff                                ; limit 15..0
    dw (%1) & 0xffff                                ; base 15..0
    db ((%1) >> 16) & 0xff                          ; base 23..16
    db (%3) & 0xff                                  ; type, protection, presence
    db (((%3) >> 8) & 0xf0) | (((%2) >> 16) & 0x0f) ; limit 19..16, more flags
    db ((%1) >> 24) & 0xff                          ; base 31..24
%endmacro

%macro GDTENTRY 4               ; label, base, limit, flags
global %1
    %1: equ $ - kernel$gdt
    DTENTRY %2, %3, %4
%endmacro
