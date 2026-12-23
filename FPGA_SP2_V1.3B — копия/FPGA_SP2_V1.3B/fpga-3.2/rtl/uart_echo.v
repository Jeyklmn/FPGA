module uart_echo (
    input wire clk_50m,
    input wire uart_rx,
    output wire uart_tx
);
    (* ASYNC_REG = "TRUE" *) reg rx_meta = 1'b1;
    (* ASYNC_REG = "TRUE" *) reg rx_sync = 1'b1;

    reg [7:0] pending_data = 8'h00;
    reg pending_valid = 1'b0;

    wire tx_busy;
    wire rx_ready;
    wire [7:0] rx_data;
    wire send_request = pending_valid && !tx_busy;
    wire capture_rx = rx_ready && (!pending_valid || send_request);

    always @(posedge clk_50m) begin
        rx_meta <= uart_rx;
        rx_sync <= rx_meta;

        if (capture_rx) begin
            pending_data <= rx_data;
            pending_valid <= 1'b1;
        end else if (send_request) begin
            pending_valid <= 1'b0;
        end
    end

    uart uart_core (
        .din(pending_data),
        .wr_en(send_request),
        .clk_50m(clk_50m),
        .tx(uart_tx),
        .tx_busy(tx_busy),
        .rx(rx_sync),
        .rdy(rx_ready),
        .rdy_clr(capture_rx),
        .dout(rx_data)
    );
endmodule
