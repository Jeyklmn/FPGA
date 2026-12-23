`timescale 1ns/1ps

module test1 (
    input wire clk,
    output wire led
);
    led_blink blink (
        .clk(clk),
        .led(led)
    );
endmodule
