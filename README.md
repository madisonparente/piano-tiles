
# Digital System Design Final Project: "Piano-Tiles"
By Julianne Cifrodella, Mikayla Minton, and Madison Parente

# Expected Behavior
This project is a recreation of the app "Piano Tiles 2" using the NexysA7-100T FPGA board in SystemVerilog, run through Vivado. The "Piano Tiles 2" game consists of black tiles moving down the screen, running from top to bottom, and the user is in charge of pressing them before they reach the bottom in order to play the notes of a song until it is completed. The screen has a green section at the bottom where users are expected to press the P17 for the left column, N17 for the middle column, and M17 for the right column. If the user fails to press the correct button for the corresponding tile, the bottom green part of the screen turns red, an "off-note" key is played to signal the mistake, and the game is over. The score is then displayed as collected on the LED display. 

Our game has three difficulty levels: easy featuring "Twinkle Twinkle Little Star," medium featuring "Jingle Bells," and hard featuring "Carol of the Bells." Each song repeats its chorus three times, with the speed gradually increasing after each completed iteration. Easy mode consists of regular one-touch tiles, while medium mode introduces long tiles that require the user to hold down the corresponding button for the duration of the note. Hard mode includes regular tiles, long tiles, and double tiles, which require the user to press two buttons simultaneously. Our recreation produces audio corresponding to the notes of each song, using musical notes in C major. When starting the game, users are brought to the home screen, where they can select their desired difficulty using the Nexys A7 switches: SW15 for easy, SW14 for medium, and SW13 for hard. 

Block Diagram: 
<img width="2115" height="2019" alt="Untitled" src="https://github.com/user-attachments/assets/e82d5017-33d4-4788-850c-bc2049e30900" />


# Images & Videos of Behavior 

Gameplay Video with Audio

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



# Attachments 
- Digilent Pmod I2S DAC Module
     - Outputs 16-bit square-wave piano notes for each son when tiles are successfully hit, as well as out-of-tune noise for level failure
     - The module connects to the Pmod port JA on our Nexys A7-100T board 
      - An external speaker connects directly to the Pmod I2S audio output jack using an external speaker 
- VGA Connector 
   - Connects the board's female VGA port to a monitor using a male VGA cable 
  - Outputs all the game visuals, including the home/start screen, play screen consisting of three vertical gameplay columns, falling black tiles, and the color-changing bottom hit bar

# Vivado and Nexys Upload Instructions 
  1. Open Vivado and create a new RTL project called "Piano Tiles"
  2. Select the Nexys a7-100T FPGA board as the target device
  3. Download and import all .sv source files from the src folder in our GitHub repository and add them to the design sources
       - audio_controller.sv, clk_wiz_0.sv, clk_woz_0_clk_wiz.sv, complete_screen.sv, dac_if.sv, failure_overlay.sv, leddec16.sv, piano_tiles.sv, song_rom.sv, start_screen.sv, tile_controller.sv, tone.sv and vga_sync.sv
  4. Download and import all the required .xdc constraint files from the constraints folder and add them to the project
       - piano_tiles.xdc
  5. Make sure the main game module is selected as the top module in Vivado.
  6. Run Synthesis to compile and verify the design.
  7. Run Implementation to prepare the design for the FPGA.
  8. Generate the Bitstream.
  9. Connect the Nexys A7-100T board to the computer using USB. Ensure the VGA monitor and Pmod I2S DAC with an external speaker are connected properly.
  10. Open Hardware Manager, click Auto Connect, and click Program Device to upload the generated bitstream to the FPGA.
  11. Ensure that all attachments and hardware connections, including external displays and speakers, are plugged in and function properly, as well as are properly connected to the board/device. 
  12. The game should enter its initial state when you see the home screen on the VGA monitor and "0000" displayed on the board.
<img width="3024" height="4032" alt="81907711584__A0EF9305-08B9-406E-887F-C7A2C123789D" src="https://github.com/user-attachments/assets/bbb1fbf2-4291-4499-8c37-2ddfab38b66b" />


# Inputs:  
- All 5 Onboard Buttons
    - Left (P17): Presses tiles in the left column.
    - Center (N17): Presses tiles in the middle column.
    - Right (M17): Presses tiles in the right column.
    - Up (M18): Starts the selected level or restarts the game.
    - Down (P18): Returns the user to the main menu.
