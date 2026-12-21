#ifndef LAB_2_3_BLINK_H
#define LAB_2_3_BLINK_H

#include <stdbool.h>
#include <stdint.h>
#include <avr/interrupt.h>
#include <util/delay.h>
#include "../common/gpio.h"

#ifndef BLINK_PERIOD_MS
#define BLINK_PERIOD_MS 4000UL
#endif

#define BLINK_LED_MASK  _BV(PB0) 
#define PRESS_LED_MASK  _BV(PB1)  
#define PAUSE_LED_MASK  _BV(PB2)  
#define PAUSE_BTN_MASK  _BV(PD4)   

#define DEBOUNCE_MS 25UL

#ifndef TIMER_UNITS_PER_MS
#error "Define TIMER_UNITS_PER_MS before including blink.h"
#endif

static void timer_init(void);
static void timer_enable(bool running);
static uint32_t timer_now(void);

static inline bool pause_button_pressed(void)
{
    return (PIND & PAUSE_BTN_MASK) == 0;  
}

static void run_blink(void)
{
    const uint32_t half_period = (BLINK_PERIOD_MS / 2UL) * TIMER_UNITS_PER_MS;

    leds_init();     
    buttons_init();   

    timer_init();
    sei();

    bool     paused  = false;
    bool     pressed = false;          
    uint32_t last    = timer_now();

    for (;;) {
        uint32_t now = timer_now();

        if ((uint32_t)(now - last) >= half_period) {
            PORTB ^= BLINK_LED_MASK;
            last += half_period;       
        }

        bool raw = pause_button_pressed();
        if (raw != pressed) {
            _delay_ms(DEBOUNCE_MS);   
            if (pause_button_pressed() == raw) {
                pressed = raw;
                if (pressed) {
                    PORTB |= PRESS_LED_MASK;
                    paused = !paused;
                    if (paused) {
                        PORTB |= PAUSE_LED_MASK;
                    } else {
                        PORTB &= ~PAUSE_LED_MASK;
                    }
                    timer_enable(!paused); 
                } else {
                    PORTB &= ~PRESS_LED_MASK;
                }
            }
        }
    }
}

#endif