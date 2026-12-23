// In Keil use the CMSIS device header. For the standalone image use MMIO.
#ifdef IMAGE
#include "board.h"
#define CLOCK AH
#define MODER_D R(D)
#define BSRR_D R(D+24)
#else
#include "stm32f4xx.h"
#define CLOCK RCC->AHB1ENR
#define MODER_D GPIOD->MODER
#define BSRR_D (*(volatile unsigned *)((unsigned)GPIOD+0x18u))
#define ENTRY int main(void)
#endif
ENTRY {
    CLOCK|=8; (void)CLOCK;
    MODER_D=(MODER_D&0x00ffffffu)|0x55000000u;
    unsigned i=0;
    for(;;){
#ifdef DEMO
        unsigned mask=(i&1)?0:4; // red blink
#else
        unsigned mask=1u<<(i&3); // green, orange, red, blue
#endif
        BSRR_D=(mask<<12)|((15u^mask)<<28);
        for(volatile unsigned j=0;j<600000;j++){}
        i++;
    }
}

