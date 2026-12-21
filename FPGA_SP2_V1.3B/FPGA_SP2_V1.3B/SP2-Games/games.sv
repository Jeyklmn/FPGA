module games #(
    parameter integer FLIGHT=0, MS=50000, BIT_CYCLES=434
)(
    input wire clk_50, key1, uart_rx,
    output wire uart_tx, led1, led2
);
    wire clk=clk_50;
    reg [3:0] power=15;
    always @(posedge clk) if (power!=0) power<=power-1'b1;
    wire boot=power!=0;
    wire [7:0] rx;
    wire valid;
    uart_receiver #(BIT_CYCLES) receiver(clk,boot,uart_rx,rx,valid);
    (* ASYNC_REG="TRUE" *) reg [1:0] sync_key=3;
    reg [15:0] divider=0;
    reg [14:0] samples=0;
    reg down=0, moved=0;
    reg [8:0] duration=0;
    reg press=0, tap=0, walk=0;
    reg [6:0] elapsed=0;
    wire ms_tick=divider==MS-1;
    wire [7:0] score;
    wire dead,won;
    wire [6:0] interval = FLIGHT ? 100-(score<30 ? score : 30) : 80;
    wire tick=ms_tick && elapsed>=interval-1;
    always @(posedge clk) begin
        sync_key<={sync_key[0],key1};
        divider<=ms_tick ? 0 : divider+1'b1;
        press<=0; tap<=0; walk<=0;
        if (ms_tick) begin
            elapsed<=tick ? 0 : elapsed+1'b1;
            samples<={samples[13:0],~sync_key[1]};
            if (&samples && !down) begin
                down<=1; press<=1; moved<=dead || won; duration<=0;
            end else if (!(|samples) && down) begin
                down<=0; tap<=!moved;
            end else if (down) begin
                if (duration==299) begin
                    walk<=1; moved<=1; duration<=100;
                end else duration<=duration+1'b1;
            end
        end
    end
    wire restart=boot || (valid && (rx=="r" || rx=="R")) || ((dead||won) && press);
    wire [7:0] lower=rx|8'h20;
    wire [3:0] arrows=valid ? {lower=="w",lower=="a",lower=="s",lower=="d"} : 0;
    assign led1=score[0];
    assign led2=dead || won;

    // 3-byte cursor home followed by 15 rows, including the status line.
    reg [4:0] col=0,row=0;
    reg sending=0;
    wire [7:0] pixel;
    generate if (FLIGHT) begin : air
        flight game(clk,restart,tick,press || (valid && rx==" "),
                    col,row-5'd2,pixel,score,dead,won);
    end else begin : ground
        maze game(clk,restart,walk,tap,arrows,col,row-5'd2,pixel,score,dead,won);
    end endgenerate

    wire [143:0] message = dead ? "LOST  KEY1/R retry" :
                           won  ? "WIN   KEY1/R retry" :
                           FLIGHT ? "KEY1/Space boost  " : "KEY1 turn/hold    ";
    reg [7:0] data;
    always @* begin
        if (row==0) data=col==0 ? 27 : col==1 ? "[" : "H";
        else if (col==26) data=13;
        else if (col==27) data=10;
        else if (row==1) begin
            case (col)
                0: data="P";
                1: data="T";
                2: data="S";
                4: data=48+score/10;
                5: data=48+score%10;
                3,6,7: data=" ";
                default: data=message[(25-col)*8 +: 8];
            endcase
        end else data=pixel;
    end
    wire ready;
    uart_transmitter #(BIT_CYCLES) sender(clk,boot,data,sending,ready,uart_tx);
    always @(posedge clk) begin
        if (tick && !sending) begin
            sending<=1; row<=0; col<=0;
        end else if (sending && ready) begin
            if ((row==0 && col==2) || col==27) begin
                col<=0;
                row<=row+1'b1;
                if (row==15) sending<=0;
            end else col<=col+1'b1;
        end
    end
endmodule
