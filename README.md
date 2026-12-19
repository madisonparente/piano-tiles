
# Digital System Design Final Project: "Piano Tiles"

By Julianne Cifrodella, Mikayla Minton, and Madison Parente

# Expected Behavior

This project is a recreation of the app "Piano Tiles 2" using the Nexys A7-100T FPGA board and SystemVerilog through Vivado. The game consists of black tiles moving down the screen across three columns. The player must press the corresponding button when a tile reaches the green hit zone to successfully play the notes of a song. If the player presses an incorrect button or misses a tile, the hit zone turns red, an out-of-tune note is played, and the game ends. The player's score is displayed on the board's four-digit seven-segment display.

Our game has three difficulty levels: Easy featuring "Twinkle Twinkle Little Star," Medium featuring "Jingle Bells," and Hard featuring "Carol of the Bells." Each song is played three times, with the tile movement speed increasing by approximately 15% after each completed round. Easy mode consists of regular one-touch tiles, while Medium mode introduces long tiles that require the player to hold down the corresponding button until the tile is completed. Hard mode includes regular tiles, long tiles, and double tiles, which require the player to press two buttons. The game also generates musical notes corresponding to each song using an external audio DAC and speaker.

When starting the game, players are brought to a home screen where they can select their desired difficulty using the Nexys A7 switches: SW15 for Easy, SW14 for Medium, and SW13 for Hard.

# How to Play

1. Use SW15 (Easy), SW14 (Medium), or SW13 (Hard) to select a difficulty.
2. Press BTNU to start the selected level.
3. Use BTNL, BTNC, and BTNR to hit the falling tiles in the left, middle, and right columns.
4. Press the correct button when a tile reaches the green hit zone.
5. For hold tiles, keep the corresponding button pressed until the tile is completed. For double tiles, press both required buttons.
6. Complete three rounds of the selected song to finish the level. The falling speed increases after each round.
7. If you miss a tile or press an incorrect button, the game ends. Press BTNU to restart or BTND to return to the home screen.

# System Architecture

The game is organized into separate SystemVerilog modules responsible for gameplay, VGA graphics, audio generation, and hardware outputs. These components operate together on the FPGA to control the falling tiles, detect user input, display the game, and generate the appropriate musical notes.

| Module | Purpose |
|---|---|
| `piano_tiles.sv` | Top-level module that connects the game's inputs, outputs, and components. |
| `tile_controller.sv` | Controls tile movement, pseudorandom tile generation, hit detection, scoring, and gameplay states. |
| `song_rom.sv` | Stores the musical note pitches and durations for each difficulty's song. |
| `audio_controller.sv` | Controls audio playback and generates the timing signals required by the DAC. |
| `tone.sv` | Generates digital triangle-wave audio samples based on the selected note's pitch. |
| `dac_if.sv` | Transmits the digital audio samples to the external DAC. |
| `vga_sync.sv` | Generates the timing signals and pixel coordinates required for the VGA display. |
| `start_screen.sv` | Generates the home screen and difficulty selection graphics. |
| `failure_overlay.sv` | Displays the game-over message when the player fails. |
| `complete_screen.sv` | Displays the level completion screen. |
| `leddec16.sv` | Controls the four-digit seven-segment score display. |

**Block Diagram:**

<img width="600" alt="Piano Tiles System Block Diagram" src="https://github.com/user-attachments/assets/e82d5017-33d4-4788-850c-bc2049e30900" />

# Images & Videos of Behavior

## Gameplay Video with Audio

https://github.com/user-attachments/assets/d4a448f4-8dca-469c-b7b7-8d624aad4289

