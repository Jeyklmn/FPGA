#include <stdbool.h>
#include <stdint.h>
#include <avr/interrupt.h>
#include <util/atomic.h>

#define TIMER_CLOCK  (_BV(CS01) | _BV(CS00))    
#define TICKS_PER_MS (F_CPU / 64UL / 1000UL)   

_Static_assert(F_CPU % 64000UL == 0, "Timer0 ticks per millisecond must be integral");

static volatile uint32_t overflows;

ISR(TIMER0_OVF_vect)
{
    ++overflows;
}

static void timer_enable(bool running)
{
    TCCR0B = running ? TIMER_CLOCK : 0;
}

static void timer_init(void)
{
    timer_enable(false);
    TCCR0A = 0;                   
    TCNT0  = 0;
    TIFR0  = _BV(TOV0);
    TIMSK0 = _BV(TOIE0);        
    timer_enable(true);
}

static uint32_t timer_now(void)
{
    uint32_t high;
    uint8_t  low;
    ATOMIC_BLOCK(ATOMIC_RESTORESTATE) {
        high = overflows;
        low  = TCNT0;
        if (TIFR0 & _BV(TOV0)) {
            ++high;
            low = TCNT0;
        }
    }
    return (high << 8) | low;     
}

#define TIMER_UNITS_PER_MS TICKS_PER_MS  
#include "blink.h"

int main(void)
{
    run_blink();
}