#include "../../lr3/software/io.h"

#ifndef GROUP_NUMBER
#define GROUP_NUMBER 3
#endif

enum { APB_BASE = 0x10100, MASK = APB_BASE + 0x10 };

static int check(u32 address, u32 value)
{
    return read_io(address) == value;
}

int main(void)
{
    int ok = 1;
    write_io(APB_BASE, 0);
    ok &= check(MASK, 0xaaaaaaaa);
    write_io(APB_BASE, 1);
    ok &= check(MASK, 0x55555555);
    write_io(APB_BASE, GROUP_NUMBER);
    write_io(APB_BASE + 4, 0x01122026);
    write_io(APB_BASE + 8, 0x42657a7a);
    write_io(APB_BASE + 12, 0x4b6f6e73);
    ok &= check(APB_BASE, GROUP_NUMBER);
    ok &= check(APB_BASE + 4, 0x01122026);
    ok &= check(APB_BASE + 8, 0x42657a7a);
    ok &= check(APB_BASE + 12, 0x4b6f6e73);
    ok &= check(MASK, GROUP_NUMBER & 1 ? 0x55555555 : 0xaaaaaaaa);
    uart_puts(ok ? "LR4: APB PASS\n" : "LR4: APB FAIL\n");
    write_io(LEDS_BASE, ok ? 0x55 : 0xff);
    for (;;)
        __asm__ volatile ("nop");
}
