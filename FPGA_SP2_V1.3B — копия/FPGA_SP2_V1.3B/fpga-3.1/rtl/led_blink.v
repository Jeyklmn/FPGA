`timescale 1ns/1ps

module led_blink #(
    // Number of rising clock edges between output transitions. Must be >= 1.
    parameter integer HALF_PERIOD_CYCLES = 25_000_000
) (
    input wire clk,
    output reg led = 1'b0
);
    localparam integer COUNTER_WIDTH =
        (HALF_PERIOD_CYCLES > 1) ? $clog2(HALF_PERIOD_CYCLES) : 1;
    localparam [COUNTER_WIDTH-1:0] LAST_COUNT = HALF_PERIOD_CYCLES - 1;

    reg [COUNTER_WIDTH-1:0] count = {COUNTER_WIDTH{1'b0}};

    always @(posedge clk) begin
        if (count == LAST_COUNT) begin
            count <= {COUNTER_WIDTH{1'b0}};
            led <= ~led;
        end else begin
            count <= count + 1'b1;
        end
    end
endmodule
