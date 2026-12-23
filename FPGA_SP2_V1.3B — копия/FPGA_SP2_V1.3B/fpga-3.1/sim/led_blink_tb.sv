`timescale 1ns/1ps

module led_blink_tb;
    localparam integer HALF_PERIOD_CYCLES = 3;

    reg clk = 1'b0;
    wire led;
    wire led_each_cycle;

    integer cycle;
    reg expected_led;

    always #10 clk = ~clk;

    led_blink #(.HALF_PERIOD_CYCLES(HALF_PERIOD_CYCLES)) dut (
        .clk(clk),
        .led(led)
    );

    led_blink #(.HALF_PERIOD_CYCLES(1)) dut_each_cycle (
        .clk(clk),
        .led(led_each_cycle)
    );

    initial begin
        #1;
        if ({led, led_each_cycle} !== 2'b00)
            $fatal(1, "Expected both outputs to start at zero");

        for (cycle = 1; cycle <= 12; cycle = cycle + 1) begin
            @(posedge clk);
            #1;
            expected_led = (cycle / HALF_PERIOD_CYCLES) % 2 == 1;
            if (led !== expected_led)
                $fatal(1, "Cycle %0d: expected led=%b, got %b",
                       cycle, expected_led, led);
            if (led_each_cycle !== cycle[0])
                $fatal(1, "Cycle %0d: expected led_each_cycle=%b, got %b",
                       cycle, cycle[0], led_each_cycle);
        end

        $display("PASS: led_blink_tb");
        $finish;
    end
endmodule
