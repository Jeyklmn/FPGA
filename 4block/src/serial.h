#pragma once
#include "board.h"
#define U 0x40004400u
#define STATUS R(U)
#define DATA R(U+4)
#define CTRL R(U+12)
static volatile u8 tx[256],rx[64];
static volatile u32 tw,tr,rw,rr;
void USART2_IRQHandler(void){
    u32 sr=STATUS;
    if(sr&0x2f){
        u32 value=DATA, next=(rw+1)&63;
        if((sr&32)&&next!=rr){rx[rw]=(u8)value;rw=next;}
    }
    if((sr&128)&&(CTRL&128)){
        if(tr!=tw){DATA=tx[tr];tr=(tr+1)&255;}
        else CTRL&=~128u;
    }
}
static void serial(void){
    AP1|=BIT(17);(void)AP1;
    R(A)=(R(A)&~0xf0u)|0xa0;
    R(A+0x20)=(R(A+0x20)&~0xff00u)|0x7700;
    R(A+12)=(R(A+12)&~0xc0u)|0x40;
    R(U+8)=1667; // 16 MHz, 9600, 8N1
    CTRL=BIT(13)|BIT(5)|12; IRQ(38);
}
static void sendByte(u8 c){
    u32 next=(tw+1)&255;
    while(next==tr){}
    tx[tw]=c; tw=next; CTRL|=128;
}
static void message(const char *s){while(*s)sendByte((u8)*s++);}
static void number(u32 n){
    u8 digit[10]; u32 count=0;
    do{digit[count++]=(u8)(48+n%10);n/=10;}while(n);
    while(count)sendByte(digit[--count]);
}
