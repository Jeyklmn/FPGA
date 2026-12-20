module top (
    input  logic clk50,
    output logic led1,
    output logic led2
);

    logic [31:0] cnt = 0; // »нициализаци€ нул€ дл€ корректного старта симул€ции/железа

    always_ff @(posedge clk50) begin
        cnt <= cnt + 1;
    end

    // — частотой 50 ћ√ц:
    // cnt[24] даст период ~0.67 сек (мигание каждые 0.33 сек)
    // cnt[25] даст период ~1.34 сек (мигание каждые 0.67 сек)
    assign led1 = cnt[24];
    assign led2 = cnt[25];

endmodule
