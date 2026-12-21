#include <stdbool.h>
#include <stdint.h>
#include <avr/interrupt.h>
#include <util/atomic.h>

#define TIMER_CLOCK  (_BV(CS01) | _BV(CS00))    
#define TICKS_PER_MS (F_CPU / 64UL / 1000UL)    

_Static_assert(F_CPU % 64000UL == 0 && TICKS_PER_MS >= 1 && TICKS_PER_MS <= 256,
               "Timer0 compare must provide a 1 ms tick");

static volatile uint32_t milliseconds;

ISR(TIMER0_COMPA_vect)
{
    ++milliseconds;
}

static void timer_enable(bool running)
{
    TCCR0B = running ? TIMER_CLOCK : 0;   
}

static void timer_init(void)
{
    timer_enable(false);
    TCCR0A = _BV(WGM01);          
    OCR0A  = TICKS_PER_MS - 1;    
    TCNT0  = 0;
    TIFR0  = _BV(OCF0A);          
    TIMSK0 = _BV(OCIE0A);         
    timer_enable(true);
}

static uint32_t timer_now(void)
{
    uint32_t snapshot;
    ATOMIC_BLOCK(ATOMIC_RESTORESTATE) {
        snapshot = milliseconds;
    }
    return snapshot;
}

#define TIMER_UNITS_PER_MS 1UL    
#include "blink.h"

int main(void)
{
    run_blink();
}