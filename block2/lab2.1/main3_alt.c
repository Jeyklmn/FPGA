#include "../common/gpio.h"

int main(void)
{
    leds_init();
    buttons_init();

    for (;;) {

        uint8_t state = buttons_down();

        if (state & _BV(4)) {
            state |= _BV(0);
        }

        leds_write(state);
    }
}