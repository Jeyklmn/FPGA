module terminal_frame #(
    parameter integer WIDTH = 38,
    parameter integer HEIGHT = 14,
    parameter integer REFRESH_MS = 80
) (
    input logic clk, reset, ms_tick,
    output logic snapshot,
    output logic [3:0] row,
    output logic [5:0] col,
    input logic [7:0] glyph,
    input logic tx_ready,
    output logic tx_valid,
    output logic [7:0] tx_data
);
    localparam integer REFRESH_WIDTH = $clog2(REFRESH_MS + 1);
    logic [REFRESH_WIDTH-1:0] delay_ms;
    enum logic [2:0] {IDLE, HOME, BODY, CR, LF, ERASE} state;
    logic [1:0] escape_pos;

    assign snapshot = !reset && state == IDLE && delay_ms == 0;
    assign tx_valid = !reset && state != IDLE;

    always_comb begin
        case (state)
            HOME: case (escape_pos) // ESC[H  - cursor to upper left
                0: tx_data = 8'h1b;
                1: tx_data = "[";
                default: tx_data = "H";
            endcase
            BODY: tx_data = glyph;
            CR: tx_data = 8'h0d;
            LF: tx_data = 8'h0a;
            ERASE: case (escape_pos) // ESC[J - clear old content below the frame
                0: tx_data = 8'h1b;
                1: tx_data = "[";
                default: tx_data = "J";
            endcase
            default: tx_data = " ";
        endcase
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            delay_ms <= '0;
            row <= '0;
            col <= '0;
            escape_pos <= '0;
        end else if (snapshot) begin
            state <= HOME;
            delay_ms <= REFRESH_WIDTH'(REFRESH_MS);
            row <= '0;
            col <= '0;
            escape_pos <= '0;
        end else begin
            if (ms_tick && delay_ms != 0)
                delay_ms <= delay_ms - 1'b1;

            if (tx_valid && tx_ready) begin
                case (state)
                    HOME, ERASE: if (escape_pos == 2) begin
                        if (state == HOME)
                            state <= BODY;
                        else
                            state <= IDLE;
                        escape_pos <= '0;
                    end else begin
                        escape_pos <= escape_pos + 1'b1;
                    end
                    BODY: if (col == 6'(WIDTH - 1))
                        state <= CR;
                    else
                        col <= col + 1'b1;
                    CR: state <= LF;
                    LF: if (row == 4'(HEIGHT - 1)) begin
                        state <= ERASE;
                    end else begin
                        row <= row + 1'b1;
                        col <= '0;
                        state <= BODY;
                    end
                    default: state <= IDLE;
                endcase
            end
        end
    end
endmodule
