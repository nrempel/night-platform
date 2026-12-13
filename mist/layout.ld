ENTRY(_start)
PHDRS {
  code PT_LOAD FILEHDR PHDRS FLAGS(5);
  ram PT_LOAD FLAGS(6);
  stack PT_GNU_STACK FLAGS(6);
}
SECTIONS {
  . = 0x400000 + SIZEOF_HEADERS;
  .text : { *(.text*) *(.rodata*) } :code
  . = ALIGN(4096);
  .bss (NOLOAD) : { *(.bss*) } :ram
  /DISCARD/ : { *(.comment) *(.note*) *(.eh_frame*) }
}
