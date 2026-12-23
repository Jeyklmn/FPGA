module uart_send_one #(
    // At 50 MHz, the default interval is one second.
    parameter integer SEND_INTERVAL_CYCLES = 50_000_000
) (
    input wire clk_50m,
    output wire uart_tx
);
    localparam integer COUNTER_WIDTH =
        (SEND_INTERVAL_CYCLES > 1) ? $clog2(SEND_INTERVAL_CYCLES) : 1;
    localparam [COUNTER_WIDTH-1:0] LAST_COUNT = SEND_INTERVAL_CYCLES - 1;

    reg [COUNTER_WIDTH-1:0] count = {COUNTER_WIDTH{1'b0}};
    wire tx_busy;
    wire interval_elapsed = (count == LAST_COUNT);
    wire send_request = interval_elapsed && !tx_busy;

    always @(posedge clk_50m) begin
        if (send_request)
            count <= {COUNTER_WIDTH{1'b0}};
        else if (!interval_elapsed)
            count <= count + 1'b1;
    end

    uart uart_core (
        .din(8'h31),
        .wr_en(send_request),
        .clk_50m(clk_50m),
        .tx(uart_tx),
        .tx_busy(tx_busy),
        .rx(1'b1),
        .rdy(),
        .rdy_clr(1'b1),
        .dout()
    );
endmodule
