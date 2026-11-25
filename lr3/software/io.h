#ifndef LAB_IO_H
#define LAB_IO_H

typedef unsigned int u32;
enum { UART_BASE = 0x10000, SWITCHES_BASE = 0x10010, LEDS_BASE = 0x10020 };

static inline u32 read_io(u32 addr)
{
    u32 value;
    __asm__ volatile ("ldwio %0, 0(%1)" : "=r"(value) : "r"(addr) : "memory");
    return value;
}

static inline void write_io(u32 addr, u32 value)
{
    __asm__ volatile ("stwio %0, 0(%1)" : : "r"(value), "r"(addr) : "memory");
}

static inline void uart_puts(const char *text)
{
    while (*text) {
        if (!(read_io(UART_BASE + 4) >> 16))
            return;
        write_io(UART_BASE, (u32)*text++);
    }
}

#endif
