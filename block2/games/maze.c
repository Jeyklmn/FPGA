#include "board.h"
#include <string.h>

#define W 17
#define H 9
static const char level[H][W+1] PROGMEM={
    "#################",
    "#  *  #    *    #",
    "# ### # ## #### #",
    "#   #   #    *  #",
    "##  ###   ###  ##",
    "# *    #    #   #",
    "# #### ## # ### #",
    "#    *    #  *  #",
    "#################"
};
static char map[H][W+1];
static uint8_t player, guard, score, total;
static const int8_t step[]={-W,W,-1,1};

static char tile(uint8_t p) { return map[p/W][p%W]; }

// Поиск в ширину от игрока. Для каждой клетки запоминаем шаг к нему.
static void chase(void)
{
    uint8_t queue[W*H], parent[W*H]={0};
    uint8_t head=0, tail=0;
    queue[tail++]=player;
    parent[player]=player;
    while (head<tail) {
        uint8_t p=queue[head++];
        for (uint8_t i=0;i<4;i++) {
            uint8_t q=p+step[i];
            if (tile(q)=='#' || parent[q]) continue;
            parent[q]=p;
            if (q==guard) { guard=p; return; }
            queue[tail++]=q;
        }
    }
}

static void draw(void)
{
    header(score);
    for (uint8_t p=0;p<W*H;p++) {
        put(p==guard?'X':p==player?'@':tile(p));
        if (p%W==W-1) PRINT("\033[K\r\n");
    }
}
int main(void)
{
    init_board();
    for (;;) {
        memcpy_P(map,level,sizeof map);
        player=W+1;
        guard=W*(H-1)-2;
        score=total=0;
        for (uint8_t p=0;p<W*H;p++) total+=tile(p)=='*';
        PRINT("\033[2J");
        uint8_t running=0, tick=0;
        while (player!=guard && score<total) {
            draw();
            PRINT("2 Up  3 Down  4 Left  5 Right\033[K");
            uint8_t keys=frame(165)|held;
            for (uint8_t i=0;i<4;i++) {
                if (!(keys & _BV(i+2))) continue;
                uint8_t q=player+step[i];
                if (tile(q)!='#') { player=q; running=1; }
                break;
            }
            if (player==guard) break;
            if (tile(player)=='*') {
                map[player/W][player%W]=' ';
                ++score;
            }
            if (running && score<total && ++tick==3) { chase(); tick=0; }
        }
        draw();
        if (score==total) PRINT("CLEARED!");
        else PRINT("CAUGHT!");
        PRINT("  5 Restart\033[K");
        while (!(frame(50)&_BV(5))) {}
    }
}
