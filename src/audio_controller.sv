// Generates audio for the note selected by the tile controller.
// The 100 MHz board clock is divided to 50 MHz for the Lab 5 DAC timing.
module audio_controller (
    input  logic        clk_in,
    input  logic [13:0] note_pitch,
    input  logic        note_enable,

    output logic dac_MCLK,
    output logic dac_LRCK,
    output logic dac_SCLK,
    output logic dac_SDIN
);

    logic clk_50MHz = 1'b0;
    logic [19:0] tcount = '0;
    logic dac_load_L, dac_load_R;
    logic audio_CLK, sclk;
    logic [13:0] pitch_d1 = '0;
    logic [13:0] pitch_d2 = '0;
    logic enable_d1 = 1'b0;
    logic enable_d2 = 1'b0;
    logic signed [15:0] tone_data;
    logic signed [15:0] audio_data;

    //------------------------------------------------------------------
    // Divide the 100 MHz system clock by two.
    //------------------------------------------------------------------
    always_ff @(posedge clk_in) begin
        clk_50MHz <= ~clk_50MHz;
    end

    //------------------------------------------------------------------
    // Audio clock and DAC load timing from Lab 5.
    //------------------------------------------------------------------
    always_ff @(posedge clk_50MHz) begin
        tcount <= tcount + 20'd1;

        if ((tcount[9:0] >= 10'h00F) && (tcount[9:0] < 10'h02E))
            dac_load_L <= 1'b1;
        else
            dac_load_L <= 1'b0;

        if ((tcount[9:0] >= 10'h20F) && (tcount[9:0] < 10'h22E))
            dac_load_R <= 1'b1;
        else
            dac_load_R <= 1'b0;

        // Gameplay controls change at the VGA frame rate.
        pitch_d1 <= note_pitch;
        pitch_d2 <= pitch_d1;
        enable_d1 <= note_enable;
        enable_d2 <= enable_d1;
    end

    assign dac_MCLK = ~tcount[1];
    assign audio_CLK = tcount[9];
    assign dac_LRCK = audio_CLK;
    assign sclk = tcount[4];
    assign dac_SCLK = sclk;

    //------------------------------------------------------------------
    // Generate the current musical note or silence.
    //------------------------------------------------------------------
    tone note_generator (
        .clk  (audio_CLK),
        .pitch(pitch_d2),
        .data (tone_data)
    );

    assign audio_data = enable_d2 ? tone_data : 16'sd0;

    dac_if dac (
        .SCLK   (sclk),
        .L_start(dac_load_L),
        .R_start(dac_load_R),
        .L_data (audio_data),
        .R_data (audio_data),
        .SDATA  (dac_SDIN)
    );

endmodule
