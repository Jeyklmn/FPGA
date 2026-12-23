ENTRY(reset407)
SECTIONS {
 . = 0x08000000;
 .vectors : { KEEP(*(.vectors)) }
 .text : { *(.text*) *(.rodata*) }
 .bss 0x20000000 (NOLOAD) : { *(.bss*) *(COMMON) }
 .data : { *(.data*) }
 ASSERT(SIZEOF(.bss) <= 4096, "BSS overflow")
 ASSERT(SIZEOF(.data) == 0, "Initialized data not supported")
 /DISCARD/ : { *(.ARM.exidx*) *(.comment*) *(.ARM.attributes*) *(.note*) }
}
