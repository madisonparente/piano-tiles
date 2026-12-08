module tile_controller (
    input  logic        v_sync,
    input  logic [10:0] tile_speed,
    input  logic        btnl,
    input  logic        btnc,
    input  logic        btnr,
    input  logic        btnu,
    input  logic        btnd,
    input  logic [15:13] SW,          // difficulty switches
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,

    output logic [3:0] red,
    output logic [3:0] green,
    output logic [3:0] blue,
    output logic [15:0] score,
    output logic [1:0] difficulty
);

    localparam int SCREEN_W = 800;    // screen width
    localparam int SCREEN_H = 600;    // screen height

    localparam int COL1_END = 266;    // first column boundary
    localparam int COL2_END = 533;    // second column boundary

    localparam int TILE_H = 100;      // tile height
    localparam int TILE_MARGIN = 14;  // spacing from column edges

    localparam int HIT_ZONE_Y = 500;  // start of hit zone
    localparam int NUM_TILES = 4;     // number of moving tiles
    localparam int TILE_SPACING = 120; // distance between new tiles

    localparam logic [1:0] IDLE = 2'd0;
    localparam logic [1:0] PLAYING = 2'd1;
    localparam logic [1:0] GAME_OVER = 2'd2;

    logic [1:0] game_state = IDLE;

    logic [10:0] tile_y [0:NUM_TILES-1];       // tile positions
    logic [1:0] tile_column [0:NUM_TILES-1];  // tile columns
    logic tile_hit [0:NUM_TILES-1];           // completed tiles
    logic tile_active [0:NUM_TILES-1];        // tiles released onto the screen
    logic initialized = 1'b0;

    logic [10:0] tile_left, tile_right;
    logic tile_on;
    logic divider_on;
    logic [2:0] buttons_prev = 3'b000;
    logic [2:0] button_press;
    logic [2:0] next_button;
    logic [1:0] next_tile;
    logic [10:0] next_y;
    logic next_valid;
    logic start_prev = 1'b0;
    logic start_press;
    logic back_prev = 1'b0;
    logic back_press;
    logic correct_hit;
    logic [15:0] random_bits = 16'hACE1;
    logic [1:0] random_column;
    logic [1:0] difficulty_choice;
    logic [3:0] home_red, home_green, home_blue;

    //------------------------------------------------------------------
    // home screen graphics
    //------------------------------------------------------------------
    start_screen home (
        .pixel_row (pixel_row),
        .pixel_col (pixel_col),
        .difficulty(difficulty_choice),
        .red       (home_red),
        .green     (home_green),
        .blue      (home_blue)
    );

    assign button_press = {btnl, btnc, btnr} & ~buttons_prev;
    assign start_press = btnu & ~start_prev;
    assign back_press = btnd & ~back_prev;

    //------------------------------------------------------------------
    // select difficulty from slide switches
    //------------------------------------------------------------------
    always_comb begin : pickdifficulty
        if (SW[13])
            difficulty_choice = 2'd2; // hard
        else if (SW[14])
            difficulty_choice = 2'd1; // medium
        else if (SW[15])
            difficulty_choice = 2'd0; // easy
        else
            difficulty_choice = 2'd0; // default to easy
    end

    assign correct_hit = (button_press != 3'b000) &&
                         (button_press == next_button) &&
                         (next_button != 3'b000) &&
                         (tile_y[next_tile] + TILE_H > HIT_ZONE_Y) &&
                         (tile_y[next_tile] < HIT_ZONE_Y);

    //------------------------------------------------------------------
    // select a pseudorandom column
    //------------------------------------------------------------------
    always_comb begin : pickcolumn
        case (random_bits[2:0])
            3'd0, 3'd3, 3'd6: random_column = 2'd0;
            3'd1, 3'd4, 3'd7: random_column = 2'd1;
            default: random_column = 2'd2;
        endcase
    end

    //------------------------------------------------------------------
    // determine the next tile that needs to be pressed
    //------------------------------------------------------------------
    always_comb begin : nexttile
        next_tile = 2'd0;
        next_y = '0;
        next_valid = 1'b0;
        next_button = 3'b000;

        for (integer i = 0; i < NUM_TILES; i = i + 1) begin
            if (tile_active[i] && !tile_hit[i] &&
                (!next_valid || (tile_y[i] > next_y))) begin
                next_tile = i[1:0];
                next_y = tile_y[i];
                next_valid = 1'b1;
            end
        end

        if (next_valid) begin
            case (tile_column[next_tile])
                2'd0: next_button = 3'b100;
                2'd1: next_button = 3'b010;
                2'd2: next_button = 3'b001;
                default: next_button = 3'b000;
            endcase
        end
    end

    //------------------------------------------------------------------
    // process to move tiles once every frame
    // (i.e., once every vsync pulse)
    //------------------------------------------------------------------
    always_ff @(posedge v_sync) begin : mtile

        buttons_prev <= {btnl, btnc, btnr};
        start_prev <= btnu;
        back_prev <= btnd;
        random_bits <= {random_bits[14:0],
                        random_bits[15] ^ random_bits[13] ^
                        random_bits[12] ^ random_bits[10]};

        if (!initialized || ((game_state != PLAYING) && start_press) ||
            ((game_state != IDLE) && back_press)) begin
            initialized <= 1'b1;
            game_state <= (back_press) ? IDLE : (start_press ? PLAYING : IDLE);
            difficulty <= difficulty_choice;

            // begin with one tile at the top; release the others later
            for (integer i = 0; i < NUM_TILES; i = i + 1) begin
                tile_y[i] <= '0;
                tile_column[i] <= random_column;
                tile_hit[i] <= 1'b0;
                tile_active[i] <= (i == 0);
            end
            score <= '0;
        end
        else if (game_state == PLAYING) begin
            for (integer i = 0; i < NUM_TILES; i = i + 1) begin
                if (tile_active[i]) begin
                    if (tile_y[i] >= SCREEN_H) begin
                        tile_y[i] <= '0;
                        tile_hit[i] <= 1'b0;
                        tile_column[i] <= random_column;
                    end
                    else begin
                        tile_y[i] <= tile_y[i] + tile_speed;
                    end

                    // missed tile when its top reaches the hit zone
                    if (!tile_hit[i] && (tile_y[i] < HIT_ZONE_Y) &&
                        (tile_y[i] + tile_speed >= HIT_ZONE_Y) &&
                        !(correct_hit && (next_tile == i[1:0]))) begin
                        game_state <= GAME_OVER;
                    end
                end
            end

            // release each tile once the previous tile has moved away
            for (integer i = 1; i < NUM_TILES; i = i + 1) begin
                if (!tile_active[i] && tile_active[i-1] &&
                    (tile_y[i-1] >= TILE_SPACING)) begin
                    tile_active[i] <= 1'b1;
                    tile_column[i] <= random_column;
                end
            end

            // incorrect button ends the game
            if ((button_press != 3'b000) &&
                (next_button != 3'b000) &&
                (button_press != next_button)) begin
                game_state <= GAME_OVER;
            end

            if (correct_hit) begin
                tile_hit[next_tile] <= 1'b1;

                // increment the decimal score for a successful hit
                if (score[3:0] != 4'd9) begin
                    score[3:0] <= score[3:0] + 4'd1;
                end
                else begin
                    score[3:0] <= 4'd0;
                    if (score[7:4] != 4'd9) begin
                        score[7:4] <= score[7:4] + 4'd1;
                    end
                    else begin
                        score[7:4] <= 4'd0;
                        if (score[11:8] != 4'd9) begin
                            score[11:8] <= score[11:8] + 4'd1;
                        end
                        else begin
                            score[11:8] <= 4'd0;
                            if (score[15:12] != 4'd9) begin
                                score[15:12] <= score[15:12] + 4'd1;
                            end
                            else begin
                                score[15:12] <= 4'd0;
                            end
                        end
                    end
                end
            end
        end
    end

    //------------------------------------------------------------------
    // process to draw tiles
    // set tile_on if current pixel is within any active tile
    //------------------------------------------------------------------
    always_comb begin : tiledraw
        tile_on = 1'b0;
        tile_left = '0;
        tile_right = '0;

        for (integer i = 0; i < NUM_TILES; i = i + 1) begin
            case (tile_column[i])
                2'd0: begin
                    tile_left = TILE_MARGIN;
                    tile_right = COL1_END - TILE_MARGIN;
                end
                2'd1: begin
                    tile_left = COL1_END + TILE_MARGIN;
                    tile_right = COL2_END - TILE_MARGIN;
                end
                2'd2: begin
                    tile_left = COL2_END + TILE_MARGIN;
                    tile_right = SCREEN_W - TILE_MARGIN;
                end
                default: begin
                    tile_left = '0;
                    tile_right = '0;
                end
            endcase

            if (tile_active[i] && !tile_hit[i] &&
                (pixel_col >= tile_left) &&
                (pixel_col < tile_right) &&
                (pixel_row >= tile_y[i]) &&
                (pixel_row < tile_y[i] + TILE_H)) begin
                tile_on = 1'b1;
            end
        end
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
            if (game_state == GAME_OVER) begin
                red   = 4'hF;
                green = 4'h4;
                blue  = 4'h4;
            end
            else if (game_state == IDLE) begin
                red   = 4'h8;
                green = 4'hC;
                blue  = 4'hF;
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

        // show the home screen before gameplay begins
        if (game_state == IDLE) begin
            red   = home_red;
            green = home_green;
            blue  = home_blue;
        end

    end

endmodule