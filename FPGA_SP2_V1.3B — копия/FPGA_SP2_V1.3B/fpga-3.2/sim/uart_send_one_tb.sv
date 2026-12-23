module uart_send_one_tb;
    // The XSim runner applies 1 ns units and 1 ps resolution.
    localparam integer INTERVAL_CYCLES = 5_000;
    localparam real BIT_TIME_NS = 1.0e9 / 115_200.0;

    reg clk_50m = 1'b0;
    wire uart_tx;
    integer cycle = 0;
    integer expected_request_cycle = INTERVAL_CYCLES;

    always #10 clk_50m = ~clk_50m;

    uart_send_one #(.SEND_INTERVAL_CYCLES(INTERVAL_CYCLES)) dut (
        .clk_50m(clk_50m),
        .uart_tx(uart_tx)
    );

    always @(posedge clk_50m) begin
        cycle = cycle + 1;
        if (dut.send_request) begin
            if (cycle != expected_request_cycle)
                $fatal(1, "Request at cycle %0d, expected %0d",
                       cycle, expected_request_cycle);
            expected_request_cycle = expected_request_cycle + INTERVAL_CYCLES;
        end
    end

    task automatic expect_ascii_one;
        reg [7:0] received;
        @(negedge uart_tx);
        #(BIT_TIME_NS / 2.0);
        if (uart_tx !== 1'b0)
            $fatal(1, "Invalid UART start bit");

        for (integer bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
            #(BIT_TIME_NS);
            received[bit_index] = uart_tx;
        end

        #(BIT_TIME_NS);
        if (uart_tx !== 1'b1)
            $fatal(1, "Invalid UART stop bit");
        if (received !== 8'h31)
            $fatal(1, "Expected ASCII 0x31, got 0x%02h", received);
    endtask

    initial begin
        #1;
        if (uart_tx !== 1'b1)
            $fatal(1, "UART TX must start idle high");
        repeat (3) expect_ascii_one();
        $display("PASS: uart_send_one_tb (three ASCII 0x31 frames)");
        $finish;
    end

    initial begin
        #1_000_000;
        $fatal(1, "Timed out waiting for periodic UART transmission");
    end
endmodule
