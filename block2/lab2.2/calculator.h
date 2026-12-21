#ifndef LAB_2_2_CALCULATOR_H
#define LAB_2_2_CALCULATOR_H

#include <stdbool.h>
#include <stdint.h>
#include <util/delay.h>
#include "../common/gpio.h"

#define BTN_PLUS_MASK   _BV(0)             
#define BTN_MINUS_MASK  _BV(1)              
#define BTN_A_MASK      (_BV(2) | _BV(3))   
#define BTN_B_MASK      (_BV(4) | _BV(5))   
#define A_SHIFT         2
#define B_SHIFT         4

#define MAG_MASK        0x0Fu
#define SIGN_LED_MASK   _BV(4)
#define GROUP_LED_MASK  _BV(5)

#define TICK_MS          10u   
#define HOLD_TICKS       60u   
#define MODE_SHOW_TICKS  70u   
#define ERR_BLINK_TICKS  25u   

enum mode { PLUS, MINUS, MULTIPLY, DIVIDE };

static int8_t calculate(enum mode mode, int8_t a, int8_t b);

static uint8_t mode_preview_mask(enum mode m)
{
    return (uint8_t)_BV((uint8_t)m);
}

int main(void)
{
    leds_init();
    buttons_init();

    enum mode mode = PLUS;
    uint16_t preview = MODE_SHOW_TICKS;  

    bool     plus_prev = false, minus_prev = false;
    uint16_t plus_hold = 0,     minus_hold = 0;
    bool     plus_long = false, minus_long = false;

    uint16_t err_phase = 0;
    bool     err_on = false;

    for (;;) {
        uint8_t buttons = buttons_down();  

        bool plus_now  = (buttons & BTN_PLUS_MASK)  != 0;
        bool minus_now = (buttons & BTN_MINUS_MASK) != 0;

        if (plus_now) {
            if (plus_hold < HOLD_TICKS) {
                ++plus_hold;
                if (plus_hold == HOLD_TICKS) {
                    mode = MULTIPLY;
                    preview = MODE_SHOW_TICKS;
                    plus_long = true;
                }
            }
        } else {
            if (plus_prev && !plus_long && plus_hold > 0) {
                mode = PLUS;
                preview = MODE_SHOW_TICKS;
            }
            plus_hold = 0;
            plus_long = false;
        }
        plus_prev = plus_now;

        if (minus_now) {
            if (minus_hold < HOLD_TICKS) {
                ++minus_hold;
                if (minus_hold == HOLD_TICKS) {
                    mode = DIVIDE;
                    preview = MODE_SHOW_TICKS;
                    minus_long = true;
                }
            }
        } else {
            if (minus_prev && !minus_long && minus_hold > 0) {
                mode = MINUS;
                preview = MODE_SHOW_TICKS;
            }
            minus_hold = 0;
            minus_long = false;
        }
        minus_prev = minus_now;

        int8_t a = (int8_t)((buttons & BTN_A_MASK) >> A_SHIFT);
        int8_t b = (int8_t)((buttons & BTN_B_MASK) >> B_SHIFT);

        if (preview > 0) {
            --preview;
            leds_write(mode_preview_mask(mode));
            _delay_ms(TICK_MS);
            continue;
        }

        if (mode == DIVIDE && b == 0) {
            if (++err_phase >= ERR_BLINK_TICKS) {
                err_phase = 0;
                err_on = !err_on;
            }
            leds_write(err_on ? (uint8_t)(SIGN_LED_MASK | GROUP_LED_MASK) : 0u);
            _delay_ms(TICK_MS);
            continue;
        }
        err_phase = 0;
        err_on = false;

        int8_t result = calculate(mode, a, b);

        uint8_t out = 0;
        uint8_t mag;

        if (result < 0) {
            out |= SIGN_LED_MASK;
            mag = (uint8_t)(-result);
        } else {
            mag = (uint8_t)result;
        }

        out |= (uint8_t)(mag & MAG_MASK);

        if (mode == MULTIPLY || mode == DIVIDE) {
            out |= GROUP_LED_MASK;
        }

        leds_write(out);
        _delay_ms(TICK_MS);
    }
}

#endif