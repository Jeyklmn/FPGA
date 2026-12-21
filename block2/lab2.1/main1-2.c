#include <util/delay.h>
#include "../common/gpio.h"

#define SNAKE_SIZE 4u
#define LED_COUNT 6u

static uint8_t snake_mask(uint8_t head)
{
    uint8_t mask = 0;
    for (uint8_t i = 0; i < SNAKE_SIZE; ++i) {
        mask |= _BV((head + LED_COUNT - i) % LED_COUNT);
    }
    return mask;
}

int main(void)
{
    leds_init();
    buttons_init();
    
    uint8_t head = SNAKE_SIZE - 1;
    for (;;) {
        leds_write(snake_mask(head));
        _delay_ms(1000);
        
        uint8_t step = (buttons_down() & 0x01) ? LED_COUNT - 1 : 1;
        head = (head + step) % LED_COUNT;
    }
}