ASM = nasm
LD = ld

TARGET = decodificador

all: programa

programa: $(TARGET).asm
	$(ASM) -f elf64 $(TARGET).asm -o $(TARGET).o
	$(LD) $(TARGET).o -o $(TARGET)

clean:
	rm -f $(TARGET).o $(TARGET)

run:
	./$(TARGET)

.PHONY: all clean run