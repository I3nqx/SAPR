    .section .entry, "ax"
    .global _start
_start:
    movia sp, __stack_top
    call main
1:  br 1b

    .section .exceptions, "ax"
    .global exception_handler
exception_handler:
    br exception_handler
