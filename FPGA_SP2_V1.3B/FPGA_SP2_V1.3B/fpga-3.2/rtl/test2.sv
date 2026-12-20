`timescale 1ns/1ps

module test2 #(
    parameter integer HALF_PERIOD_CYCLES = 25_000_000
) (
    input wire clk,
    output wire led,
    output wire uart_tx
);
    reg previous_led = 1'b0;
    reg tx_pending = 1'b0;
    wire tx_busy;
    wire send_request = tx_pending && !tx_busy;

    led_blink #(.HALF_PERIOD_CYCLES(HALF_PERIOD_CYCLES)) blink (
        .clk(clk),
        .led(led)
    );

    always @(posedge clk) begin
        previous_led <= led;
        if (led != previous_led)
            tx_pending <= 1'b1;
        else if (send_request)
            tx_pending <= 1'b0;
    end

    uart uart_core (
        .din(8'h40),
        .wr_en(send_request),
        .clk_50m(clk),
        .tx(uart_tx),
        .tx_busy(tx_busy),
        .rx(1'b1),
        .rdy(),
        .rdy_clr(1'b1),
        .dout()
    );
endmodule