## Game Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <b>Home Screen</b><br>
      <img src="https://github.com/user-attachments/assets/b9068eba-c7b9-49ea-9370-65aace5f0820" width="100%">
    </td>
    <td align="center" width="50%">
      <b>Easy Difficulty Selected</b><br>
      <img src="https://github.com/user-attachments/assets/72f615fe-b3bc-440b-99ee-46d92a012129" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center">
      <b>Medium Difficulty Selected</b><br>
      <img src="https://github.com/user-attachments/assets/b154060a-cadf-4d4d-a64c-74abae48b9b8" width="100%">
    </td>
    <td align="center">
      <b>Hard Difficulty Selected</b><br>
      <img src="https://github.com/user-attachments/assets/5490bfe4-f2df-4277-979b-7a15e2deeb4b" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center">
      <b>Example of Game Score</b><br>
      <img src="https://github.com/user-attachments/assets/88a971a1-dbf1-43c9-a6e7-705d16dcf7dd" width="100%">
    </td>
    <td align="center">
      <b>Example of Game Loss</b><br>
      <img src="https://github.com/user-attachments/assets/d64a2448-0a99-4a11-b833-2af052e43097" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <b>Example of Game Completed</b><br>
      <img src="https://github.com/user-attachments/assets/a3daa30c-4301-4537-b1da-3b9f9bd03060" width="50%">
    </td>
  </tr>
</table>

# Hardware Attachments

- **Digilent Pmod I2S DAC Module**
  - Receives 16-bit digital audio samples from the FPGA and converts them into an analog signal.
  - Connects to the Pmod JA port on the Nexys A7-100T board.
  - An external speaker connects to the Pmod I2S audio output jack.
  - Plays the musical notes corresponding to successful tile hits, along with an out-of-tune sound when the player fails.

- **VGA Connector**
  - Connects the Nexys A7 board's VGA port to an external monitor using a VGA cable.
  - Displays the home screen, three gameplay columns, falling tiles, score-related gameplay visuals, and completion or failure screens.
  - Displays the green hit zone, which turns red when the player fails.

# Vivado and Nexys Upload Instructions

1. Open Vivado and create a new RTL project called "Piano Tiles".
2. Select the Nexys A7-100T FPGA board as the target device.
3. Download and import all `.sv` source files from the `src` folder in our GitHub repository and add them to the design sources:
   - `audio_controller.sv`
   - `clk_wiz_0.sv`
   - `clk_wiz_0_clk_wiz.sv`
   - `complete_screen.sv`
   - `dac_if.sv`
   - `failure_overlay.sv`
   - `leddec16.sv`
   - `piano_tiles.sv`
   - `song_rom.sv`
   - `start_screen.sv`
   - `tile_controller.sv`
   - `tone.sv`
   - `vga_sync.sv`
4. Download and import the required `.xdc` constraint file from the `constraints` folder:
   - `piano_tiles.xdc`
5. Make sure `piano_tiles` is selected as the top-level module in Vivado.
6. Run Synthesis to compile the design and check for errors.
7. Run Implementation to prepare the design for the FPGA.
8. Generate the Bitstream.
9. Connect the Nexys A7-100T board to the computer using USB. Ensure the VGA monitor, Pmod I2S DAC, and external speaker are properly connected.
10. Open Hardware Manager, click Auto Connect, and select Program Device to upload the generated bitstream to the FPGA.
11. Verify that the hardware connections are correct and the external monitor and speaker are functioning.
12. Once programmed, the game should enter its initial state, displaying the home screen on the VGA monitor and `0000` on the seven-segment display.

<img width="400" alt="Nexys A7 Hardware Setup" src="https://github.com/user-attachments/assets/bbb1fbf2-4291-4499-8c37-2ddfab38b66b" />

# Inputs

## Onboard Buttons

- **Left (BTNL, P17):** Presses tiles in the left column.
- **Center (BTNC, N17):** Presses tiles in the middle column.
- **Right (BTNR, M17):** Presses tiles in the right column.
- **Up (BTNU, M18):** Starts the selected level or restarts the game after failure.
- **Down (BTND, P18):** Returns the user to the home screen.

These buttons allow users to interact with the falling tiles. Depending on the selected difficulty, players must press individual buttons, hold buttons for long tiles, or press two buttons for double tiles.