These buttons allow users to interact with the falling tiles. Depending on the difficulty level, users must press individual buttons, hold buttons for long tiles, or press two buttons simultaneously for double tiles.

- First 3 Onboard Switches (SW15, SW14, SW13)
     - SW15: selects the easy level - _Twinkle Twinkle Little Star_
     - SW14: selects the medium level - _Jingle Bells_
     - SW13: selects the hard level - _Carol of the Bells_

# Outputs: 
- LED Score Display
    - Displays the player's score, increasing with each correctly completed tile.
- VGA Display
    - Displays the home screen, three gameplay columns, falling tiles, and game-over screen.
    - Shows a green hit zone that turns red when the player misses a tile or presses an incorrect button.
 - Pmod I2S DAC and External Speaker
    - Generates the musical notes corresponding to the selected song as the player correctly presses the tiles.
    - Plays an off-note sound when the player makes a mistake, signaling the end of the game.

# Initial Research 

In order to accurately recreate Piano Tiles, we first examined how the standard piano keys are organized to re-create this behavior. A standard piano keyboard is arranged in a 12-note octave consisting of seven natural white keys C, D, E, F, G, A, B and five sharp or flat black keys. When playing a song, you can move up one full octave for different notes, but this movement doubles the sound frequency for our implementation. We found that this would increase the sound frequency by a constant ratio of 2^1/12. 

For our songs, "Twinkle Twinkle Little Star", medium featuring "Jingle Bells" and hard featuring "Carol of the Bells" were chosen not only for their fit to each level and holiday cheer but also because they can be played using the middle of the piano keyboard or C major notes to ease our implementation and focus on the implementation of these notes throughout all three songs. 

Once we were able to establish the frequencies we needed to obtain for each note of the song, we also needed to establish the duration at which they would have to be played to sound like the familiar songs. Since the Nexys A7 board works using a 100 MHz clock, we needed to develop a method to slow the clock down to match the exact speed needed for each piano key. To create the necessary musical tone, our code generates a square wave that switches back and forth between the high and low states. One full square wave requires two switches, which required us to calculate the exact amount of time required to wait before flipping the signal. We were able to do this by dividing 100,000,000 by twice the note's frequency: 

<img width="234" height="98" alt="Screenshot 2026-12-15 at 4 40 34 PM" src="https://github.com/user-attachments/assets/0134ad2f-2334-411b-a585-91079c0c4c70" />


For example, the code flips the signal every 191,113 clock ticks for the note C4 at the frequency of 261.63 Hz and every 113,636 ticks for the note A4 (440Hz). To play a melody, the audio module uses a lookup table under note_index that steps through all the notes in order and assigns each one a quarter note or half note duration, adding a brief 0.03s gap at the end to prevent notes from bleeding together. To turn these digital waves into sound, a 11 bit counter divides the board's 100 MHz clock down into the three timing clocks dac_MLK, dac_SCLK, and dac_LRCK, streaming the signal 16 bit volume samples one bit at a time over the dac_SDIN line. When the player initiates the game by pressing the column buttons as each black tile is inside of the green hitzone, it initiates the melody for each song, while missing a tile or hitting the incorrect button triggers an out-of-tune error note. 


# Starting Code/Changes: 

In order to start the project, we built our piano tiles game utilizing labs 5 and 6 as the starting structure for the VGA display pipeline, clock management and external Pmod I2S DAC interfacing. However, the rest of the code controlling the tiles, song lookup tables and gameplay state machine was created from scratch in SystemVerilog. 

<img width="833" height="333" alt="Screenshot 2026-12-15 at 4 37 07 PM" src="https://github.com/user-attachments/assets/ccc05d39-c42d-4c6a-ae2a-9b14ae7ffeb2" />

The VGA timing synchronization and clock wizard sections from the lab starter code was kept in our initial code. It was used as a template to generate the needed pixel clocks and horizontal or vertical sync signals. Instead of the original code rendering a single bouncing ball, we altered the pixel generation logic to alternatively divide the screen into three vertical gameplay columns, rendering falling black tiles and switching the bottom color between green and red depending on player success. 

