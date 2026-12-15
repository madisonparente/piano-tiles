module piano_tiles (
    input  logic        clk_in,       // system clock

    output logic [3:0]  VGA_red,      // VGA outputs
    output logic [3:0]  VGA_green,
    output logic [3:0]  VGA_blue,
    output logic        VGA_hsync,
    output logic        VGA_vsync,

    input  logic        btnl,
    input  logic        btnr,
    input  logic        btn0,
    input  logic        btnu,
    input  logic        btnd,
    input  logic [15:13] SW,          // difficulty switches

    output logic [7:0]  SEG7_anode,   // anodes of four 7-seg displays
    output logic [6:0]  SEG7_seg,

    output logic        dac_MCLK,
    output logic        dac_LRCK,
    output logic        dac_SCLK,
    output logic        dac_SDIN
);

    logic pxl_clk;             // VGA pixel clock

    // internal signals to connect modules
    logic [3:0] S_red, S_green, S_blue;
    logic S_vsync;
    logic [10:0] S_tile_speed;      // pixels per frame
    logic [1:0] S_difficulty;

    logic [10:0] S_pixel_row;
    logic [10:0] S_pixel_col;
    logic [15:0] S_score;              // current game score
    logic [13:0] S_note_pitch;
    logic S_note_enable;

    logic [20:0] count = '0;

    logic [2:0] led_mpx;              // 7-seg multiplexing clock

    //------------------------------------------------------------------
    // Seven-segment display timing
    //------------------------------------------------------------------
    always_ff @(posedge clk_in) begin : pos

        count <= count + 21'd1;
    end

    assign led_mpx = count[19:17]; // 7-seg multiplexing clock

    //------------------------------------------------------------------
    // set the movement speed based on the selected difficulty
    //------------------------------------------------------------------
    always_comb begin : speedcontrol
        case (S_difficulty)
            2'd0: S_tile_speed = 11'd3; // easy
            2'd1: S_tile_speed = 11'd4; // medium
            2'd2: S_tile_speed = 11'd5; // hard
            default: S_tile_speed = 11'd3;
        endcase
    end

    //------------------------------------------------------------------
    // instantiate tile controller
    //------------------------------------------------------------------
    tile_controller tiles (
        .v_sync   (S_vsync),
        .tile_speed(S_tile_speed),
        .btnl     (btnl),
        .btnc     (btn0),
        .btnr     (btnr),
        .btnu     (btnu),
        .btnd     (btnd),
        .SW       (SW),
        .difficulty(S_difficulty),
        .pixel_row(S_pixel_row),
        .pixel_col(S_pixel_col),
        .red      (S_red),
        .green    (S_green),
        .blue     (S_blue),
        .score    (S_score),
        .note_pitch(S_note_pitch),
        .note_enable(S_note_enable)
    );

    //------------------------------------------------------------------
    // Generate audio for each correctly pressed tile.
    //------------------------------------------------------------------
    audio_controller audio (
        .clk_in     (clk_in),
        .note_pitch (S_note_pitch),
        .note_enable(S_note_enable),
        .dac_MCLK   (dac_MCLK),
        .dac_LRCK   (dac_LRCK),
        .dac_SCLK   (dac_SCLK),
        .dac_SDIN   (dac_SDIN)
    );

    //------------------------------------------------------------------
    // instantiate vga_sync component
    //------------------------------------------------------------------
    vga_sync vga_driver (
        .pixel_clk(pxl_clk),

        .red_in   (S_red),
        .green_in (S_green),
        .blue_in  (S_blue),

        .red_out  (VGA_red),
        .green_out(VGA_green),
        .blue_out (VGA_blue),

        .pixel_row(S_pixel_row),
        .pixel_col(S_pixel_col),

        .hsync    (VGA_hsync),
        .vsync    (S_vsync)
    );

    // connect output vsync
    assign VGA_vsync = S_vsync;

    //------------------------------------------------------------------
    // Clock wizard
    //------------------------------------------------------------------
    clk_wiz_0 clk_wiz_inst_0 (
        .clk_in1 (clk_in),
        .clk_out1(pxl_clk)
    );

    //------------------------------------------------------------------
    // 7-segment display driver
    //------------------------------------------------------------------
    leddec16 led1 (
        .dig   (led_mpx),
        .data  (S_score),
        .anode (SEG7_anode),
        .seg   (SEG7_seg)
    );

endmodule
