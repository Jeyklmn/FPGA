#include "board.h"
ENTRY {
    board();
    u32 start=ms;
#ifdef CHASE
    // Clockwise on MB997 seen from the component side, USB ST-LINK up.
    u32 pos=0, step=1, hold=0, frozen=0, dark=0;
    for(;;){
        u32 down=button(), now=ms;
        if(down){
            if(!hold){ frozen=now; hold=1; }
            continue;
        }
        if(hold){ start+=now-frozen; step=4-step; hold=0; }
        if(now-start>=300){
            start+=300; dark^=1;
            if(!dark) pos=(pos+step)&3;
        }
        leds(dark?0:BIT(pos));
    }
#else
    u32 blue=0;
    for(;;){
        if(pressed()){blue^=1;start=ms;}
        u32 half=blue?1500:4000;
        leds(((ms-start)/half)&1?0:(blue?BLUE:RED));
    }
#endif
}