<img width="493" height="256" alt="Screenshot 2026-12-15 at 4 37 48 PM" src="https://github.com/user-attachments/assets/41daf681-d5da-4f7e-8ad8-c8f726ad0bde" />

Instead of reusing the siren wail generator for our sound, we created a custom SystemVerilog audio module designed to provide music playback through the Diligent Pmod I2S module. Starting from a single-note 440 Hz test module in piano_audio.sv, we used this to establish the 11 bit I2S clock dividers dac_MCLK, dac_SCLK and dac_LRCk and a 16 bit output of dac_SDIN. Additionally, we combined this design with C major frequency lookup tables with quarter and half note times and 0.003-second silent gaps between notes to further complete the necessary objectives for gameplay. The audio module was also modified to respond directly to player gameplay, advancing notes only when tiles are hit successfully and switching the different melodies depending on the user's song or difficulty selection, scaling each pitch upward once one chorus loop is completed and outputting an out-of-tune note if the user fails to complete the game correctly. 

Lastly, we altered the board output drivers and constraints file to support our full game play loop. We wired the onboard LEDs to increment and display the player's score, adding +1 per correct tile hit alongside custom state machine logic used to develop our home screen, for starting and ending play. Utilizing the Nexys A7-110T constraints file, we mapped the 100 MHz system clock E3, VGA color and sync pins and Pmod port Ja audio pins C17, D18, E18, G17, also adding a custom input and output mapping for the difficulty switches SW15-S13, navigation and column buttons BTNC, BTNU, BTND, P17, N17, M17, and the score LED display. 


# Development Process: 

Piano tiles were built in small incremental iterations, all documented and viewable on our GitHub commit history tab. This was done purposefully to ensure each individual feature could be verified on the Nexys A7 - 100T board and functioning properly before moving on to the next portion since our game involved a lot of moving components at one time. We began first by utilizing labs 5 and 6 as our baseline for the VGA synchronization and Pmod I2S DAC interfacing. Once our inputs and outputs were finalized, we were then able to configure out .xdc constraints file with the goal of mapping our 100 MHZ system clock, VGA display pins, difficulty switches, navigation and column push buttons, onboard score LEDs, Pmod port and audio pins. 

<img width="809" height="290" alt="Screenshot 2026-12-15 at 5 44 08 PM" src="https://github.com/user-attachments/assets/d4e58ab7-d611-485e-af5c-7e3c39456a28" />

Our first iteration with visual components established our starter graphics module by comparing the VGA controller's current horizontal and vertical pixel coordinates and its screen boundaries to split the screen into three vertical gameplay columns and generate a single black test tile. In further commits, we added a vertical coordinate check at the very bottom of our screen this was done to create a bar that would turn green in the hitzone where a user was supposed to press the tile. We also developed a dedicated tile controller module to separate the gameplay logic and allow a single tile to move down by updating its vertical position on a divided clock signal rather than the raw 100 MHz clock. Once our team verified that the basic vertical scrolling worked correctly, we replaced the fixed movement with a configurable speed value so we were able to adjust the tile's falling rate across our different difficulty modes and increase the rate of speed slightly once each chorus of the song looped once. 

<img width="441" height="346" alt="Screenshot 2026-12-15 at 5 52 06 PM" src="https://github.com/user-attachments/assets/44ae1a1b-6e2c-46c0-9526-accfc93a31d9" />

With this completed, we then updated the tile controller to store and manage multiple tiles simultaneously across our screen and track each tile's vertical position and active status in parallel as our tiles moved downward on the screen. If a player pressed the incorrect button corresponding to the tiles or pressed when no tile was located in the designated hitzone, a fail is recorded, and the hit screen changes from green to red while a wrong note sound is played. Once we confirmed that our single hit detection worked as expected, we then were able to implement the controller and pixel logic, first adding a second tile to the screen, then scaling the column logic to draw and track tiles across all three of our lanes. 

<img width="475" height="102" alt="Screenshot 2026-12-15 at 5 53 41 PM" src="https://github.com/user-attachments/assets/ebc2329b-ed3d-431d-bc96-50c8e5446ce2" />

<img width="547" height="205" alt="Screenshot 2026-12-15 at 5 54 18 PM" src="https://github.com/user-attachments/assets/33c95874-5727-492d-989e-b9d6efa940ac" />

