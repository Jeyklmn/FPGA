`timescale 1ns/1ps

module button_leds (
    input wire key1,
    output wire led1,
    output wire led2
);
    // KEY1 is low when pressed. Both LEDs turn on when driven high.
    assign led1 = key1;
    assign led2 = ~key1;
endmodule
