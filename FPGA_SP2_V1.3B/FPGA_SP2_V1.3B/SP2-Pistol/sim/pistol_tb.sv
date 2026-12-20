`timescale 1ns/1ps
module pistol_tb;
    localparam integer CLK_HZ = 1_000_000;
    localparam integer BAUD = 125_000;
    localparam integer BIT_CYCLES = CLK_HZ / BAUD;
    logic clk = 0;
    always #500 clk = !clk;

    logic key_wire = 1;
    wire text_wire;
    wire [303:0] lines [0:13];
    wire [31:0] frame_count;

    terminal_game #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) dut (
        .clk(clk), .uart_rx(key_wire), .uart_tx(text_wire)
    );
    frame_monitor #(.BIT_CYCLES(BIT_CYCLES)) monitor (
        .clk(clk), .reset(dut.reset), .serial_in(text_wire),
        .lines(lines), .frames(frame_count)
    );

    task automatic send(input logic [7:0] data);
        @(negedge clk);
        key_wire = 0;
        repeat (BIT_CYCLES) @(negedge clk);
        for (integer bit_index = 0; bit_index < 8; bit_index++) begin
            key_wire = data[bit_index];
            repeat (BIT_CYCLES) @(negedge clk);
        end
        key_wire = 1;
        repeat (BIT_CYCLES) @(negedge clk);
    endtask

    function automatic logic begins_with(input logic [303:0] line, input string expected);
        for (integer i = 0; i < expected.len(); i++)
            if (line[303-i*8 -: 8] !== expected[i])
                return 0;
        return 1;
    endfunction

    task automatic expect_text(input integer row,
                               input string expected, input integer timeout_frames);
        logic matched;
        matched = 0;
        for (integer i = 0; i < timeout_frames && !matched; i++) begin
            @(frame_count);
            matched = begins_with(lines[row], expected);
        end
        if (!matched)
            $fatal(1, "Row %0d: expected '%s'", row, expected);
    endtask

    task automatic test_pistol;
        expect_text(3, "Rounds: 15 / 15", 2);
        send(" ");
        expect_text(3, "Rounds: 14 / 15", 3);
        // Cyrillic lowercase r.
        send(8'hd1);
        send(8'h80);
        expect_text(3, "Rounds: 15 / 15", 3);
        repeat (15) send(" ");
        send("R");
        expect_text(3, "Rounds: 00 / 15", 3);
        expect_text(12, "*** BOOM! ***", 6);
        expect_text(12, "Broken. Press Enter to start over", 12);
        send(" ");
        send("r");
        expect_text(3, "Rounds: 00 / 15", 3);
        send(8'h0d);
        expect_text(3, "Rounds: 15 / 15", 3);
        $display("PASS pistol: fire, reload, 15 rounds, explosion, broken state, restart");
    endtask

    initial begin
        test_pistol();
        $finish;
    end
    initial begin
        #9_000_000_000;
        $fatal(1, "Test timed out");
    end
endmodule

module frame_monitor #(
    parameter integer BIT_CYCLES = 8
) (
    input logic clk, reset, serial_in,
    output logic [303:0] lines [0:13],
    output integer frames = 0
);
    wire [7:0] data;
    wire valid;
    uart_receiver #(.BIT_CYCLES(BIT_CYCLES)) read_wire (
        .clk(clk), .reset(reset), .serial_in(serial_in), .data(data), .valid(valid)
    );
    integer phase = 0, row = 0, col = 0;
    logic [303:0] payload [0:13];
    logic [7:0] expected;

    always @(posedge clk) begin
        if (!reset && valid) begin
            expected = data;
            case (phase)
                0, 6: expected = 8'h1b;
                1, 7: expected = "[";
                2: expected = "H";
                4: expected = 8'h0d;
                5: expected = 8'h0a;
                8: expected = "J";
                default: ;
            endcase
            if (data !== expected)
                $fatal(1, "Invalid ANSI frame byte: phase %0d, got %02x", phase, data);
            case (phase)
                3: begin
                    if (data < 32 || data > 126) $fatal(1, "Non-ASCII glyph %02x", data);
                    payload[row][303-col*8 -: 8] <= data;
                    if (col == 37) phase <= 4;
                    else col <= col + 1;
                end
                5: begin
                    col <= 0;
                    if (row == 13) begin
                        row <= 0;
                        phase <= 6;
                    end else begin
                        row <= row + 1;
                        phase <= 3;
                    end
                end
                8: begin
                    for (integer i = 0; i < 14; i++)
                        lines[i] <= payload[i];
                    frames <= frames + 1;
                    phase <= 0;
                end
                default: phase <= phase + 1;
            endcase
        end
    end
endmodule
