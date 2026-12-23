module terminal_keys (
    input  logic clk, reset,
    input  logic [7:0] byte_data,
    input  logic byte_valid,
    output logic [7:0] key,
    output logic key_valid
);
    logic [7:0] prefix;

    always_ff @(posedge clk) begin
        key_valid <= 1'b0;
        if (reset) begin
            prefix <= '0;
            key <= '0;
        end else if (byte_valid) begin
            prefix <= '0;
            if (byte_data[7] == 0) begin
                key <= byte_data;
                key_valid <= 1'b1;
            end else if (byte_data == 8'hd0 || byte_data == 8'hd1) begin
                prefix <= byte_data;
            end else begin
                // Also accept the literal Cyrillic keys a, d and r in UTF-8.
                case ({prefix, byte_data})
                    16'hd090, 16'hd0b0: begin key <= "a"; key_valid <= 1'b1; end
                    16'hd094, 16'hd0b4: begin key <= "d"; key_valid <= 1'b1; end
                    16'hd0a0, 16'hd180: begin key <= "r"; key_valid <= 1'b1; end
                    default: ;
                endcase
            end
        end
    end
endmodule
