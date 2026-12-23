// STM32F407VG, Discovery MB997. All builds start on the internal 16 MHz HSI.
#pragma once
typedef unsigned int u32;
typedef unsigned short u16;
typedef unsigned char u8;
#define R(a) (*(volatile u32 *)(a))
#define RCC 0x40023800u
#define AH R(RCC+0x30)
#define AP1 R(RCC+0x40)
#define AP2 R(RCC+0x44)
#define A 0x40020000u
#define D 0x40020c00u
#define USER (R(A+0x10)&1u)
#define BIT(n) (1u<<(n))
#define IRQ(n) R(0xe000e100u+4*((n)/32))=BIT((n)%32)
#define GREEN 1u
#define ORANGE 2u
#define RED 4u
#define BLUE 8u
static volatile u32 ms, edge;
void SysTick_Handler(void){ ++ms; }
void EXTI0_IRQHandler(void){
    R(0x40013c14)=1;  // EXTI pending, write 1 to clear
    edge=ms;
}
static void leds(u32 pattern){
    R(D+0x18)=((pattern&15)<<12)|((~pattern&15)<<28);
}
static void board(void){
    // For Keil projects SystemInit may already have selected PLL.
    R(RCC)|=1;
    while(!(R(RCC)&2)){}
    R(RCC+8)&=~3u;
    while(R(RCC+8)&12){}
    R(RCC)&=~BIT(24);
    while(R(RCC)&BIT(25)){}
    R(RCC+8)=0;
    AH|=9; (void)AH;
    R(D)=(R(D)&~0xff000000u)|0x55000000u;
    leds(0);
    R(A)&=~3u; R(A+12)=(R(A+12)&~3u)|2;
    AP2|=BIT(14);(void)AP2;
    R(0x40013808)&=~15u; // EXTI0 on PA0
    R(0x40013c08)|=1; R(0x40013c0c)|=1;
    R(0x40013c14)=1; R(0x40013c00)|=1;
    IRQ(6);
    R(0xe000e014)=15999; R(0xe000e018)=0; R(0xe000e010)=7;
}
static u32 button(void){
    static u32 state;
    if((u32)(ms-edge)>=25) state=USER;
    return state;
}
static u32 pressed(void){
    static u32 previous;
    u32 b=button(), rising=b&&!previous;
    previous=b;return rising;
}
static void analog4(void){
    // Keep the onboard CS43L22 in reset. PA4 is also audio WS.
    R(D+0x18)=BIT(20); R(D)=(R(D)&~(3u<<8))|BIT(8);
    R(A)|=3u<<8; R(A+12)&=~(3u<<8);
}
#ifdef IMAGE
#define ENTRY void run(void)
#else
#define ENTRY int main(void)
#endif
