module uart_echo_tb;
    // The XSim runner applies 1 ns units and 1 ps resolution.
    localparam real BIT_TIME_NS = 1.0e9 / 115_200.0;
    reg clk_50m = 1'b0;
    reg uart_rx = 1'b1;
    wire uart_tx;

    always #10 clk_50m = ~clk_50m;

    uart_echo dut (
        .clk_50m(clk_50m),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx)
    );

    task automatic send_byte(input reg [7:0] value);
        uart_rx = 1'b0;
        #(BIT_TIME_NS);
        for (integer bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
            uart_rx = value[bit_index];
            #(BIT_TIME_NS);
        end
        uart_rx = 1'b1;
        #(BIT_TIME_NS);
    endtask

    task automatic expect_echo(input reg [7:0] expected);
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
        if (uart_tx !== 1'b1 || received !== expected)
            $fatal(1, "Expected echo %02h and a high stop bit. Got %02h, stop=%b",
                   expected, received, uart_tx);
    endtask

    initial begin
        #(2 * BIT_TIME_NS);
        fork
            send_byte(8'h31);
            expect_echo(8'h31);
        join
        #(2 * BIT_TIME_NS);

        // Hold the handshake busy even though the serial transmitter is idle.
        // This makes the buffering test independent of the TX clock-enable phase.
        force dut.tx_busy = 1'b1;
        send_byte(8'hA6);
        #(2 * BIT_TIME_NS);
        if (dut.pending_valid !== 1'b1 || dut.pending_data !== 8'hA6 ||
            dut.rx_ready !== 1'b0 || uart_tx !== 1'b1)
            $fatal(1, "Byte was not captured and held while TX was busy");
        #(2 * BIT_TIME_NS);
        if (dut.pending_valid !== 1'b1 || dut.pending_data !== 8'hA6 ||
            uart_tx !== 1'b1)
            $fatal(1, "Pending byte changed before TX became available");

        release dut.tx_busy;
        expect_echo(8'hA6);

        fork : check_no_duplicate
            begin
                @(negedge uart_tx);
                $fatal(1, "Unexpected extra UART frame after echo");
            end
            begin
                #(12 * BIT_TIME_NS);
            end
        join_any
        disable check_no_duplicate;

        $display("PASS: uart_echo_tb (0x31, 0xA6, busy TX, no duplicate)");
        $finish;
    end

    initial begin
        #1_000_000;
        $fatal(1, "Timed out waiting for UART echo");
    end
endmodule
