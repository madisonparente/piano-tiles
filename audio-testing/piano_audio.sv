
`timescale 1ns / 1ps

module piano_audio (
    input  logic clk_100MHz,
    output logic dac_MCLK,
    output logic dac_LRCK,
    output logic dac_SCLK,
    output logic dac_SDIN
);

    // Nexys A7 clock = 100 MHz
    // A4 = 440 Hz
    localparam integer HALF_PERIOD = 113636;

    logic [31:0] note_count = 0;
    logic tone = 0;

    // Generate the piano note
    always_ff @(posedge clk_100MHz) begin
        if (note_count == HALF_PERIOD - 1) begin
            note_count <= 0;
            tone <= ~tone;
        end
        else begin
            note_count <= note_count + 1;
        end
    end

    // Generate I2S clocks
    logic [10:0] timing = 0;

    always_ff @(posedge clk_100MHz) begin
        timing <= timing + 1'b1;
    end

    assign dac_MCLK = timing[2];   // 12.5 MHz
    assign dac_SCLK = timing[4];   // 3.125 MHz
    assign dac_LRCK = timing[10];  // 48.8 kHz

    // Convert the note to signed audio samples
    logic signed [15:0] sample = 0;

    always_ff @(posedge clk_100MHz) begin
        if (timing == 11'd2047) begin
            if (tone)
                sample <= 16'sd10000;
            else
                sample <= -16'sd10000;
        end
    end

    // Send samples in I2S format
    // 16-bit audio in 32-bit channel slots
    logic [4:0] bit_position;

    assign bit_position = timing[9:5];

    assign dac_SDIN =
        (bit_position >= 5'd1 &&
         bit_position <= 5'd16)
        ? sample[16 - bit_position]
        : 1'b0;

endmodule