Next we updated the tile controller to have the ability to store and manage multiple tiles simultaneously, tracking each tile's vertical position and its status in parallel as the tiles move down the screen. Additionally, we added a score counter that increments by one on every correct tile hit and drives the onboard LEDs to display the player's progress level. State machine logic was used to handle the dedicated start and idle states, holding gameplay until the player hits the start button and pausing immediately if a tile passes below the green hitzone ot the wrong button is pressed, with a failed screen taking over that listens for the BTNU button to restart ot BTND to be pressed to return to the home screen. We also discovered our current speed was a bit too intense for players, so we implemented a commit that allowed the tiles to initialize only at the very top of the screen to give the player enough time to begin the game and made the tile generation more randomized so no patterns arose. 

<img width="467" height="122" alt="Screenshot 2026-12-15 at 5 56 34 PM" src="https://github.com/user-attachments/assets/98f56b6b-8d01-42a0-9a3d-169d5c0a3252" />

<img width="443" height="227" alt="Screenshot 2026-12-15 at 5 56 57 PM" src="https://github.com/user-attachments/assets/1810ca3c-4083-42d1-80b4-d67e853dacc3" />

<img width="423" height="214" alt="Screenshot 2026-12-15 at 5 57 29 PM" src="https://github.com/user-attachments/assets/974647ef-de18-4c36-bf2e-0886901001b0" />

For our audio, we built and verified the sound independently in an audio-testing/folder before connecting it to our main game to prevent unnecessary problems. The lab 6 Pmod JA pinout and clock division structure was used and modified from the 50 MHz clock to 100 MHz, also using an 11 bit running counter in order to generate the three I2S timing clocks (dac_MLCK, dac_SCLK and dac_LRCK). We also shifted the 16 bit square wave samples to send out one bit at a time over the dac_SDIN. After this was completed, we tested it using a single 440 Hz A4 tone found in the piano_audio.sv file by toggling a tone signal every 113,636 clock cycles and then expanded this code to piano_audio.sv in order to test the frequency accuracy on the full scale. To ensure the sounds resembled the songs, we added an always_comb case that has lookup tables to map each note_index to the correct pitch and duration with quarter notes being 0.4s long and half notes being 0.8s long. Note_timer ensures a 0.0.03s gap is maintained to ensure each note has its own distinct time in the song. Once all of these sounds were tested over our gameplay, we tied the audio module directly into the game's hit and fail logic across all three songs. 

<img width="449" height="343" alt="Screenshot 2026-12-15 at 5 45 26 PM" src="https://github.com/user-attachments/assets/d871c67c-54a5-4edd-b0ec-a53e9bb21c4e" />

<img width="485" height="652" alt="Screenshot 2026-12-15 at 5 46 00 PM" src="https://github.com/user-attachments/assets/c7e6504a-f41f-4928-8a53-879ccdddf743" />


# Group Member Contributions: 
Madison Parente: Served as our lead developer, taking primary responsibility for architecting and writing the game's code and backend logic. She also conducted testing, running the project directly from her laptop connected to the Nexys A7 board to verify the game output.

Julianna Cifrodella: Served as our team’s "piano expert," conducting backend research into musical notes and their audio implementation for our sound design. She also contributed to brainstorming the core functions of our game, selecting songs, and designing the Easy, Medium, and Hard difficulty tiers alongside other gameplay mechanics.

Mikayla Minton: Worked on project organization and repository management by structuring our GitHub documentation, and contributed to the design and layout of our project poster. Additionally, collaborated with Julie on audio research in order for our tiles to play the correct notes when pressed and helped implement core gameplay setup in brainstorming the game's key functions, selecting songs and designing the piano tiles game operations. 

All team members contributed to the project, working together in the lab to implement and test piano tiles. While team members were responsible for their sections, collaboration occurred throughout the project to ensure members had participation in many different aspects. 

# Conclusion 
Overall, our piano tiles implementation successfully demonstrated an interactive game at the hardware level utilizing SystemVerilog on the Nexys A7-100T FPGA board. Our team managed real-time game states, generating randomized tiles and synchronizing audio. Throughout the process we gained experience in building and testing hardware, verifying display logic game states as well as generating audio frequencies. We gained practical experience debugging clock division and integrating all these parts into a working game. 
