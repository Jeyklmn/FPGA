all: firmware/maze.hex firmware/flight.hex

firmware/%.hex: %.c board.h gpio.h
	avr-gcc -mmcu=atmega328p -DF_CPU=16000000UL -std=gnu11 -Os -Wall -Wextra -Werror $< -o $*.elf
	avr-size -C --mcu=atmega328p $*.elf
	avr-objcopy -O ihex -R .eeprom $*.elf $@