## Difficulty Selection Switches

- **SW15:** Selects Easy - _Twinkle Twinkle Little Star_
- **SW14:** Selects Medium - _Jingle Bells_
- **SW13:** Selects Hard - _Carol of the Bells_

# Outputs

- **Four-Digit Seven-Segment Score Display**
  - Displays the player's score throughout gameplay.
  - Increments by one for each correctly completed normal or hold tile and by two for a double tile.

- **VGA Display**
  - Displays the home screen, difficulty selection, falling tiles, gameplay columns, and game completion or failure screens.
  - Shows a green hit zone that turns red when the player misses a tile or presses an incorrect button.

- **Pmod I2S DAC and External Speaker**
  - Produces the musical notes corresponding to the selected song as the player successfully presses tiles.
  - Plays an out-of-tune sound when the player makes a mistake, signaling the end of the game.

# Initial Research

In order to accurately recreate Piano Tiles, we first examined how standard piano keys are organized and how musical notes are represented by different frequencies. A piano keyboard contains 12 notes per octave, consisting of seven natural notes (C, D, E, F, G, A, B) and five sharp or flat notes. Moving up one full octave doubles a note's frequency, while moving up one semitone increases the frequency by a ratio of approximately 2^(1/12).

For our songs, "Twinkle Twinkle Little Star," "Jingle Bells," and "Carol of the Bells" were selected for their fit with the three difficulty levels and their recognizable melodies. We researched the frequencies and note sequences needed to reproduce each song, using notes primarily within the middle register of the piano keyboard.

Once we established the frequencies required for the songs, we needed to determine how to represent these notes digitally in SystemVerilog. During our initial audio testing, we experimented with generating square waves using a half-period clock count calculated from the FPGA's clock frequency and the desired musical frequency. This allowed us to test individual notes before developing the final audio implementation.

For the final game, we instead used the triangle-wave generator from Lab 5. The `tone.sv` module uses a 16-bit phase accumulator to generate digital audio samples, with the note's frequency determined by the pitch value supplied to the module. Since the audio sampling frequency is approximately 48.8 kHz, we converted each musical frequency into a corresponding pitch value using:

`Pitch Value = (Note Frequency × 65,536) / Audio Sample Frequency`

For example, the note C4 has a frequency of approximately 261.63 Hz, which corresponds to a pitch value of approximately 351. These values are stored in `song_rom.sv`, along with note durations measured in video frames.

When a player successfully hits a tile, the corresponding note is selected from the song ROM and passed to `tone.sv`, which generates the digital waveform. The `dac_if.sv` module then sends the audio samples one bit at a time to the external DAC using the I2S communication interface. The DAC converts the digital samples into an analog signal that can be played through the speaker. The audio controller also generates the required timing signals, including `dac_MCLK`, `dac_SCLK`, and `dac_LRCK`, to synchronize communication with the DAC.

# Starting Code/Changes

In order to start the project, we used Labs 5 and 6 as the foundation for the VGA display pipeline, clock management, and external Pmod I2S DAC interfacing. The existing modules provided a starting point for generating VGA signals and audio waveforms, while the gameplay features, tile management, song lookup tables, and state machine logic were developed specifically for our Piano Tiles implementation.

<img width="650" alt="Starting VGA and Clock Code" src="https://github.com/user-attachments/assets/ccc05d39-c42d-4c6a-ae2a-9b14ae7ffeb2" />

The VGA synchronization and Clock Wizard components from the lab starter code were kept to generate the required pixel clock and horizontal and vertical synchronization signals. Instead of displaying the original bouncing ball, we modified the pixel generation logic to divide the screen into three vertical gameplay columns, draw falling tiles, and display a green hit zone that changes to red when the player fails.

<img width="490" alt="Modified VGA Display Logic" src="https://github.com/user-attachments/assets/41daf681-d5da-4f7e-8ad8-c8f726ad0bde" />

