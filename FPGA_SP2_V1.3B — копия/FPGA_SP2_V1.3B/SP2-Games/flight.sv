module flight(
    input wire clk, reset, tick, boost,
    input wire [4:0] x,y,
    output reg [7:0] pixel, score,
    output reg dead,
    output wire won
);
    reg signed [8:0] altitude, speed;
    reg [4:0] a,b;
    reg [3:0] gap_a,gap_b;
    reg [7:0] seed;
    reg running, pending;
    assign won = score==99;
    wire signed [8:0] velocity = (boost || pending) ? -9'sd6 :
                                speed<9'sd8 ? speed+9'sd1 : speed;
    wire signed [8:0] future = altitude+velocity;
    function automatic blocked(input [4:0] row, input [3:0] gap);
        blocked = row<gap || row>=gap+5;
    endfunction
    always @(posedge clk) begin
        if (reset) begin
            altitude<=48; speed<=0; running<=0; pending<=0;
            a<=14; b<=26; gap_a<=4; gap_b<=2; seed<=17;
            score<=0; dead<=0;
        end else if (!dead && !won) begin
            if (!running) seed<=seed+1'b1;
            if (boost) pending<=1;
            if (tick && (running || pending || boost)) begin
                running<=1; pending<=0;
                altitude<=future; speed<=velocity;
                a<=a==0 ? 23 : a-1'b1;
                b<=b==0 ? 23 : b-1'b1;
                if (a==0 || b==0) begin
                    seed<=seed*109+89;
                    if (a==0) gap_a<=1+seed[7:4]%6;
                    else gap_b<=1+seed[7:4]%6;
                end
                if (future<0 || future>=96 ||
                    (a==5 && blocked(future[7:3],gap_a)) ||
                    (b==5 && blocked(future[7:3],gap_b))) dead<=1;
                else if (a==5 || b==5) score<=score+1'b1;
            end
        end
    end
    always @* begin
        if (y==0 || y==13) pixel="-";
        else if (x==0 || x==25) pixel="|";
        else if (x==5 && y-1==altitude[7:3]) pixel=">";
        else if ((x-1==a && blocked(y-1,gap_a)) ||
                 (x-1==b && blocked(y-1,gap_b))) pixel="#";
        else pixel=" ";
    end
endmodule
