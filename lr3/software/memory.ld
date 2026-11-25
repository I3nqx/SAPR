ENTRY(_start)
MEMORY { ram (rwx) : ORIGIN = 0x0000, LENGTH = 16K }
SECTIONS {
    .entry 0x0000 : { KEEP(*(.entry)) } > ram
    .exceptions 0x0020 : { KEEP(*(.exceptions)) } > ram
    .text : { *(.text*) *(.rodata*) } > ram
    .data : { *(.data*) *(.sdata*) } > ram
    .bss (NOLOAD) : { *(.bss*) *(.sbss*) *(COMMON) } > ram
    __stack_top = ORIGIN(ram) + LENGTH(ram);
}
