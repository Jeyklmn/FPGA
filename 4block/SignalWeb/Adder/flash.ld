ENTRY(reset407)
MEMORY {
 FLASH(rx) : ORIGIN = 0x08000000, LENGTH = 1024K
 RAM(rwx) : ORIGIN = 0x20000000, LENGTH = 128K
}
SECTIONS {
 .vectors : { KEEP(*(.vectors)) } >FLASH
 .text : { *(.text*) *(.rodata*) } >FLASH
 .ARM.exidx : { *(.ARM.exidx*) } >FLASH
 .data : { _data = .; *(.data*) . = ALIGN(4); _edata = .; } >RAM AT>FLASH
 _load = LOADADDR(.data);
 .bss (NOLOAD) : { _bss = .; *(.bss*) *(COMMON) . = ALIGN(4); _end = .; } >RAM
 ASSERT(_end <= 0x2001d000, "Reserve 12 KiB for stack")
}
