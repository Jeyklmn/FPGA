`timescale 1ns/1ps

module button_leds_tb;
    reg key1;
    wire led1;
    wire led2;

    button_leds dut (
        .key1(key1),
        .led1(led1),
        .led2(led2)
    );

    task automatic check_state(input reg key_level, input reg [1:0] expected);
        key1 = key_level;
        #10;
        if ({led1, led2} !== expected)
            $fatal(1, "KEY1=%b: expected LED1/LED2=%b, got %b",
                   key1, expected, {led1, led2});
    endtask

    initial begin
        check_state(1'b1, 2'b10); // Initially released
        check_state(1'b0, 2'b01); // Pressed
        check_state(1'b1, 2'b10); // Released again

        $display("PASS: button_leds_tb");
        $finish;
    end
endmodule
