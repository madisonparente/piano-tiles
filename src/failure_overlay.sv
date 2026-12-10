// Displays the failure message over the stopped game screen.
module failure_overlay (
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,

    output logic        overlay_on,
    output logic [3:0] red,
    output logic [3:0] green,
    output logic [3:0] blue
);

    localparam int PANEL_LEFT = 155;
    localparam int PANEL_RIGHT = 645;
    localparam int PANEL_TOP = 200;
    localparam int PANEL_BOTTOM = 400;

    localparam int TITLE_X = 268;
    localparam int TITLE_Y = 232;
    localparam int PROMPT1_X = 211;
    localparam int PROMPT2_X = 184;
    localparam int PROMPT1_Y = 304;
    localparam int PROMPT2_Y = 351;

    logic [10:0] text_x, text_y;
    logic [4:0] letter_position;
    logic [2:0] dot_col, dot_row;
    logic [7:0] letter;
    logic [34:0] letter_pixels;
    logic title_on, prompt_on;
    logic border_on;

    //------------------------------------------------------------------
    // Draw the failure message with five-by-seven characters.
    //------------------------------------------------------------------
    always_comb begin : textdraw
        text_x = '0;
        text_y = '0;
        letter_position = '0;
        dot_col = '0;
        dot_row = '0;
        letter = " ";
        letter_pixels = '0;
        title_on = 1'b0;
        prompt_on = 1'b0;

        if ((pixel_col >= TITLE_X) && (pixel_col < TITLE_X + 264) &&
            (pixel_row >= TITLE_Y) && (pixel_row < TITLE_Y + 28)) begin
            text_x = pixel_col - TITLE_X;
            text_y = pixel_row - TITLE_Y;
            letter_position = text_x / 24;
            dot_col = (text_x % 24) / 4;
            dot_row = text_y / 4;

            case (letter_position)
                5'd0: letter = "Y";
                5'd1: letter = "O";
                5'd2: letter = "U";
                5'd4: letter = "F";
                5'd5: letter = "A";
                5'd6: letter = "I";
                5'd7: letter = "L";
                5'd8: letter = "E";
                5'd9: letter = "D";
                5'd10: letter = "!";
                default: letter = " ";
            endcase
        end
        else if ((pixel_col >= PROMPT1_X) && (pixel_col < PROMPT1_X + 378) &&
                 (pixel_row >= PROMPT1_Y) && (pixel_row < PROMPT1_Y + 21)) begin
            text_x = pixel_col - PROMPT1_X;
            text_y = pixel_row - PROMPT1_Y;
            letter_position = text_x / 18;
            dot_col = (text_x % 18) / 3;
            dot_row = text_y / 3;

            case (letter_position)
                5'd0: letter = "P";
                5'd1: letter = "R";
                5'd2: letter = "E";
                5'd3: letter = "S";
                5'd4: letter = "S";
                5'd6: letter = "U";
                5'd7: letter = "P";
                5'd9: letter = "T";
                5'd10: letter = "O";
                5'd12: letter = "T";
                5'd13: letter = "R";
                5'd14: letter = "Y";
                5'd16: letter = "A";
                5'd17: letter = "G";
                5'd18: letter = "A";
                5'd19: letter = "I";
                5'd20: letter = "N";
                default: letter = " ";
            endcase
        end
        else if ((pixel_col >= PROMPT2_X) && (pixel_col < PROMPT2_X + 432) &&
                 (pixel_row >= PROMPT2_Y) && (pixel_row < PROMPT2_Y + 21)) begin
            text_x = pixel_col - PROMPT2_X;
            text_y = pixel_row - PROMPT2_Y;
            letter_position = text_x / 18;
            dot_col = (text_x % 18) / 3;
            dot_row = text_y / 3;

            case (letter_position)
                5'd0: letter = "O";
                5'd1: letter = "R";
                5'd3: letter = "P";
                5'd4: letter = "R";
                5'd5: letter = "E";
                5'd6: letter = "S";
                5'd7: letter = "S";
                5'd9: letter = "D";
                5'd10: letter = "O";
                5'd11: letter = "W";
                5'd12: letter = "N";
                5'd14: letter = "T";
                5'd15: letter = "O";
                5'd17: letter = "G";
                5'd18: letter = "O";
                5'd20: letter = "H";
                5'd21: letter = "O";
                5'd22: letter = "M";
                5'd23: letter = "E";
                default: letter = " ";
            endcase
        end

        case (letter)
            "!": letter_pixels = 35'b00100_00100_00100_00100_00100_00000_00100;
            "A": letter_pixels = 35'b01110_10001_10001_11111_10001_10001_10001;
            "D": letter_pixels = 35'b11110_10001_10001_10001_10001_10001_11110;
            "E": letter_pixels = 35'b11111_10000_10000_11110_10000_10000_11111;
            "F": letter_pixels = 35'b11111_10000_10000_11110_10000_10000_10000;
            "G": letter_pixels = 35'b01111_10000_10000_10111_10001_10001_01111;
            "H": letter_pixels = 35'b10001_10001_10001_11111_10001_10001_10001;
            "I": letter_pixels = 35'b11111_00100_00100_00100_00100_00100_11111;
            "L": letter_pixels = 35'b10000_10000_10000_10000_10000_10000_11111;
            "M": letter_pixels = 35'b10001_11011_10101_10101_10001_10001_10001;
            "N": letter_pixels = 35'b10001_11001_10101_10011_10001_10001_10001;
            "O": letter_pixels = 35'b01110_10001_10001_10001_10001_10001_01110;
            "P": letter_pixels = 35'b11110_10001_10001_11110_10000_10000_10000;
            "R": letter_pixels = 35'b11110_10001_10001_11110_10100_10010_10001;
            "S": letter_pixels = 35'b01111_10000_10000_01110_00001_00001_11110;
            "T": letter_pixels = 35'b11111_00100_00100_00100_00100_00100_00100;
            "U": letter_pixels = 35'b10001_10001_10001_10001_10001_10001_01110;
            "W": letter_pixels = 35'b10001_10001_10001_10101_10101_10101_01010;
            "Y": letter_pixels = 35'b10001_10001_01010_00100_00100_00100_00100;
            default: letter_pixels = '0;
        endcase

        if ((dot_col < 3'd5) && (dot_row < 3'd7) &&
            letter_pixels[34 - (dot_row * 5 + dot_col)]) begin
            if (pixel_row < PROMPT1_Y)
                title_on = 1'b1;
            else
                prompt_on = 1'b1;
        end
    end

    //------------------------------------------------------------------
    // Draw the message panel without replacing the game background.
    //------------------------------------------------------------------
    always_comb begin : colors
        overlay_on = ((pixel_col >= PANEL_LEFT) &&
                      (pixel_col < PANEL_RIGHT) &&
                      (pixel_row >= PANEL_TOP) &&
                      (pixel_row < PANEL_BOTTOM));

        border_on = overlay_on &&
                    ((pixel_col < PANEL_LEFT + 6) ||
                     (pixel_col >= PANEL_RIGHT - 6) ||
                     (pixel_row < PANEL_TOP + 6) ||
                     (pixel_row >= PANEL_BOTTOM - 6));

        red   = 4'h1;
        green = 4'h2;
        blue  = 4'h4;

        if (border_on) begin
            red   = 4'hF;
            green = 4'h4;
            blue  = 4'h4;
        end
        if (title_on) begin
            red   = 4'hF;
            green = 4'h6;
            blue  = 4'h6;
        end
        if (prompt_on) begin
            red   = 4'hF;
            green = 4'hF;
            blue  = 4'hF;
        end
    end

endmodule
