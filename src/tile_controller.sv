module tile_controller (
    input  logic        v_sync,
    input  logic [10:0] tile_speed,
    input  logic        btnl,
    input  logic        btnc,
    input  logic        btnr,
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,

    output logic [3:0] red,
    output logic [3:0] green,
    output logic [3:0] blue
);

    localparam int SCREEN_W = 800;    // screen width
    localparam int SCREEN_H = 600;    // screen height

    localparam int COL1_END = 266;    // first column boundary
    localparam int COL2_END = 533;    // second column boundary

    localparam int TILE_H = 100;      // tile height
    localparam int TILE_MARGIN = 14;  // spacing from column edges

    localparam int HIT_ZONE_Y = 500;  // start of hit zone

    logic [10:0] tile_y = 11'd120;   // current tile position

    logic [1:0] tile_column = 2'd1;  // 0 = left, 1 = center, 2 = right
    logic [10:0] tile_left, tile_right; // horizontal tile boundaries

    logic tile_on;
    logic divider_on;
    logic tile_hit = 1'b0;
    logic [2:0] buttons_prev = 3'b000;
    logic [2:0] button_press;
    logic [2:0] expected_button;
    logic wrong_press = 1'b0;

    assign button_press = {btnl, btnc, btnr} & ~buttons_prev;

    //------------------------------------------------------------------
    // process to move tile once every frame
    // (i.e., once every vsync pulse)
    //------------------------------------------------------------------
    always_ff @(posedge v_sync) begin : mtile

        buttons_prev <= {btnl, btnc, btnr};

        if (tile_y >= SCREEN_H) begin
            tile_y <= '0; // return tile to top of screen
            tile_hit <= 1'b0;
            wrong_press <= 1'b0;
        end
        else begin
            tile_y <= tile_y + tile_speed;

            if (!tile_hit && !wrong_press && (button_press != 3'b000)) begin
                if (button_press != expected_button) begin
                    wrong_press <= 1'b1;
                end
                else if ((tile_y + TILE_H > HIT_ZONE_Y) &&
                         (tile_y < HIT_ZONE_Y)) begin
                    tile_hit <= 1'b1;
                end
            end
        end

    end

    //------------------------------------------------------------------
    // process to draw tile
    // set tile_on if current pixel is within the tile boundaries
    //------------------------------------------------------------------
    always_comb begin : tiledraw

        case (tile_column)
            2'd0: begin
                tile_left  = TILE_MARGIN;
                tile_right = COL1_END - TILE_MARGIN;
                expected_button = 3'b100;
            end
            2'd1: begin
                tile_left  = COL1_END + TILE_MARGIN;
                tile_right = COL2_END - TILE_MARGIN;
                expected_button = 3'b010;
            end
            2'd2: begin
                tile_left  = COL2_END + TILE_MARGIN;
                tile_right = SCREEN_W - TILE_MARGIN;
                expected_button = 3'b001;
            end
            default: begin
                tile_left  = '0;
                tile_right = '0;
                expected_button = 3'b000;
            end
        endcase

        tile_on = (!tile_hit &&
                   (pixel_col >= tile_left) &&
                   (pixel_col < tile_right) &&
                   (pixel_row >= tile_y) &&
                   (pixel_row < tile_y + TILE_H));

    end

    //------------------------------------------------------------------
    // process to draw column dividers
    //------------------------------------------------------------------
    always_comb begin : dividerdraw

        divider_on = (((pixel_col >= COL1_END - 2) &&
                       (pixel_col < COL1_END + 2)) ||
                      ((pixel_col >= COL2_END - 2) &&
                       (pixel_col < COL2_END + 2)));

    end

    //------------------------------------------------------------------
    // color setup for tiles, dividers and background
    //------------------------------------------------------------------
    always_comb begin : colors

        // white background
        red   = 4'hF;
        green = 4'hF;
        blue  = 4'hF;

        // hit zone color
        if ((pixel_row >= HIT_ZONE_Y) && (pixel_row < SCREEN_H)) begin
            if (wrong_press) begin
                red   = 4'hF;
                green = 4'h4;
                blue  = 4'h4;
            end
            else begin
                red   = 4'hC;
                green = 4'hF;
                blue  = 4'hC;
            end
        end

        // gray column dividers
        if (divider_on) begin
            red   = 4'h8;
            green = 4'h8;
            blue  = 4'h8;
        end

        // black tile
        if (tile_on) begin
            red   = 4'h0;
            green = 4'h0;
            blue  = 4'h0;
        end

    end

endmodule