For audio, we reused the `tone.sv` and `dac_if.sv` modules from Lab 5 without functional changes. These modules already handled digital waveform generation and communication with the external DAC. However, instead of using the original siren and wail generator, we implemented `audio_controller.sv` to accept specific musical note pitches from the game. We also created `song_rom.sv` to store the note sequences and durations for all three songs. This allowed us to generate the correct musical notes whenever tiles were successfully hit, rather than continuously changing the pitch as in the original siren example.

Lastly, we modified the board output drivers and constraints file to support the complete gameplay system. We mapped the 100 MHz system clock, VGA color and synchronization signals, and Pmod JA audio pins C17, D18, E18, and G17. We also configured the difficulty switches SW15-SW13, navigation and column buttons, and four-digit seven-segment score display. Additional state machine logic was implemented to manage the home screen, gameplay, failure, restart, and level completion states.

# Development Process

Piano Tiles was built through small incremental iterations, all documented in our GitHub commit history. This approach allowed us to test each individual feature on the Nexys A7-100T board before moving on to the next part of the project. Since our game involved multiple components operating simultaneously, testing each feature independently helped us identify issues before integrating the complete system.

We began by using Labs 5 and 6 as our baseline for VGA synchronization and Pmod I2S DAC communication. Once our inputs and outputs were established, we configured the `.xdc` constraints file to map the 100 MHz clock, VGA display signals, difficulty switches, navigation buttons, column buttons, seven-segment display, and audio pins.

<img width="600" alt="FPGA Constraints and Pin Mapping" src="https://github.com/user-attachments/assets/d4e58ab7-d611-485e-af5c-7e3c39456a28" />

Our first visual implementation focused on dividing the VGA screen into three vertical gameplay columns and displaying a single black test tile. We used the VGA controller's current horizontal and vertical pixel coordinates to determine where different objects should appear on the screen. We then added a green hit zone at the bottom to indicate where the player needed to press each tile.

Once the basic graphics were working, we developed a dedicated tile controller to manage tile positions and movement. The tile's vertical position was updated using the VGA frame synchronization signal rather than the raw 100 MHz system clock, allowing the tile to move at a controlled speed. We also replaced the initial fixed movement with a configurable speed value so the falling rate could be adjusted for each difficulty level.

<img width="440" alt="Initial Tile Movement Code" src="https://github.com/user-attachments/assets/44ae1a1b-6e2c-46c0-9526-accfc93a31d9" />

We then implemented button detection to determine whether the player pressed the correct column while a tile was inside the hit zone. If the wrong button was pressed or a tile was missed, the game would enter its failure state and change the hit zone from green to red. After confirming that the single-tile hit detection worked correctly, we expanded the game to support multiple tiles simultaneously, first introducing a second tile and then tracking tiles across all three columns.

The tile controller was updated to store each tile's vertical position, column, type, and active status using separate arrays. This allowed multiple tiles to be displayed and managed at the same time.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="https://github.com/user-attachments/assets/ebc2329b-ed3d-431d-bc96-50c8e5446ce2" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="https://github.com/user-attachments/assets/33c95874-5727-492d-989e-b9d6efa940ac" width="100%">
    </td>
  </tr>
</table>

Next, we implemented the score counter and connected it to the board's four-digit seven-segment display. The score increases as tiles are successfully completed. We also expanded the gameplay state machine to include the home screen, active gameplay, failure, and level completion states. The player can select a difficulty before starting, restart after failing, or return to the home screen using the onboard buttons.

During testing, we discovered that our initial tile speed was too fast for players to comfortably begin the game. To address this, we adjusted the starting positions so tiles entered from the top of the screen and updated the movement speeds for the different difficulty levels. We also implemented a 16-bit Linear Feedback Shift Register (LFSR) to generate pseudorandom tile columns and types, preventing the game from following the same simple repeating tile pattern.

