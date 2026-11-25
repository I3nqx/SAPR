#include "io.h"

int main(void)
{
    uart_puts("LR3: SW[7:0] -> LEDG[7:0]\n");
    for (;;)
        write_io(LEDS_BASE, read_io(SWITCHES_BASE));
}
