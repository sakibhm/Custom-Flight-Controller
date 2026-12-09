
CC      = arm-none-eabi-gcc
OBJCOPY = arm-none-eabi-objcopy
SIZE    = arm-none-eabi-size

TARGET  = build/FC

CFLAGS  = -mcpu=cortex-m4 \
          -mthumb \
          -mfpu=fpv4-sp-d16 \
          -mfloat-abi=hard \
          -std=c11 \
          -Wall -Wextra \
          -ffreestanding \
          -fno-builtin \
          -ffunction-sections \
          -fdata-sections \
          -Iinc \
          -g -O0

LDFLAGS = -T linker/linker_STM32F446.ld \
          -nostdlib \
          -Wl,--gc-sections \
          -Wl,-Map=$(TARGET).map

# C source files
C_SOURCES = src/main.c

# Assembly source files
ASM_SOURCES = startup/startup_STM32F446.s

# Convert source filenames into object filenames
C_OBJECTS = $(patsubst src/%.c,build/%.o,$(C_SOURCES))
ASM_OBJECTS = $(patsubst startup/%.s,build/%.o,$(ASM_SOURCES))

OBJECTS = $(C_OBJECTS) $(ASM_OBJECTS)

all: $(TARGET).bin

# Link
$(TARGET).elf: $(OBJECTS)
	$(CC) $(CFLAGS) $(LDFLAGS) $^ -lgcc -o $@
	$(SIZE) $@

# ELF to binary
$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary $< $@

# Compile C files
build/%.o: src/%.c
	mkdir -p build
	$(CC) $(CFLAGS) -c $< -o $@

# Compile assembly files
build/%.o: startup/%.s
	mkdir -p build
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -rf build

flash: $(TARGET).bin
	st-flash write $(TARGET).bin 0x08000000

# Start ST-LINK GDB server
server:
	st-util -n

# Connect GDB to STM32
connectgdb: $(TARGET).elf
	gdb-multiarch $(TARGET).elf \
		-ex "target extended-remote :4242" \
		-ex "monitor halt" \
		-q

.PHONY: all clean flash server connectgdb
