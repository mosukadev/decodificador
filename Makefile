ASM = nasm
LD = ld

TARGET = Solucao_esqueleto

all: programa

programa: $(TARGET).asm
	$(ASM) -f elf64 $(TARGET).asm -o $(TARGET).o
	$(LD) $(TARGET).o -o $(TARGET)

clean:
	rm -f $(TARGET).o $(TARGET)

.PHONY: all clean