module maze(
    input wire clk, reset, step, turn,
    input wire [3:0] arrows,
    input wire [4:0] x, y,
    output reg [7:0] pixel,
    output reg [7:0] score,
    output reg dead,
    output wire won
);
    // Row-major 17 x 9, bit zero is the upper left corner.
    localparam [152:0] WALL = 153'h1ffff8200dd6f621039c738088ded760083ffff;
    localparam [152:0] STARS = 153'h1010000000008000010000000010100000;
    reg [152:0] stars, wave;
    reg [7:0] player, guard;
    reg [1:0] dir, moves;
    assign won = stars == 0;
    wire [1:0] heading = arrows[0]?0:arrows[1]?1:arrows[2]?2:arrows[3]?3:dir;
    wire [7:0] dest = heading==0 ? player+1 : heading==1 ? player+17 :
                      heading==2 ? player-1 : player-17;
    // Flood fill one distance layer per clock. Border walls prevent wraparound.
    wire [152:0] spread = (wave | wave<<1 | wave>>1 | wave<<17 | wave>>17) & ~WALL;
    wire [7:0] next_guard = wave[guard-17]?guard-17:wave[guard+17]?guard+17:
                            wave[guard-1]?guard-1:guard+1;
    always @(posedge clk) begin
        if (reset) begin
            player<=18; guard<=134; stars<=STARS; score<=0;
            moves<=0; dir<=0; dead<=0; wave<=0;
        end else if (!dead && !won) begin
            if (wave!=0) begin
                if (spread[guard]) begin
                    guard<=next_guard;
                    dead<=next_guard==player;
                    wave<=0;
                end else wave<=spread;
            end else if (turn) dir<=dir+1'b1;
            else if (step || |arrows) begin
                dir<=heading;
                if (!WALL[dest]) begin
                    player<=dest;
                    if (dest==guard) dead<=1;
                    else begin
                        if (stars[dest]) begin
                            stars[dest]<=0;
                            score<=score+1'b1;
                        end
                        if (moves==2) begin
                            moves<=0;
                            wave<=153'b1 << dest;
                        end else moves<=moves+1'b1;
                    end
                end
            end
        end
    end
    wire [7:0] pos = y*17+x;
    always @* begin
        if (x>=17 || y>=9) pixel=" ";
        else if (pos==guard) pixel="X";
        else if (pos==player)
            case(dir)
                0: pixel=">";
                1: pixel="v";
                2: pixel="<";
                3: pixel="^";
            endcase
        else if (WALL[pos]) pixel="#";
        else if (stars[pos]) pixel="*";
        else pixel=" ";
    end
endmodule