Once the three difficulty levels were implemented, we introduced additional gameplay mechanics. Medium difficulty includes hold tiles that require the player to keep a button pressed until the tile is completed. Hard difficulty includes both hold tiles and double tiles, where two columns must be pressed together. These features required additional logic to track the player's input and determine whether each tile had been successfully completed.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="https://github.com/user-attachments/assets/98f56b6b-8d01-42a0-9a3d-169d5c0a3252" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="https://github.com/user-attachments/assets/1810ca3c-4083-42d1-80b4-d67e853dacc3" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <img src="https://github.com/user-attachments/assets/974647ef-de18-4c36-bf2e-0886901001b0" width="55%">
    </td>
  </tr>
</table>

For our audio, we initially tested the sound separately from the main game to avoid introducing unnecessary problems during integration. Our early testing included generating an individual 440 Hz A4 tone and experimenting with square-wave generation using calculated half-period clock counts. These tests helped us understand how musical frequencies could be represented digitally and how audio data could be transmitted through the Pmod I2S DAC.

After the initial experiments, we adapted the Lab 5 audio implementation for the final game. We reused the existing triangle-wave generator in `tone.sv` and serial DAC interface in `dac_if.sv`, replacing the original siren control with `audio_controller.sv`. We then created `song_rom.sv` to store the melodies and note durations for all three difficulty levels. The tile controller assigns note indices to tiles, and successful hits trigger playback of the corresponding musical notes.

The audio controller uses the FPGA's 100 MHz clock to generate the required DAC timing signals and passes the note pitch to `tone.sv`. The resulting digital samples are transmitted through `dac_if.sv` to the physical DAC, which converts them into an analog signal for the speaker. We also added an out-of-tune note that plays when the player fails.

Finally, we implemented the three-round progression system so each song must be completed three times before the level ends. The tile movement speed increases by approximately 15% after each completed round. Since tile positions are stored as whole numbers, we used a fractional accumulator to distribute additional one-pixel movements across multiple frames. This produces a smoother average speed increase without requiring decimal pixel positions. After the final round, the game enters the completion state and displays the level completion screen.

The following screenshots show examples of the audio development and testing process.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="https://github.com/user-attachments/assets/d871c67c-54a5-4edd-b0ec-a53e9bb21c4e" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="https://github.com/user-attachments/assets/c7e6504a-f41f-4928-8a53-879ccdddf743" width="100%">
    </td>
  </tr>
</table>

# Group Member Contributions

**Madison Parente:** Served as the lead developer, taking primary responsibility for architecting and writing the game's SystemVerilog code and gameplay logic. She also conducted hardware testing, running the project directly from her laptop connected to the Nexys A7 board to verify the game output and functionality.

**Julianne Cifrodella:** Served as the team's piano expert, conducting research into musical notes, frequencies, and their audio implementation. She also contributed to brainstorming the game's core functionality, selecting songs, and designing the Easy, Medium, and Hard difficulty levels alongside other gameplay mechanics.

**Mikayla Minton:** Worked on project organization and repository management by structuring the GitHub documentation and contributing to the design and layout of the project poster. She also collaborated on audio research and helped establish the game's initial functionality, song selection, difficulty levels, and gameplay design.

_"We pledge our honor that we have abided by the Stevens Honor System" - MP, JC, MM_

All team members contributed to the project, working together in the lab to implement and test Piano Tiles. While members were responsible for different sections, collaboration occurred throughout the project to ensure participation in the overall development and testing process.

# Conclusion

Overall, our Piano Tiles implementation successfully demonstrated an interactive game developed at the hardware level using SystemVerilog on the Nexys A7-100T FPGA board. The project combined VGA graphics, real-time gameplay state management, pseudorandom tile generation, scoring, and digital audio playback into one functioning system.

Throughout the development process, we gained experience designing and testing digital hardware, debugging clock and timing logic, implementing state machines, and integrating multiple SystemVerilog modules. By building and testing the project incrementally, we were able to develop a complete game with three difficulty levels, interactive audio, and increasing gameplay speed.
