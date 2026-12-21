#ifndef LABS_GPIO_H
#define LABS_GPIO_H

#include <avr/io.h>
#include <stdint.h>
#include <util/delay.h>

#define LEDS_B_MASK 0x3Fu

#define BUTTONS_D_MASK 0x3Fu

static inline void leds_init(void)
{
    PORTB &= ~LEDS_B_MASK;
    DDRB |= LEDS_B_MASK;
}

static inline void leds_write(uint8_t value)
{
    PORTB = (PORTB & ~LEDS_B_MASK) | (value & LEDS_B_MASK);
}

static inline void buttons_init(void)
{
    DDRD &= ~BUTTONS_D_MASK;
    PORTD |= BUTTONS_D_MASK; 
}

static inline uint8_t buttons_down(void)
{
    uint8_t raw = (uint8_t)(~PIND & BUTTONS_D_MASK);
    
    static uint8_t stable_state = 0;
    
    if (raw != stable_state) {
        _delay_ms(20);
        raw = (uint8_t)(~PIND & BUTTONS_D_MASK);
        if (raw == stable_state) {
            return stable_state;
        }
        stable_state = raw;
    }
    
    return stable_state;
}

#endif