#include "io.h"

/* Use a shorter dwell time when exercising an entire cycle in RTL simulation. */
#ifndef PHASE_TICKS
#define PHASE_TICKS 1000000u
#endif

enum {
    MAIN_GREEN = 1u << 0, MAIN_YELLOW = 1u << 1, MAIN_RED = 1u << 2,
    SIDE_GREEN = 1u << 3, SIDE_YELLOW = 1u << 4, SIDE_RED = 1u << 5
};

struct phase { u32 lamps, weight; };
static const struct phase phases[] = {
    {MAIN_GREEN | SIDE_RED, 4},  /* main road, 2 lanes */
    {MAIN_YELLOW | SIDE_RED, 1},
    {MAIN_RED | SIDE_RED, 1},
    {MAIN_RED | SIDE_GREEN, 2},  /* side road, 1 lane */
    {MAIN_RED | SIDE_YELLOW, 1},
    {MAIN_RED | SIDE_RED, 1}
};

int main(void)
{
    uart_puts("LR3: traffic-light model (2 + 1 lanes)\n");
    for (;;) {
        unsigned i;
        for (i = 0; i < sizeof phases / sizeof phases[0]; ++i) {
            u32 tick;
            write_io(LEDS_BASE, phases[i].lamps);
            for (tick = phases[i].weight * PHASE_TICKS; tick; --tick)
                __asm__ volatile ("nop");
        }
    }
}
