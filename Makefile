NASM:=nasm
NASMFLAGS:=-f elf

QEMU:=qemu-system-i386
QEMUFLAGS:=

CC:=clang
CFLAGS:=-ffreestanding --target=i386-none -m16

LD:=ld
LDFLAGS:=-m elf_i386 -T link.ld

O:=o

OBJ=\
	vbr.$(O) \
	boot.$(O)

BIN=gijinka.img

all: $(BIN)

.asm.o:
	$(NASM) $(NASMFLAGS) -o $*.o -l $*.listing $<

.c.o:
	$(CC) $(CFLAGS) -c -o $*.o $<

$(BIN): $(OBJ) link.ld
	$(LD) $(LDFLAGS) -o $(BIN) $(OBJ)

clean:
	rm -f $(OBJ) $(BIN) *.listing

qemu: $(BIN)
	$(QEMU) -fda $(BIN) $(QEMUFLAGS)

.SUFFIXES: .asm
.PHONY: all clean qemu
