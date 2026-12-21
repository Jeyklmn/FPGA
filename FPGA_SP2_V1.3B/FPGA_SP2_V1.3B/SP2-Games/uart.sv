module uart_receiver #(
    parameter integer BIT_CYCLES = 434
) (
    input  logic clk, reset, serial_in,
    output logic [7:0] data,
    output logic valid
);
    (* ASYNC_REG = "TRUE" *) logic rx_meta = 1'b1;
    (* ASYNC_REG = "TRUE" *) logic rx_sync = 1'b1;

    always_ff @(posedge clk) begin
        rx_meta <= serial_in;
        rx_sync <= rx_meta;
    end

    localparam integer COUNT_WIDTH = $clog2(BIT_CYCLES);
    logic [COUNT_WIDTH-1:0] remaining;
    logic [7:0] received;
    logic [2:0] bit_index;
    enum logic [1:0] {IDLE, START, DATA, STOP} state;

    always_ff @(posedge clk) begin
        valid <= 1'b0;
        if (reset) begin
            state <= IDLE;
            remaining <= '0;
            received <= '0;
            data <= '0;
            bit_index <= '0;
        end else if (remaining != 0) begin
            remaining <= remaining - 1'b1;
        end else begin
            case (state)
                IDLE: if (!rx_sync) begin
                    state <= START;
                    remaining <= COUNT_WIDTH'(BIT_CYCLES / 2 - 1);
                end
                START: if (!rx_sync) begin
                    state <= DATA;
                    bit_index <= '0;
                    remaining <= COUNT_WIDTH'(BIT_CYCLES - 1);
                end else begin
                    state <= IDLE;
                end
                DATA: begin
                    received[bit_index] <= rx_sync;
                    remaining <= COUNT_WIDTH'(BIT_CYCLES - 1);
                    if (bit_index == 7)
                        state <= STOP;
                    else
                        bit_index <= bit_index + 1'b1;
                end
                STOP: begin
                    if (rx_sync) begin
                        data <= received;
                        valid <= 1'b1;
                    end
                    state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

module uart_transmitter #(
    parameter integer BIT_CYCLES = 434
) (
    input  logic clk, reset,
    input  logic [7:0] data,
    input  logic valid,
    output logic ready, serial_out
);
    localparam integer COUNT_WIDTH = $clog2(BIT_CYCLES);
    logic [COUNT_WIDTH-1:0] remaining;
    logic [9:0] shift;
    logic [3:0] bits_left;

    assign ready = bits_left == 0;
    assign serial_out = shift[0];

    always_ff @(posedge clk) begin
        if (reset) begin
            shift <= '1;
            bits_left <= '0;
            remaining <= '0;
        end else if (ready) begin
            if (valid) begin
                shift <= {1'b1, data, 1'b0};
                bits_left <= 4'd10;
                remaining <= COUNT_WIDTH'(BIT_CYCLES - 1);
            end
        end else if (remaining != 0) begin
            remaining <= remaining - 1'b1;
        end else begin
            shift <= {1'b1, shift[9:1]};
            bits_left <= bits_left - 1'b1;
            remaining <= COUNT_WIDTH'(BIT_CYCLES - 1);
        end
    end
endmodule
