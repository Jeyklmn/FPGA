module pistol_top (
    input wire clk_50, uart_rx,
    output wire uart_tx
);
    terminal_game board (
        .clk(clk_50), .uart_rx(uart_rx), .uart_tx(uart_tx)
    );
endmodule

module terminal_game #(
    parameter integer CLK_HZ = 50_000_000,
    parameter integer BAUD = 115_200
) (
    input  logic clk, uart_rx,
    output logic uart_tx
);
    localparam integer BIT_CYCLES = (CLK_HZ + BAUD / 2) / BAUD;
    localparam integer CYCLES_PER_MS = CLK_HZ / 1000;
    localparam integer MS_WIDTH = $clog2(CYCLES_PER_MS);
    localparam integer WIDTH = 38;

    // Vivado maps the initial value to the FPGA's register INIT bits.
    logic [MS_WIDTH:0] startup_count = '0;
    wire reset = !startup_count[MS_WIDTH];
    logic [MS_WIDTH-1:0] ms_count;
    wire ms_tick = ms_count == MS_WIDTH'(CYCLES_PER_MS - 1);

    always_ff @(posedge clk) begin
        if (reset) begin
            startup_count <= startup_count + 1'b1;
            ms_count <= '0;
        end else if (ms_tick) begin
            ms_count <= '0;
        end else begin
            ms_count <= ms_count + 1'b1;
        end
    end

    wire [7:0] rx_byte, key, glyph, tx_data;
    wire rx_valid, key_valid, snapshot, tx_valid, tx_ready;
    wire [3:0] row;
    wire [5:0] col;

    uart_receiver #(.BIT_CYCLES(BIT_CYCLES)) rx (
        .clk(clk), .reset(reset), .serial_in(uart_rx), .data(rx_byte), .valid(rx_valid)
    );
    terminal_keys keys (
        .clk(clk), .reset(reset), .byte_data(rx_byte), .byte_valid(rx_valid),
        .key(key), .key_valid(key_valid)
    );
    uart_transmitter #(.BIT_CYCLES(BIT_CYCLES)) tx (
        .clk(clk), .reset(reset), .data(tx_data), .valid(tx_valid),
        .ready(tx_ready), .serial_out(uart_tx)
    );
    terminal_frame #(.WIDTH(WIDTH)) frame (
        .clk(clk), .reset(reset), .ms_tick(ms_tick), .snapshot(snapshot),
        .row(row), .col(col), .glyph(glyph), .tx_ready(tx_ready),
        .tx_valid(tx_valid), .tx_data(tx_data)
    );

    pistol_game #(.WIDTH(WIDTH)) game (
        .clk(clk), .reset(reset), .ms_tick(ms_tick),
        .key_valid(key_valid), .key(key), .snapshot(snapshot),
        .row(row), .col(col), .glyph(glyph)
    );
endmodule
