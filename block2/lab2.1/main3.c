#include "../common/gpio.h"

int main(void)
{
    leds_init();
    buttons_init();
    for (;;) {
        leds_write(buttons_down());
    }
}