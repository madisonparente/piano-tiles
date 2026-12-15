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
    output logic [1:0] difficulty,
    output logic [13:0] note_pitch,
    output logic        note_enable
);

    localparam int SCREEN_W = 800;    // screen width
    localparam int SCREEN_H = 600;    // screen height

    localparam int COL1_END = 266;    // first column boundary
    localparam int COL2_END = 533;    // second column boundary

    localparam int TILE_H = 100;      // normal tile height
    localparam int HOLD_H = 200;      // hold tile height
    localparam int TILE_MARGIN = 14;  // spacing from column edges

    localparam int HIT_ZONE_Y = 500;  // start of hit zone
    localparam int NUM_TILES = 4;     // number of moving tiles
    localparam int TILE_SPACING = 120; // distance between new tiles
    localparam int HOLD_SPACING = 220; // spacing after a hold tile
    localparam logic [3:0] DOUBLE_WINDOW = 4'd6; // frames allowed for second button

    localparam logic [1:0] NORMAL = 2'd0;
    localparam logic [1:0] HOLD = 2'd1;
    localparam logic [1:0] DOUBLE = 2'd2;

    localparam logic [1:0] IDLE = 2'd0;
    localparam logic [1:0] PLAYING = 2'd1;
    localparam logic [1:0] GAME_OVER = 2'd2;
    localparam logic [1:0] COMPLETE = 2'd3;

    localparam logic [13:0] WRONG_NOTE_1 = 14'd744; // C#5
    localparam logic [13:0] WRONG_NOTE_2 = 14'd788; // D5

    logic [1:0] game_state = IDLE;

    logic [10:0] tile_y [0:NUM_TILES-1];       // tile positions
    logic [1:0] tile_column [0:NUM_TILES-1];  // tile columns
    logic tile_hit [0:NUM_TILES-1];           // completed tiles
    logic tile_active [0:NUM_TILES-1];        // tiles released onto the screen
    logic [1:0] tile_type [0:NUM_TILES-1];   // normal, hold or double
    logic [1:0] tile_column2 [0:NUM_TILES-1]; // second column for a double tile
    logic [5:0] tile_note [0:NUM_TILES-1];  // song note assigned to each tile
    logic [5:0] song_next_index = 6'd1;     // next note to assign
    logic [1:0] song_round = 2'd0;          // number of completed playthroughs
    logic [1:0] assigned_round = 2'd0;      // playthrough being assigned
    logic song_generation_done = 1'b0;     // all three songs assigned
    logic [4:0] speed_fraction = '0;       // remaining fractional movement
    logic [4:0] fraction_step;
    logic [5:0] fraction_total;
    logic [1:0] whole_extra;
    logic initialized = 1'b0;

    logic [10:0] tile_left, tile_right;
    logic tile_on;
    logic hold_line_on;
    logic hold_line_active;
    logic divider_on;
    logic [2:0] buttons_prev = 3'b000;
    logic [2:0] button_press;
    logic [2:0] buttons_now;
    logic [2:0] next_button;
    logic [1:0] next_tile;
    logic [10:0] next_y;
    logic next_valid;
    logic start_prev = 1'b0;
    logic start_press;
    logic back_prev = 1'b0;
    logic back_press;
    logic correct_hit;
    logic single_hit;
    logic hold_begin;
    logic hold_complete;
    logic double_complete;
    logic hit_window;
    logic hold_active = 1'b0;
    logic [2:0] double_pressed = 3'b000;
    logic [3:0] double_timer = '0;
    logic [15:0] random_bits = 16'hACE1;
    logic [1:0] random_column;
    logic [1:0] random_column2;
    logic [1:0] random_type;
    logic [1:0] difficulty_choice;
    logic [3:0] home_red, home_green, home_blue;
    logic [3:0] complete_red, complete_green, complete_blue;
    logic [3:0] failure_red, failure_green, failure_blue;
    logic failure_overlay_on;
    logic [10:0] move_speed;
    logic wrong_note_started = 1'b0;
    logic [15:0] score_next;
    logic [4:0] ones_total;
    logic [13:0] song_pitch;
    logic [7:0] song_frames;
    logic [5:0] song_length;
    logic [7:0] audio_frames = '0;
    logic audio_on = 1'b0;
    logic audio_hold = 1'b0;

    assign note_enable = audio_on;

    //------------------------------------------------------------------
    // Spread fractional movement evenly across video frames.
    // Each 20 fractional units corresponds to one additional pixel.
    //------------------------------------------------------------------
    always_comb begin : roundspeed
        fraction_step = 5'd0;
        whole_extra = 2'd0;

        case (difficulty)
            2'd0: begin
                if (song_round == 2'd1)
                    fraction_step = 5'd9;
                else if (song_round == 2'd2)
                    fraction_step = 5'd18;
            end
            2'd1: begin
                if (song_round == 2'd1)
                    fraction_step = 5'd12;
                else if (song_round == 2'd2) begin
                    whole_extra = 2'd1;
                    fraction_step = 5'd4;
                end
            end
            2'd2: begin
                if (song_round == 2'd1)
                    fraction_step = 5'd15;
                else if (song_round == 2'd2) begin
                    whole_extra = 2'd1;
                    fraction_step = 5'd10;
                end
            end
            default: fraction_step = 5'd0;
        endcase

        fraction_total = {1'b0, speed_fraction} + {1'b0, fraction_step};
        move_speed = tile_speed + {9'd0, whole_extra};
        if (fraction_total >= 6'd20)
            move_speed = move_speed + 11'd1;
    end

    //------------------------------------------------------------------
    // Look up the note assigned to the next tile.
    //------------------------------------------------------------------
    song_rom song (
        .difficulty (difficulty),
        .note_index (tile_note[next_tile]),
        .pitch      (song_pitch),
        .note_frames(song_frames),
        .song_length(song_length)
    );

    //------------------------------------------------------------------
    // completion screen graphics
    //------------------------------------------------------------------
    complete_screen finished (
        .pixel_row(pixel_row),
        .pixel_col(pixel_col),
        .red(complete_red),
        .green(complete_green),
        .blue(complete_blue)
    );

    //------------------------------------------------------------------
    // failure message displayed over the stopped game
    //------------------------------------------------------------------
    failure_overlay failed (
        .pixel_row (pixel_row),
        .pixel_col (pixel_col),
        .overlay_on(failure_overlay_on),
        .red       (failure_red),
        .green     (failure_green),
        .blue      (failure_blue)
    );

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

    assign buttons_now = {btnl, btnc, btnr};
    assign button_press = buttons_now & ~buttons_prev;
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
            difficulty_choice = 2'd3; // no difficulty selected
    end

    //------------------------------------------------------------------
    // check whether the next tile is inside the hit window
    //------------------------------------------------------------------
    assign hit_window = next_valid &&
                        (tile_y[next_tile] < HIT_ZONE_Y) &&
                        (tile_y[next_tile] +
                        ((tile_type[next_tile] == HOLD) ? HOLD_H : TILE_H)
                        > HIT_ZONE_Y);

    assign single_hit = hit_window && (tile_type[next_tile] == NORMAL) &&
                        (button_press == next_button);

    // start holding during the first half of the long tile's hit window
    assign hold_begin = hit_window && (tile_type[next_tile] == HOLD) &&
                        (tile_y[next_tile] < HIT_ZONE_Y - TILE_H) &&
                        !hold_active && (button_press == next_button);

    assign hold_complete = next_valid && (tile_type[next_tile] == HOLD) &&
                           (hold_active || hold_begin) &&
                           (buttons_now == next_button) &&
                           (tile_y[next_tile] + move_speed >= HIT_ZONE_Y);

    assign double_complete = hit_window && (tile_type[next_tile] == DOUBLE) &&
                             (button_press != 3'b000) &&
                             ((double_pressed | button_press) == next_button);

    assign correct_hit = single_hit || hold_complete || double_complete;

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
    // select tile types for the selected difficulty
    //------------------------------------------------------------------
    always_comb begin : picktype
        random_type = NORMAL;
        if (difficulty == 2'd1) begin
            if (random_bits[4:3] == 2'b11)
                random_type = HOLD;
        end
        else if (difficulty == 2'd2) begin
            case (random_bits[4:3])
                2'b00: random_type = HOLD;
                2'b01: random_type = DOUBLE;
                default: random_type = NORMAL;
            endcase
        end
    end

    //------------------------------------------------------------------
    // choose a different second column for double tiles
    //------------------------------------------------------------------
    always_comb begin : picksecond
        random_column2 = 2'd0;
        case (random_column)
            2'd0: random_column2 = random_bits[5] ? 2'd1 : 2'd2;
            2'd1: random_column2 = random_bits[5] ? 2'd0 : 2'd2;
            2'd2: random_column2 = random_bits[5] ? 2'd0 : 2'd1;
            default: random_column2 = 2'd0;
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

            if (tile_type[next_tile] == DOUBLE) begin
                case (tile_column2[next_tile])
                    2'd0: next_button = next_button | 3'b100;
                    2'd1: next_button = next_button | 3'b010;
                    2'd2: next_button = next_button | 3'b001;
                    default: next_button = next_button;
                endcase
            end
        end
    end

    //------------------------------------------------------------------
    // increment decimal score by one, or two for a double tile
    //------------------------------------------------------------------
    always_comb begin : calcscore
        score_next = score;
        ones_total = {1'b0, score[3:0]} +
                     ((tile_type[next_tile] == DOUBLE) ? 5'd2 : 5'd1);

        if (ones_total < 5'd10)
            score_next[3:0] = ones_total[3:0];
        else begin
            score_next[3:0] = ones_total - 5'd10;
            if (score[7:4] != 4'd9)
                score_next[7:4] = score[7:4] + 4'd1;
            else begin
                score_next[7:4] = 4'd0;
                if (score[11:8] != 4'd9)
                    score_next[11:8] = score[11:8] + 4'd1;
                else begin
                    score_next[11:8] = 4'd0;
                    if (score[15:12] != 4'd9)
                        score_next[15:12] = score[15:12] + 4'd1;
                    else
                        score_next[15:12] = 4'd0;
                end
            end
        end
    end

    //------------------------------------------------------------------
    // process to move tiles once every frame
    // (i.e., once every vsync pulse)
    //------------------------------------------------------------------
    always_ff @(posedge v_sync) begin : mtile

        buttons_prev <= buttons_now;
        start_prev <= btnu;
        back_prev <= btnd;
        random_bits <= {random_bits[14:0],
                        random_bits[15] ^ random_bits[13] ^
                        random_bits[12] ^ random_bits[10]};

        if (!initialized || ((game_state != PLAYING) && start_press &&
            (difficulty_choice != 2'd3)) ||
            ((game_state != IDLE) && back_press)) begin
            initialized <= 1'b1;
            game_state <= (back_press) ? IDLE : (start_press ? PLAYING : IDLE);
            difficulty <= difficulty_choice;

            // begin with one normal tile at the top; release the others later
            for (integer i = 0; i < NUM_TILES; i = i + 1) begin
                tile_y[i] <= '0;
                tile_column[i] <= random_column;
                tile_column2[i] <= random_column2;
                tile_note[i] <= 6'd0;
                // first tile is normal; later tiles introduce difficulty types
                tile_type[i] <= NORMAL;
                if (difficulty_choice == 2'd1 && i == 1)
                    tile_type[i] <= HOLD;
                else if (difficulty_choice == 2'd2) begin
                    if (i == 1)
                        tile_type[i] <= HOLD;
                    else if (i == 2)
                        tile_type[i] <= DOUBLE;
                end
                tile_hit[i] <= 1'b0;
                tile_active[i] <= (i == 0);
            end
            hold_active <= 1'b0;
            double_pressed <= 3'b000;
            double_timer <= '0;
            score <= '0;
            song_next_index <= 6'd1;
            song_round <= 2'd0;
            assigned_round <= 2'd0;
            song_generation_done <= 1'b0;
            speed_fraction <= '0;
            wrong_note_started <= 1'b0;
            note_pitch <= '0;
            audio_frames <= '0;
            audio_on <= 1'b0;
            audio_hold <= 1'b0;
        end
        else if (game_state == PLAYING) begin
            if (fraction_total >= 6'd20)
                speed_fraction <= fraction_total - 6'd20;
            else
                speed_fraction <= fraction_total[4:0];

            // Time ordinary notes in VGA frames. Hold notes play until released.
            if (!audio_hold && (audio_frames != 8'd0)) begin
                audio_frames <= audio_frames - 8'd1;
                if (audio_frames == 8'd1)
                    audio_on <= 1'b0;
            end

            if (hold_begin) begin
                note_pitch <= song_pitch;
                audio_on <= 1'b1;
                audio_hold <= 1'b1;
            end

            for (integer i = 0; i < NUM_TILES; i = i + 1) begin
                if (tile_active[i]) begin
                    if (tile_y[i] >= SCREEN_H) begin
                        tile_y[i] <= '0;
                        tile_hit[i] <= 1'b0;
                        tile_active[i] <= 1'b0;
                        tile_type[i] <= random_type;
                    end
                    else begin
                        tile_y[i] <= tile_y[i] + move_speed;
                    end

                    // missed tile when its top reaches the hit zone
                    if (!tile_hit[i] && (tile_y[i] < HIT_ZONE_Y) &&
                        (tile_y[i] + move_speed >= HIT_ZONE_Y) &&
                        !(correct_hit && (next_tile == i[1:0]))) begin
                        game_state <= GAME_OVER;
                    end
                end
            end

            // release tiles in sequence and keep longer tiles separated
            for (integer i = 0; i < NUM_TILES; i = i + 1) begin
                if (i == 0) begin
                    if (!song_generation_done && !tile_active[i] && tile_active[NUM_TILES-1] &&
                        (tile_y[NUM_TILES-1] >=
                        ((tile_type[NUM_TILES-1] == HOLD || tile_type[i] == HOLD)
                         ? HOLD_SPACING : TILE_SPACING))) begin
                        tile_active[i] <= 1'b1;
                        tile_column[i] <= random_column;
                        tile_column2[i] <= random_column2;
                        tile_note[i] <= song_next_index;
                        if (song_next_index == song_length - 6'd1) begin
                            song_next_index <= 6'd0;
                            if (assigned_round == 2'd2)
                                song_generation_done <= 1'b1;
                            else
                                assigned_round <= assigned_round + 2'd1;
                        end
                        else
                            song_next_index <= song_next_index + 6'd1;
                    end
                end
                else if (!song_generation_done && !tile_active[i] && tile_active[i-1] &&
                         (tile_y[i-1] >=
                         ((tile_type[i-1] == HOLD || tile_type[i] == HOLD)
                          ? HOLD_SPACING : TILE_SPACING))) begin
                    tile_active[i] <= 1'b1;
                    tile_column[i] <= random_column;
                    tile_column2[i] <= random_column2;
                    tile_note[i] <= song_next_index;
                    if (song_next_index == song_length - 6'd1) begin
                        song_next_index <= 6'd0;
                        if (assigned_round == 2'd2)
                            song_generation_done <= 1'b1;
                        else
                            assigned_round <= assigned_round + 2'd1;
                    end
                    else
                        song_next_index <= song_next_index + 6'd1;
                end
            end

            //------------------------------------------------------------------
            // check single, hold and double button presses
            //------------------------------------------------------------------
            if (next_valid && (next_button != 3'b000)) begin
                if (tile_type[next_tile] == HOLD) begin
                    if (hold_active && (buttons_now != next_button))
                        game_state <= GAME_OVER;
                    else if ((button_press != 3'b000) &&
                             (button_press != next_button))
                        game_state <= GAME_OVER;
                    else if (hold_begin)
                        hold_active <= 1'b1;
                end
                else if (tile_type[next_tile] == DOUBLE) begin
                    if ((button_press & ~next_button) != 3'b000)
                        game_state <= GAME_OVER;
                    else if (hit_window && (button_press != 3'b000) &&
                             !double_complete && (double_pressed == 3'b000)) begin
                        double_pressed <= button_press;
                        double_timer <= DOUBLE_WINDOW;
                    end

                    // both buttons must be pressed within six video frames
                    if ((double_timer != 4'd0) && !double_complete) begin
                        if (double_timer == 4'd1)
                            game_state <= GAME_OVER;
                        else
                            double_timer <= double_timer - 4'd1;
                    end
                end
                else if ((button_press != 3'b000) &&
                         (button_press != next_button)) begin
                    game_state <= GAME_OVER;
                end
            end

            if (correct_hit) begin
                tile_hit[next_tile] <= 1'b1;
                hold_active <= 1'b0;
                double_pressed <= 3'b000;
                double_timer <= '0;

                // Start a short note, or end the held note on completion.
                if (tile_type[next_tile] == HOLD) begin
                    audio_on <= 1'b0;
                    audio_hold <= 1'b0;
                    audio_frames <= '0;
                end
                else begin
                    note_pitch <= song_pitch;
                    audio_frames <= song_frames;
                    audio_on <= 1'b1;
                    audio_hold <= 1'b0;
                end

                // count both tiles in a completed double tile
                score <= score_next;

                // Finish after the third complete pass through the melody.
                if (tile_note[next_tile] == song_length - 6'd1) begin
                    if (song_round == 2'd2)
                        game_state <= COMPLETE;
                    else begin
                        song_round <= song_round + 2'd1;
                        speed_fraction <= '0;
                    end
                end
            end
        end
        else if (game_state == GAME_OVER) begin
            // Alternate two neighboring notes for an out-of-tune failure sound.
            if (!wrong_note_started) begin
                wrong_note_started <= 1'b1;
                note_pitch <= WRONG_NOTE_1;
                audio_on <= 1'b1;
                audio_hold <= 1'b0;
                audio_frames <= 8'd36;
            end
            else if (audio_frames != 8'd0) begin
                audio_frames <= audio_frames - 8'd1;
                if (audio_frames[2:0] == 3'd0) begin
                    if (note_pitch == WRONG_NOTE_1)
                        note_pitch <= WRONG_NOTE_2;
                    else
                        note_pitch <= WRONG_NOTE_1;
                end
                if (audio_frames == 8'd1)
                    audio_on <= 1'b0;
            end
        end
        else if (game_state == COMPLETE) begin
            // Let the last musical note finish before silencing the speaker.
            if (audio_frames != 8'd0) begin
                audio_frames <= audio_frames - 8'd1;
                if (audio_frames == 8'd1)
                    audio_on <= 1'b0;
            end
        end
    end

    //------------------------------------------------------------------
    // process to draw tiles
    // set tile_on if current pixel is within any active tile
    //------------------------------------------------------------------
    always_comb begin : tiledraw
        tile_on = 1'b0;
        hold_line_on = 1'b0;
        hold_line_active = 1'b0;
        tile_left = '0;
        tile_right = '0;

        for (integer i = 0; i < NUM_TILES; i = i + 1) begin
            for (integer j = 0; j < 2; j = j + 1) begin
                if (j == 0 || tile_type[i] == DOUBLE) begin
                    case ((j == 0) ? tile_column[i] : tile_column2[i])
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
                        (pixel_row < tile_y[i] +
                        ((tile_type[i] == HOLD) ? HOLD_H : TILE_H))) begin
                        tile_on = 1'b1;

                        // vertical line indicates that the button must be held
                        if ((tile_type[i] == HOLD) &&
                            (pixel_col >= tile_left + 11'd116) &&
                            (pixel_col < tile_left + 11'd122) &&
                            (pixel_row >= tile_y[i] + 11'd10) &&
                            (pixel_row < tile_y[i] + HOLD_H - 11'd10)) begin
                            hold_line_on = 1'b1;
                            if (hold_active && next_valid &&
                                (next_tile == i[1:0]))
                                hold_line_active = 1'b1;
                        end
                    end
                end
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

        // yellow line identifies a hold tile; green means it is held
        if (hold_line_on) begin
            if (hold_line_active) begin
                red   = 4'h4;
                green = 4'hF;
                blue  = 4'h6;
            end
            else begin
                red   = 4'hF;
                green = 4'hD;
                blue  = 4'h2;
            end
        end

        // show the home screen or the completed-level screen
        if (game_state == IDLE) begin
            red   = home_red;
            green = home_green;
            blue  = home_blue;
        end
        else if (game_state == COMPLETE) begin
            red   = complete_red;
            green = complete_green;
            blue  = complete_blue;
        end
        else if ((game_state == GAME_OVER) && failure_overlay_on) begin
            red   = failure_red;
            green = failure_green;
            blue  = failure_blue;
        end

    end

endmodule