module tb;
    reg clk=0, key1=1, rx=1;
    always #1 clk=~clk;
    wire tx,tx2,l1,l2,l3,l4;
    games #(0,600,8) m(clk,key1,rx,tx,l1,l2);
    games #(1,600,8) f(clk,key1,rx,tx2,l3,l4);
    task cycles(input integer n);
        repeat(n) @(negedge clk);
    endtask
    task send(input [7:0] c);
        integer i;
        begin
            rx=0; cycles(8);
            for(i=0;i<8;i=i+1) begin rx=c[i]; cycles(8); end
            rx=1; cycles(16);
        end
    endtask
    task read_byte(input [7:0] expected);
        integer i;
        reg [7:0] c;
        begin
            @(negedge tx); cycles(12);
            for(i=0;i<8;i=i+1) begin c[i]=tx; cycles(8); end
            if (!tx || c!==expected) $fatal(1,"UART %h",c);
        end
    endtask
    reg [335:0] route="ddaassdssassddddddddwwwwdwwdassdddssddssaa";
    integer j;
    initial begin
        read_byte(27); read_byte("["); read_byte("H"); read_byte("P");
        send("d"); send("d");
        if (m.score!==1) $fatal(1,"star");
        send("d"); cycles(160);
        if (m.ground.game.guard==134) $fatal(1,"guard");
        send("r");
        key1=0; cycles(600*50); key1=1; cycles(600*70);
        if (m.ground.game.dir!==1 || !f.air.game.running) $fatal(1,"tap");
        key1=0; cycles(600*340); key1=1; cycles(600*30);
        if (m.ground.game.player!==35 || m.ground.game.dir!==1) $fatal(1,"hold");
        cycles(600*1800);
        if (f.dead!==1) $fatal(1,"gravity");
        send("R");
        if (f.dead!==0 || m.score!==0) $fatal(1,"restart");
        for (j=41;j>=0;j=j-1) begin
            send(route[j*8 +: 8]); cycles(160);
        end
        if (m.won!==1 || m.score!==6) $fatal(1,"maze win");
        $display("PASS"); $finish;
    end
    initial #4000000 $fatal(1,"timeout");
endmodule
