AS=riscv64-elf-as
ASFLAGS=-march=rv64im -mabi=lp64
LD=riscv64-elf-ld

.PHONY: all clean

all: main

main: main.o
	$(LD) -o $@ $^

main.o: main.s
	$(AS) $(ASFLAGS) -o $@ $^

clean:
	rm -rf main.o main
