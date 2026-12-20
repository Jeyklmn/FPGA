module pistol_game #(
    parameter integer WIDTH = 38,
    parameter integer AMMO_MAX = 15, // 1 to 99 rounds
    parameter integer SHOT_MS = 160,
    parameter integer BLAST_MS = 640
) (
    input  logic clk, reset, ms_tick, key_valid,
    input  logic [7:0] key,
    input  logic snapshot,
    input  logic [3:0] row,
    input  logic [5:0] col,
    output logic [7:0] glyph
);
    typedef enum logic [2:0] {READY, SHOT, LAST_SHOT, BLAST, BROKEN} pistol_state;
    pistol_state state, frame_state;
    logic [6:0] ammo, frame_ammo;
    logic [15:0] timer_ms, frame_timer_ms;

    wire enter = key_valid && (key == 8'h0d || key == 8'h0a);
    wire reload = key_valid && (key == "r" || key == "R");
    wire fire = key_valid && key == " ";

    always_ff @(posedge clk) begin
        if (reset || enter) begin
            state <= READY;
            ammo <= 7'(AMMO_MAX);
            timer_ms <= '0;
        end else if (reload && (state == READY || state == SHOT)) begin
            state <= READY;
            ammo <= 7'(AMMO_MAX);
            timer_ms <= '0;
        end else if (fire && (state == READY || state == SHOT)) begin
            ammo <= ammo - 1'b1;
            timer_ms <= 16'(SHOT_MS);
            if (ammo == 1)
                state <= LAST_SHOT;
            else
                state <= SHOT;
        end else if (ms_tick && timer_ms != 0) begin
            timer_ms <= timer_ms - 1'b1;
            if (timer_ms == 1) begin
                case (state)
                    SHOT: state <= READY;
                    LAST_SHOT: begin
                        state <= BLAST;
                        timer_ms <= 16'(BLAST_MS);
                    end
                    BLAST: state <= BROKEN;
                    default: state <= READY;
                endcase
            end
        end
    end

    always_ff @(posedge clk) begin
        if (snapshot) begin
            frame_state <= state;
            frame_ammo <= ammo;
            frame_timer_ms <= timer_ms;
        end
    end

    // Use ASCII art, so the terminal needs no special font or code page.
    `define ROW_TEXT(s) ((WIDTH * 8)'(s) << (WIDTH * 8 - $bits(s)))
    logic [WIDTH*8-1:0] line;

    always_comb begin
        line = '0;
        case (row)
            0: line = `ROW_TEXT("PISTOL");
            1: line = `ROW_TEXT("Space  Fire   R  Reload   Enter  Reset");
            3: line = `ROW_TEXT("Rounds: 00 / 00");
            12: case (frame_state)
                READY:     line = `ROW_TEXT("Ready");
                SHOT:      line = `ROW_TEXT("Bang!");
                LAST_SHOT: line = `ROW_TEXT("Last round!");
                BLAST:     line = `ROW_TEXT("*** BOOM! ***");
                BROKEN:    line = `ROW_TEXT("Broken. Press Enter to start over");
                default:   line = '0;
            endcase
            default: begin
                case (frame_state)
                    BLAST: if (frame_timer_ms > 16'(BLAST_MS / 2)) begin
                        case (row)
                            6: line = `ROW_TEXT("        *   .   +");
                            7: line = `ROW_TEXT("          +***+    *");
                            8: line = `ROW_TEXT("      .  **BOOM**");
                            9: line = `ROW_TEXT("          +***+  .");
                            default: line = '0;
                        endcase
                    end else begin
                        case (row)
                            5: line = `ROW_TEXT("       *           *");
                            7: line = `ROW_TEXT("    .     *     *      .");
                            8: line = `ROW_TEXT("           . .");
                            9: line = `ROW_TEXT("     *                *");
                            default: line = '0;
                        endcase
                    end
                    BROKEN: case (row)
                        7: line = `ROW_TEXT("          __     ..");
                        8: line = `ROW_TEXT("      ___/ /    xx");
                        9: line = `ROW_TEXT("     /___ /");
                        default: line = '0;
                    endcase
                    default: case (row)
                        6: line = `ROW_TEXT("         ___________");
                        7: if (frame_state == SHOT || frame_state == LAST_SHOT)
                            line = `ROW_TEXT("    ____/___________]  **    o");
                        else
                            line = `ROW_TEXT("    ____/___________]");
                        8: line = `ROW_TEXT("   /___   ___/");
                        9: line = `ROW_TEXT("      /  /");
                        10: line = `ROW_TEXT("     /__/");
                        default: line = '0;
                    endcase
                endcase
            end
        endcase

        glyph = line[(WIDTH-1-int'(col))*8 +: 8];
        if (glyph == 0)
            glyph = " ";
        if (row == 3) begin
            case (col)
                8:  glyph = "0" + 8'(frame_ammo / 7'd10);
                9:  glyph = "0" + 8'(frame_ammo % 7'd10);
                13: glyph = "0" + 8'(AMMO_MAX / 10);
                14: glyph = "0" + 8'(AMMO_MAX % 10);
                default: ;
            endcase
        end
    end
    `undef ROW_TEXT
endmodule
