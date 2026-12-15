module start_screen (
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,
    input  logic [1:0] difficulty,

    output logic [3:0] red,
    output logic [3:0] green,
    output logic [3:0] blue
);

    localparam int TITLE_X = 136;
    localparam int TITLE_Y = 150;
    localparam int PROMPT_X = 196;
    localparam int PROMPT_Y = 472;
    localparam int DIFFICULTY_Y = 404;

    logic [10:0] text_x, text_y;
    logic [4:0] letter_position;
    logic [2:0] dot_col, dot_row;
    logic [7:0] letter;
    logic [34:0] letter_pixels;
    logic title_area, prompt_area, difficulty_area;
    logic title_on, prompt_on, difficulty_on;
    logic [10:0] difficulty_x;
    logic [10:0] difficulty_width;
    logic key_on, key_selected;

    //------------------------------------------------------------------
    // select characters for the title and start instruction
    //------------------------------------------------------------------
    always_comb begin : textdraw
        text_x = '0;
        text_y = '0;
        letter_position = '0;
        dot_col = '0;
        dot_row = '0;
        letter = " ";
        letter_pixels = '0;
        title_area = 1'b0;
        prompt_area = 1'b0;
        difficulty_area = 1'b0;
        title_on = 1'b0;
        prompt_on = 1'b0;
        difficulty_on = 1'b0;
        difficulty_x = 11'd352;
        difficulty_width = 11'd144;
        if (difficulty == 2'd1)
            difficulty_x = 11'd328;
        else if (difficulty == 2'd3) begin
            difficulty_x = 11'd196;
            difficulty_width = 11'd408;
        end

        if ((pixel_col >= TITLE_X) && (pixel_col < TITLE_X + 528) &&
            (pixel_row >= TITLE_Y) && (pixel_row < TITLE_Y + 56)) begin
            title_area = 1'b1;
            text_x = pixel_col - TITLE_X;
            text_y = pixel_row - TITLE_Y;
            letter_position = text_x / 48;
            dot_col = (text_x % 48) / 8;
            dot_row = text_y / 8;

            case (letter_position)
                5'd0: letter = "P";
                5'd1: letter = "I";
                5'd2: letter = "A";
                5'd3: letter = "N";
                5'd4: letter = "O";
                5'd6: letter = "T";
                5'd7: letter = "I";
                5'd8: letter = "L";
                5'd9: letter = "E";
                5'd10: letter = "S";
                default: letter = " ";
            endcase
        end
        else if ((pixel_col >= difficulty_x) &&
                 (pixel_col < difficulty_x + difficulty_width) &&
                 (pixel_row >= DIFFICULTY_Y) &&
                 (pixel_row < DIFFICULTY_Y + 28)) begin
            difficulty_area = 1'b1;
            text_x = pixel_col - difficulty_x;
            text_y = pixel_row - DIFFICULTY_Y;
            letter_position = text_x / 24;
            dot_col = (text_x % 24) / 4;
            dot_row = text_y / 4;

            case (difficulty)
                2'd0: begin
                    case (letter_position)
                        5'd0: letter = "E";
                        5'd1: letter = "A";
                        5'd2: letter = "S";
                        5'd3: letter = "Y";
                        default: letter = " ";
                    endcase
                end
                2'd1: begin
                    case (letter_position)
                        5'd0: letter = "M";
                        5'd1: letter = "E";
                        5'd2: letter = "D";
                        5'd3: letter = "I";
                        5'd4: letter = "U";
                        5'd5: letter = "M";
                        default: letter = " ";
                    endcase
                end
                2'd2: begin
                    case (letter_position)
                        5'd0: letter = "H";
                        5'd1: letter = "A";
                        5'd2: letter = "R";
                        5'd3: letter = "D";
                        default: letter = " ";
                    endcase
                end
                default: begin
                    case (letter_position)
                        5'd0: letter = "S";
                        5'd1: letter = "E";
                        5'd2: letter = "L";
                        5'd3: letter = "E";
                        5'd4: letter = "C";
                        5'd5: letter = "T";
                        5'd7: letter = "D";
                        5'd8: letter = "I";
                        5'd9: letter = "F";
                        5'd10: letter = "F";
                        5'd11: letter = "I";
                        5'd12: letter = "C";
                        5'd13: letter = "U";
                        5'd14: letter = "L";
                        5'd15: letter = "T";
                        5'd16: letter = "Y";
                        default: letter = " ";
                    endcase
                end
            endcase
        end
        else if ((difficulty != 2'd3) &&
                 (pixel_col >= PROMPT_X) && (pixel_col < PROMPT_X + 408) &&
                 (pixel_row >= PROMPT_Y) && (pixel_row < PROMPT_Y + 28)) begin
            prompt_area = 1'b1;
            text_x = pixel_col - PROMPT_X;
            text_y = pixel_row - PROMPT_Y;
            letter_position = text_x / 24;
            dot_col = (text_x % 24) / 4;
            dot_row = text_y / 4;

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
                5'd12: letter = "S";
                5'd13: letter = "T";
                5'd14: letter = "A";
                5'd15: letter = "R";
                5'd16: letter = "T";
                default: letter = " ";
            endcase
        end

        // five-by-seven pixel characters
        case (letter)
            "A": letter_pixels = 35'b01110_10001_10001_11111_10001_10001_10001;
            "C": letter_pixels = 35'b01111_10000_10000_10000_10000_10000_01111;
            "D": letter_pixels = 35'b11110_10001_10001_10001_10001_10001_11110;
            "E": letter_pixels = 35'b11111_10000_10000_11110_10000_10000_11111;
            "F": letter_pixels = 35'b11111_10000_10000_11110_10000_10000_10000;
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
            "Y": letter_pixels = 35'b10001_10001_01010_00100_00100_00100_00100;
            default: letter_pixels = '0;
        endcase

        if (dot_col < 3'd5) begin
            if (letter_pixels[34 - (dot_row * 5 + dot_col)]) begin
                title_on = title_area;
                prompt_on = prompt_area;
                difficulty_on = difficulty_area;
            end
        end
    end

    //------------------------------------------------------------------
    // draw decorative piano keys
    //------------------------------------------------------------------
    always_comb begin : keydraw
        key_on = (((pixel_col >= 190) && (pixel_col < 290)) ||
                  ((pixel_col >= 350) && (pixel_col < 450)) ||
                  ((pixel_col >= 510) && (pixel_col < 610))) &&
                 (pixel_row >= 275) && (pixel_row < 375);

        key_selected = key_on &&
                       (((difficulty == 2'd0) && (pixel_col >= 190) && (pixel_col < 290)) ||
                        ((difficulty == 2'd1) && (pixel_col >= 350) && (pixel_col < 450)) ||
                        ((difficulty == 2'd2) && (pixel_col >= 510) && (pixel_col < 610)));
    end

    //------------------------------------------------------------------
    // draw the home screen
    //------------------------------------------------------------------
    always_comb begin : colors
        // dark background
        red   = 4'h1;
        green = 4'h2;
        blue  = 4'h4;

        // highlight the key corresponding to the selected difficulty
        if (key_on) begin
            red   = 4'h3;
            green = 4'h5;
            blue  = 4'h7;

            if (key_selected) begin
                case (difficulty)
                    2'd0: begin        // easy: green
                        red   = 4'h4;
                        green = 4'hF;
                        blue  = 4'h6;
                    end
                    2'd1: begin        // medium: yellow
                        red   = 4'hF;
                        green = 4'hD;
                        blue  = 4'h2;
                    end
                    2'd2: begin        // hard: red
                        red   = 4'hF;
                        green = 4'h4;
                        blue  = 4'h4;
                    end
                    default: begin
                        red   = 4'h3;
                        green = 4'h5;
                        blue  = 4'h7;
                    end
                endcase
            end
        end

        // title text
        if (title_on) begin
            red   = 4'hF;
            green = 4'hF;
            blue  = 4'hF;
        end

        // difficulty selection text
        if (difficulty_on) begin
            case (difficulty)
                2'd0: begin             // easy: green
                    red   = 4'h4;
                    green = 4'hF;
                    blue  = 4'h6;
                end
                2'd1: begin             // medium: yellow
                    red   = 4'hF;
                    green = 4'hD;
                    blue  = 4'h2;
                end
                2'd2: begin             // hard: red
                    red   = 4'hF;
                    green = 4'h4;
                    blue  = 4'h4;
                end
                default: begin          // select difficulty
                    red   = 4'h8;
                    green = 4'hD;
                    blue  = 4'hF;
                end
            endcase
        end

        // start instruction
        if (prompt_on) begin
            red   = 4'hF;
            green = 4'hD;
            blue  = 4'h6;
        end
    end

endmodule
