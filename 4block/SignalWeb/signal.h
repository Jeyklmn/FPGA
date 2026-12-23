#pragma once
#define VREF_MV 3000u
// Codes 0..4095. For ratio, one unit corresponds to 1 V.
static unsigned calculate(unsigned a,unsigned b,unsigned mode,unsigned k,unsigned *status){
    unsigned v;
    *status=0;
    if(mode==1){
        if(b<16){*status=2;return 0;}
        unsigned den=b*VREF_MV;
        v=(unsigned)((a*4095ull*1000u+den/2)/den);
    }else if(mode==2) v=(a+k/2)/k;
    else if(mode==3) v=(a+b+k/2)/k;
    else v=a+b;
    if(v>4095){*status=1;return 4095;}
    return v;
}
