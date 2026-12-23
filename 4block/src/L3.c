#include "serial.h"
ENTRY {
    board(); serial();
#ifdef DEMO
    u8 line[60]; u32 len=0;
    message("0\r\nHello World\r\n");
    message("USER: number / Enter: echo\r\n");
    for(;;){
        if(pressed()){number(1024060);message("\r\n");}
        if(rr==rw)continue;
        u8 c=rx[rr];rr=(rr+1)&63;
        if(c==13||c==10){
            if(len){for(u32 j=0;j<len;j++)sendByte(line[j]);message("\r\n");len=0;}
        }else if(len<60)line[len++]=c;
    }
#else
    u32 enabled=0, start[4];
    message("1 GREEN 2 ORANGE 3 RED 4 BLUE\r\n");
    for(;;){
        if(rr!=rw){
            u32 i=(u32)rx[rr]-49; rr=(rr+1)&63;
            if(i<4){
                enabled^=BIT(i);start[i]=ms;
                message(i==0?"GREEN ":i==1?"ORANGE ":i==2?"RED ":"BLUE ");
                message((enabled&BIT(i))?"BLINK 200 ms\r\n":"OFF\r\n");
            }
        }
        u32 pattern=0;
        for(u32 i=0;i<4;i++)if((enabled&BIT(i))&&((ms-start[i])%200<100))pattern|=BIT(i);
        leds(pattern);
    }
#endif
}

