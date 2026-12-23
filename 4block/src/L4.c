#include "serial.h"
#define ADC1B 0x40012000u
#define REF_MV 3000u  // Change to measured VDDA in millivolts if needed
static volatile u32 ADC_result,ready,outside;
void ADC_IRQHandler(void){
    u32 flags=R(ADC1B);
    if(flags&4){
        ADC_result=R(ADC1B+0x3c); // JDR1
        outside=flags&1;
        R(ADC1B)=0;
        ready=1;
    }
}
static u32 sample4(void){
    ready=0; R(ADC1B+8)|=BIT(22);
    while(!ready){}
    return ADC_result;
}
static u32 mv(u32 code){return (code*REF_MV+2047)/4095;}
static u32 isqrt32(u32 v){
    u32 r=0;
    for(u32 b=32768;b;b>>=1)if((r+b)*(r+b)<=v)r+=b;
    return r;
}
static void print100(u32 x){
    number(x/100);sendByte('.');sendByte(48+(x/10)%10);sendByte(48+x%10);
}
ENTRY {
    board();analog4();serial();
    AP2|=BIT(8);(void)AP2;
    R(ADC1B+12+4)=7u<<12; // SMPR2, channel 4, 480 cycles
    R(ADC1B+0x38)=4u<<15; // one injected conversion, JSQ4
    R(ADC1B+0x24)=2600*4095/REF_MV;
    R(ADC1B+0x28)=100*4095/REF_MV;
    R(ADC1B+4)=BIT(7)|BIT(22)|BIT(9)|4; // JEOCIE, JAWDEN, AWDSGL
    IRQ(18); R(ADC1B+8)=1;
    u32 t=ms;while(ms-t<2){}
    u32 watch=0;
    message("ADC1 PA4 / USER: window on/off\r\n");
    for(;;){
        if(pressed())watch^=1;
        u32 s=0,q=0,a=0,h=0,lo=4095,hi=0,first=0,mean=0;
        for(u32 j=0;j<64;j++){
            u32 sum=0;
            for(u32 k=0;k<32;k++){
                u32 v=sample4();sum+=v;
                if(k==0){first=v;s+=v;q+=v*v;}
                if(v<lo)lo=v;
                if(v>hi)hi=v;
            }
            // Keep 3 fractional bits and remove a common offset later.
            mean=(sum+16)/32;
            u32 y=(sum+2)/4; a+=y;h+=y*y;
        }
        u32 m=mv(mean);
        leds(watch&&outside?15:m<600?RED:m<1200?BLUE:m<1800?GREEN:m<2400?ORANGE:0);
        message(watch?"AWD ":"RUN ");
        message("RAW=");number(first);message(" AVG32=");number(mean);
        message(" mV~");number(m);
        // 64*sum(x*x)-sum(x)^2. Unsigned arithmetic modulo 2^32.
        // At span <= 200 the final numerator fits even in 1/8 LSB units.
        if(hi-lo<=200){
            u32 raw=isqrt32(64*q-s*s),avg=isqrt32(64*h-a*a);
            message(" SD1=");print100((raw*100+32)/64);
            message(" SD32=");print100((avg*100+256)/512);
            message(" K=");
            if(avg&&raw)print100(raw*800/avg);else message("n/a");
        }else message(" MOVING");
        message("\r\n");
        t=ms;while(ms-t<180){if(pressed())watch^=1;}
    }
}
