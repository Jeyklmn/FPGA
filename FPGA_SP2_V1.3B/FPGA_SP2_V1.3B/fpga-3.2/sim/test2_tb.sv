`timescale 1ns/1ps

module test2_tb;
    localparam integer HALF_PERIOD_CYCLES = 5_000;
    localparam real BIT_TIME_NS = 1.0e9 / 115_200.0;
    reg clk = 1'b0;
    wire led;
    wire uart_tx;

    always #10 clk = ~clk;

    test2 #(.HALF_PERIOD_CYCLES(HALF_PERIOD_CYCLES)) dut (
        .clk(clk),
        .led(led),
        .uart_tx(uart_tx)
    );

    task automatic expect_frame(input time led_edge);
        reg [7:0] received;
        @(negedge uart_tx);
        if ($realtime - led_edge > BIT_TIME_NS + 100.0)
            $fatal(1, "UART start arrived too late after the LED transition");
        #(BIT_TIME_NS / 2.0);
        if (uart_tx !== 1'b0)
            $fatal(1, "Invalid UART start bit");
        for (integer bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
            #(BIT_TIME_NS);
            received[bit_index] = uart_tx;
        end
        #(BIT_TIME_NS);
        if (uart_tx !== 1'b1 || received !== 8'h40)
            $fatal(1, "Expected 0x40 with high stop bit. Got %02h, stop=%b",
                   received, uart_tx);
    endtask

    initial begin
        #1;
        if ({led, uart_tx} !== 2'b01)
            $fatal(1, "Expected LED low and UART TX high at startup");
        for (integer edge_index = 1; edge_index <= 3; edge_index = edge_index + 1) begin
            @(led);
            if ($time != edge_index * HALF_PERIOD_CYCLES * 20 - 10 ||
                led !== edge_index[0])
                $fatal(1, "LED transition %0d was incorrect", edge_index);
            expect_frame($time);
        end
        $display("PASS: test2_tb (three LED transitions and three ASCII 0x40 frames)");
        $finish;
    end

    initial begin
        #1_000_000;
        $fatal(1, "Timed out waiting for LED transitions or UART frames");
    end
endmodule
