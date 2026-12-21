#include "board.h"
#define W 24
#define H 12
#define SHIP 4
static int16_t height;
static int8_t speed;
static uint8_t gate[2], gap[2];
static uint16_t score;

static uint8_t rock(uint8_t x,uint8_t y)
{
    for (uint8_t i=0;i<2;i++)
        if (x==gate[i] && (y<gap[i] || y>=gap[i]+5)) return 1;
    return 0;
}
static void draw(void)
{
    header(score);
    PRINT("+------------------------+\033[K\r\n");
    for (uint8_t y=0;y<H;y++) {
        put('|');
        for (uint8_t x=0;x<W;x++)
            put(x==SHIP && height>=0 && y==height/8?'>':rock(x,y)?'#':' ');
        PRINT("|\033[K\r\n");
    }
    PRINT("+------------------------+\033[K\r\n");
}

int main(void)
{
    init_board();
    uint8_t seed=17;
    for (;;) {
        score=0;
        height=48;
        speed=0;
        gate[0]=14; gate[1]=26;
        gap[0]=4; gap[1]=2;
        PRINT("\033[2J");
        draw();
        PRINT("2 Launch / boost\033[K");
        while (!(frame(40)&_BV(2))) ++seed;
        uint8_t boost=1;
        PRINT("\r2 Boost\033[K");
        for (;;) {
            // Координаты в восьмых долях строки, ускорение 1 за такт.
            if (boost) speed=-6;
            else if (speed<8) ++speed;
            height+=speed;
            for (uint8_t i=0;i<2;i++) {
                if (!gate[i]) {
                    gate[i]=W-1;
                    seed=seed*109u+89u;
                    gap[i]=1+(seed>>4)%6;
                } else --gate[i];
            }
            if (height<0 || height>=H*8 || rock(SHIP,height/8)) break;
            for (uint8_t i=0;i<2;i++)
                if (gate[i]==SHIP && score<65535) ++score;
            draw();
            boost=frame(100 - (score<30 ? score : 30))&_BV(2);
        }
        draw();
        PRINT("CRASH!  5 Restart\033[K");
        while (!(frame(50)&_BV(5))) {}
    }
}
