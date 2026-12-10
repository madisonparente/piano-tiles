// Stores the melody note for each completed tile.
// Pitch values are based on a 48.828 kHz audio sample clock.
module song_rom (
    input  logic [1:0] difficulty,
    input  logic [5:0] note_index,
    output logic [13:0] pitch,
    output logic [7:0] note_frames,
    output logic [5:0] song_length
);

    localparam logic [13:0] NOTE_C4 = 14'd351;
    localparam logic [13:0] NOTE_D4 = 14'd394;
    localparam logic [13:0] NOTE_EB4 = 14'd418;
    localparam logic [13:0] NOTE_E4 = 14'd442;
    localparam logic [13:0] NOTE_F4 = 14'd469;
    localparam logic [13:0] NOTE_FS4 = 14'd497;
    localparam logic [13:0] NOTE_G4 = 14'd526;
    localparam logic [13:0] NOTE_A4 = 14'd591;
    localparam logic [13:0] NOTE_BB4 = 14'd626;
    localparam logic [13:0] NOTE_B4 = 14'd663;
    localparam logic [13:0] NOTE_C5 = 14'd702;
    localparam logic [13:0] NOTE_D5 = 14'd788;

    //------------------------------------------------------------------
    // Read the melody for the selected difficulty.
    //------------------------------------------------------------------
    always_comb begin : melody
        pitch = NOTE_C4;
        song_length = 6'd42;
        note_frames = 8'd42;

        case (difficulty)
            2'd0: begin
                song_length = 6'd42;
                note_frames = 8'd42;
                case (note_index)
                    6'd0: pitch = NOTE_C4;
                    6'd1: pitch = NOTE_C4;
                    6'd2: pitch = NOTE_G4;
                    6'd3: pitch = NOTE_G4;
                    6'd4: pitch = NOTE_A4;
                    6'd5: pitch = NOTE_A4;
                    6'd6: pitch = NOTE_G4;
                    6'd7: pitch = NOTE_F4;
                    6'd8: pitch = NOTE_F4;
                    6'd9: pitch = NOTE_E4;
                    6'd10: pitch = NOTE_E4;
                    6'd11: pitch = NOTE_D4;
                    6'd12: pitch = NOTE_D4;
                    6'd13: pitch = NOTE_C4;
                    6'd14: pitch = NOTE_G4;
                    6'd15: pitch = NOTE_G4;
                    6'd16: pitch = NOTE_F4;
                    6'd17: pitch = NOTE_F4;
                    6'd18: pitch = NOTE_E4;
                    6'd19: pitch = NOTE_E4;
                    6'd20: pitch = NOTE_D4;
                    6'd21: pitch = NOTE_G4;
                    6'd22: pitch = NOTE_G4;
                    6'd23: pitch = NOTE_F4;
                    6'd24: pitch = NOTE_F4;
                    6'd25: pitch = NOTE_E4;
                    6'd26: pitch = NOTE_E4;
                    6'd27: pitch = NOTE_D4;
                    6'd28: pitch = NOTE_C4;
                    6'd29: pitch = NOTE_C4;
                    6'd30: pitch = NOTE_G4;
                    6'd31: pitch = NOTE_G4;
                    6'd32: pitch = NOTE_A4;
                    6'd33: pitch = NOTE_A4;
                    6'd34: pitch = NOTE_G4;
                    6'd35: pitch = NOTE_F4;
                    6'd36: pitch = NOTE_F4;
                    6'd37: pitch = NOTE_E4;
                    6'd38: pitch = NOTE_E4;
                    6'd39: pitch = NOTE_D4;
                    6'd40: pitch = NOTE_D4;
                    6'd41: pitch = NOTE_C4;
                    default: pitch = NOTE_C4;
                endcase
                case (note_index)
                    6'd6: note_frames = 8'd84;
                    6'd13: note_frames = 8'd84;
                    6'd20: note_frames = 8'd84;
                    6'd27: note_frames = 8'd84;
                    6'd34: note_frames = 8'd84;
                    6'd41: note_frames = 8'd84;
                    default: note_frames = 8'd42;
                endcase
            end
            2'd1: begin
                song_length = 6'd51;
                note_frames = 8'd23;
                case (note_index)
                    6'd0: pitch = NOTE_E4;
                    6'd1: pitch = NOTE_E4;
                    6'd2: pitch = NOTE_E4;
                    6'd3: pitch = NOTE_E4;
                    6'd4: pitch = NOTE_E4;
                    6'd5: pitch = NOTE_E4;
                    6'd6: pitch = NOTE_E4;
                    6'd7: pitch = NOTE_G4;
                    6'd8: pitch = NOTE_C4;
                    6'd9: pitch = NOTE_D4;
                    6'd10: pitch = NOTE_E4;
                    6'd11: pitch = NOTE_F4;
                    6'd12: pitch = NOTE_F4;
                    6'd13: pitch = NOTE_F4;
                    6'd14: pitch = NOTE_F4;
                    6'd15: pitch = NOTE_F4;
                    6'd16: pitch = NOTE_E4;
                    6'd17: pitch = NOTE_E4;
                    6'd18: pitch = NOTE_E4;
                    6'd19: pitch = NOTE_E4;
                    6'd20: pitch = NOTE_E4;
                    6'd21: pitch = NOTE_D4;
                    6'd22: pitch = NOTE_D4;
                    6'd23: pitch = NOTE_E4;
                    6'd24: pitch = NOTE_D4;
                    6'd25: pitch = NOTE_G4;
                    6'd26: pitch = NOTE_E4;
                    6'd27: pitch = NOTE_E4;
                    6'd28: pitch = NOTE_E4;
                    6'd29: pitch = NOTE_E4;
                    6'd30: pitch = NOTE_E4;
                    6'd31: pitch = NOTE_E4;
                    6'd32: pitch = NOTE_E4;
                    6'd33: pitch = NOTE_G4;
                    6'd34: pitch = NOTE_C4;
                    6'd35: pitch = NOTE_D4;
                    6'd36: pitch = NOTE_E4;
                    6'd37: pitch = NOTE_F4;
                    6'd38: pitch = NOTE_F4;
                    6'd39: pitch = NOTE_F4;
                    6'd40: pitch = NOTE_F4;
                    6'd41: pitch = NOTE_F4;
                    6'd42: pitch = NOTE_E4;
                    6'd43: pitch = NOTE_E4;
                    6'd44: pitch = NOTE_E4;
                    6'd45: pitch = NOTE_E4;
                    6'd46: pitch = NOTE_G4;
                    6'd47: pitch = NOTE_G4;
                    6'd48: pitch = NOTE_F4;
                    6'd49: pitch = NOTE_D4;
                    6'd50: pitch = NOTE_C4;
                    default: pitch = NOTE_C4;
                endcase
                case (note_index)
                    6'd2: note_frames = 8'd46;
                    6'd5: note_frames = 8'd46;
                    6'd10: note_frames = 8'd46;
                    6'd25: note_frames = 8'd46;
                    6'd36: note_frames = 8'd46;
                    6'd50: note_frames = 8'd46;
                    default: note_frames = 8'd23;
                endcase
            end
            2'd2: begin
                song_length = 6'd48;
                note_frames = 8'd15;
                case (note_index)
                    6'd0: pitch = NOTE_BB4;
                    6'd1: pitch = NOTE_A4;
                    6'd2: pitch = NOTE_BB4;
                    6'd3: pitch = NOTE_G4;
                    6'd4: pitch = NOTE_BB4;
                    6'd5: pitch = NOTE_A4;
                    6'd6: pitch = NOTE_BB4;
                    6'd7: pitch = NOTE_G4;
                    6'd8: pitch = NOTE_BB4;
                    6'd9: pitch = NOTE_A4;
                    6'd10: pitch = NOTE_BB4;
                    6'd11: pitch = NOTE_G4;
                    6'd12: pitch = NOTE_BB4;
                    6'd13: pitch = NOTE_A4;
                    6'd14: pitch = NOTE_BB4;
                    6'd15: pitch = NOTE_G4;
                    6'd16: pitch = NOTE_BB4;
                    6'd17: pitch = NOTE_A4;
                    6'd18: pitch = NOTE_BB4;
                    6'd19: pitch = NOTE_G4;
                    6'd20: pitch = NOTE_BB4;
                    6'd21: pitch = NOTE_A4;
                    6'd22: pitch = NOTE_BB4;
                    6'd23: pitch = NOTE_G4;
                    6'd24: pitch = NOTE_BB4;
                    6'd25: pitch = NOTE_A4;
                    6'd26: pitch = NOTE_BB4;
                    6'd27: pitch = NOTE_G4;
                    6'd28: pitch = NOTE_BB4;
                    6'd29: pitch = NOTE_A4;
                    6'd30: pitch = NOTE_BB4;
                    6'd31: pitch = NOTE_G4;
                    6'd32: pitch = NOTE_D5;
                    6'd33: pitch = NOTE_C5;
                    6'd34: pitch = NOTE_D5;
                    6'd35: pitch = NOTE_BB4;
                    6'd36: pitch = NOTE_D5;
                    6'd37: pitch = NOTE_C5;
                    6'd38: pitch = NOTE_D5;
                    6'd39: pitch = NOTE_BB4;
                    6'd40: pitch = NOTE_D5;
                    6'd41: pitch = NOTE_C5;
                    6'd42: pitch = NOTE_D5;
                    6'd43: pitch = NOTE_BB4;
                    6'd44: pitch = NOTE_D5;
                    6'd45: pitch = NOTE_C5;
                    6'd46: pitch = NOTE_D5;
                    6'd47: pitch = NOTE_BB4;
                    default: pitch = NOTE_C4;
                endcase
                // Carol of the Bells: quarter, eighth, eighth, quarter.
                if (note_index[1:0] == 2'd1 || note_index[1:0] == 2'd2)
                    note_frames = 8'd8;
                else
                    note_frames = 8'd18;
            end
            default: begin
                song_length = 6'd42;
                pitch = NOTE_C4;
                note_frames = 8'd42;
            end
        endcase
    end
endmodule
