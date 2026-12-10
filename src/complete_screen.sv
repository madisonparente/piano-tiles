// Displays the level completion message after three song playthroughs.
module complete_screen (
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,

    output logic [3:0] red,
    output logic [3:0] green,
    output logic [3:0] blue
);
    localparam int TEXT_X = 204;
    localparam int TEXT_Y = 270;

    logic [10:0] text_x, text_y;
    logic [4:0] letter_position;
    logic [2:0] dot_col, dot_row;
    logic [7:0] letter;
    logic [34:0] letter_pixels;
    logic letter_on;

    //------------------------------------------------------------------
    // Draw "LEVEL COMPLETE" using the same five-by-seven font as home.
    //------------------------------------------------------------------
    always_comb begin : textdraw
        text_x = '0;
        text_y = '0;
        letter_position = '0;
        dot_col = '0;
        dot_row = '0;
        letter = " ";
        letter_pixels = '0;
        letter_on = 1'b0;

        if ((pixel_col >= TEXT_X) && (pixel_col < TEXT_X + 392) &&
            (pixel_row >= TEXT_Y) && (pixel_row < TEXT_Y + 28)) begin
            text_x = pixel_col - TEXT_X;
            text_y = pixel_row - TEXT_Y;
            letter_position = text_x / 28;
            dot_col = (text_x % 28) / 4;
            dot_row = text_y / 4;

            case (letter_position)
                5'd0: letter = "L";
                5'd1: letter = "E";
                5'd2: letter = "V";
                5'd3: letter = "E";
                5'd4: letter = "L";
                5'd6: letter = "C";
                5'd7: letter = "O";
                5'd8: letter = "M";
                5'd9: letter = "P";
                5'd10: letter = "L";
                5'd11: letter = "E";
                5'd12: letter = "T";
                5'd13: letter = "E";
                default: letter = " ";
            endcase

            case (letter)
                "C": letter_pixels = 35'b01111_10000_10000_10000_10000_10000_01111;
                "E": letter_pixels = 35'b11111_10000_10000_11110_10000_10000_11111;
                "L": letter_pixels = 35'b10000_10000_10000_10000_10000_10000_11111;
                "M": letter_pixels = 35'b10001_11011_10101_10101_10001_10001_10001;
                "O": letter_pixels = 35'b01110_10001_10001_10001_10001_10001_01110;
                "P": letter_pixels = 35'b11110_10001_10001_11110_10000_10000_10000;
                "T": letter_pixels = 35'b11111_00100_00100_00100_00100_00100_00100;
                "V": letter_pixels = 35'b10001_10001_10001_10001_10001_01010_00100;
                default: letter_pixels = '0;
            endcase

            if ((dot_col < 3'd5) && letter_pixels[34 - (dot_row * 5 + dot_col)])
                letter_on = 1'b1;
        end
    end

    //------------------------------------------------------------------
    // Color the completion screen green with white lettering.
    //------------------------------------------------------------------
    always_comb begin : colors
        red   = 4'h1;
        green = 4'h8;
        blue  = 4'h5;

        if (letter_on) begin
            red   = 4'hF;
            green = 4'hF;
            blue  = 4'hF;
        end
    end
endmodule
