NASM:=nasm
NASMFLAGS:=-gdwarf

QEMU:=qemu-system-i386
QEMUFLAGS:=
QEMUDEBUG:=-s -S -d int -no-reboot

CC:=clang
CFLAGS:=-ffreestanding --target=i386-none -m16

LD:=ld.lld
LDFLAGS:=-m elf_i386 -T link.ld

OBJCOPY:=objcopy

GDB:=gdb
GDBFLAGS:=
GDBTARGET:=localhost:1234

O:=o

OBJ=\
	vbr.$(O) \
	boot.$(O) \
	descriptor.$(O) \
	kernel.$(O)

NAME=gijinka
BIN=$(NAME).img
ELF=$(NAME).elf

all: $(BIN)

.asm.o:
	$(NASM) $(NASMFLAGS) -f elf -o $*.o -l $*.listing $<

.c.o:
	$(CC) $(CFLAGS) -c -o $*.o $<

.elf.img:
	$(OBJCOPY) -O binary $*.elf $*.img

$(ELF): $(OBJ) link.ld
	$(LD) $(LDFLAGS) -o $*.elf $(OBJ)

clean:
	rm -f $(OBJ) $(BIN) $(ELF) *.listing

qemu: $(BIN)
	$(QEMU) -fda $(BIN) $(QEMUFLAGS)

qemudebug: $(BIN)
	$(QEMU) -fda $(BIN) $(QEMUDEBUG) $(QEMUFLAGS)

gdb: $(ELF)
	$(GDB) $(GDBFLAGS) $(ELF) -ex "target remote $(GDBTARGET)"

.SUFFIXES: .asm .elf .img
.PHONY: all clean qemu
