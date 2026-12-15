# Digital System Design Final Project: "Piano-Tiles"
By Julianne Cifrodella, Mikayla Minton, and Madison Parente

# Expected Behavior
This project is a recreation of the app "Piano Tiles 2" using the NexysA7-100T FPGA board in SystemVerilog, run through Vivado. The "Piano Tiles 2" game consists of black tiles moving down the screen, running from top to bottom, and the user is in charge of pressing them before they reach the bottom in order to play the notes of a song until it is completed. The screen has a green section at the bottom where users are expected to press the P17 for the left column, N17 for the middle column, and M17 for the right column. If the user fails to press the correct button for the corresponding tile, the bottom green part of the screen turns red and an "off-note" key is played to signal the mistake and the game is over. The score is then displayed as collected on the LED display. 

Our game has three modes, easy featuring "Twinkle Twinkle Little Star", medium featuring "Jingle Bells" and hard featuring "Carol of the Bells". Each song iterates through the chorus three times, becoming slightly faster once the user completes each iteration. The medium and hard modes, in addition to regular one-touch tiles, contain long tiles that the user must hold down to complete the note. Our recreation features sound output based on the song played, corresponding to notes in C major. Users, when joining the game, are taken to the home page where they are able to choose between one of the three levels via the switches SW15 for easy, SW14 for medium and SW13 for hard. 


// Add some pics of the screen + board 

// Add Block Diagram 

# Video of Behavior 
Video: ENTER LINK HERE 

Example of Game Loss: 
// add picture 

Example of Gameplay: 
// add picture 

# Attachments 


# Vivado and Nexys Upload Instruction 
  1. Create a new project called "Piano Tiles" in Vivado
  2. Download and import all .vhd source files from the GitHub page as source files to the project
  3. Download and import all constraints files to the project // add file names
  4. Choose Nexys A7-100T as the board utilized in the project
  5. Run Synthesis
  6. Run Implementation
  7. Generate Bitstream
  8. Open Hardware Manager, click Auto Connect, and Program Device followed by the device.
  9. Ensure that all attachments and hardware connections, including external displays and speakers, are plugged in and function properly as well as are properly connected to the board/device. /add picture with points to set up 
  10. The game should enter its initial state when you see the home screen and "0000" displayed on the LED screen //add picture 

# Inputs:  
- All 5 Onboard Buttons
    - Directional buttons to allow the user to navigate through the game
    - P17, N17, M17 are used to allow the user to press the three tiles when prompted to complete the song
    - P18 allows the user to navigate back to the home screen
    - M18 allows the user to begin the level once selected
- First 3 Onboard Switches (SW15, SW14, SW13)
     - SW15 to select the easy level
     - SW14 to select the medium level
     - SW13 to select the hard level

# Outputs: 
- LED Display
    - Shows the current score
- VGA Connector
    - Displays the home screen and the gameplay
 - DAC Module & External Speakers 
     - Plays the square wave piano melody as tiles are hit and an out-of-tune error when a tile is missed or the wrong button is pressed

# Initial Research 

In order to accurately recreate Piano Tiles, we first examined how the standard piano keys are organized to re-create this behavior. A standard piano keyboard is arranged in a 12-note octave consisting of seven natural white keys C, D, E, F, G, A, B and five sharp or flat black keys. When playing a song, you can move up one full octave for different notes, but this movement doubles the sound frequency for our implementation. We found that this would increase the sound frequency by a constant ratio of 2^1/12. 

For our songs, "Twinkle Twinkle Little Star", medium featuring "Jingle Bells" and hard featuring "Carol of the Bells" were chosen not only for their fit to each level and holiday cheer but also because they can be played using the middle of the piano keyboard or C major notes to ease our implementation and focus on the implementation of these notes throughout all three songs. 

Once we were able to establish the frequencies we needed to obtain for each note of the song, we also needed to establish the duration at which they would have to be played to sound like the familiar songs. Since the Nexys A7 board works using a 100 MHz clock, we needed to develop a method to slow the clock down to match the exact speed needed for each piano key. To create the necessary musical tone, our code generates a square wave that switches back and forth between the high and low states. One full square wave requires two switches, which required us to calculate the exact amount of time required to wait before flipping the signal. We were able to do this by dividing 100,000,000 by twice the note's frequency: 

<img width="234" height="98" alt="Screenshot 2026-12-15 at 4 40 34 PM" src="https://github.com/user-attachments/assets/0134ad2f-2334-411b-a585-91079c0c4c70" />


For example, the code flips the signal every 191,113 clock ticks for the note C4 at the frequency of 261.63 Hz and every 113,636 ticks for the note A4 (440Hz). To play a melody, the audio module uses a lookup table under note_index that steps through all the notes in order and assigns each one a quarter note or half note duration, adding a brief 0.03s gap at the end to prevent notes from bleeding together. To turn these digital waves into sound, a 11 bit counter divides the board's 100 MHz clock down into the three timing clocks dac_MLK, dac_SCLK, and dac_LRCK, streaming the signal 16 bit volume samples one bit at a time over the dac_SDIN line. When the player initiates the game by pressing the column buttons as each black tile is inside of the green hitzone, it initiates the melody for each song, while missing a tile or hitting the incorrect button triggers an out-of-tune error note. 


# Starting Code/Changes: 

In order to start the project, we built our piano tiles game utilizing labs 5 and 6 as the starting structure for the VGA display pipeline, clock management and external Pmod I2S DAC interfacing. However, the rest of the code controlling the tiles, song lookup tables and gameplay state machine was created from scratch in SystemVerilog. 

<img width="833" height="333" alt="Screenshot 2026-12-15 at 4 37 07 PM" src="https://github.com/user-attachments/assets/ccc05d39-c42d-4c6a-ae2a-9b14ae7ffeb2" />

The VGA timing synchronization and clock wizard modules from the lab starter code were kept as provided to generate the needed pixel clocks and horizontal or vertical sync signals. Instead of it rendering a single bouncing ball, we altered the pixel generation logic to divide the screen into three vertical gameplay columns, rendering falling black tiles and switching the bottom color between green and red depending on player success. 

<img width="493" height="256" alt="Screenshot 2026-12-15 at 4 37 48 PM" src="https://github.com/user-attachments/assets/41daf681-d5da-4f7e-8ad8-c8f726ad0bde" />

Instead of reusing the siren wail generator for our sound, we created a custom SystemVerilog audio module designed to provide music playback through the Diligent Pmod I2S module. Starting from a single-note 440 Hz test module in piano_audio.sv, we used this to establish the 11 bit I2S clock dividers dac_MCLK, dac_SCLK and dac_LRCk and a 16 bit output of dac_SDIN. Additionally, we combined this design with C major frequency lookup tables with quarter and half note times and 0.003-second silent gaps between notes to further complete the necessary objectives for gameplay. The audio module was also modified to respond directly to player gameplay, advancing notes only when tiles are hit successfully and switching the different melodies depending on the user's song or difficulty selection, scaling each pitch upward once one chorus loop is completed and outputting an out-of-tune note if the user fails to complete the game correctly. 

Lastly we altered the board output drivers and constraints file to support our full game play loop. We wired the onboard LEDs to increment and display the player's score, adding +1 per correct tile hit alongside custom state machine logic used to develop our home screen, for starting and ending play. Utilizing the Nexys A7-110T constraints file, we mapped the 100 MHz system clock E3, VGA color and sync pins and Pmod port Ja audio pins C17, D18, E18, G17, also adding a custom input and output mapping for the difficulty switches SW15-S13, navigation and column buttons BTNC, BTNU, BTND, P17, N17, M17, and the score LED display. 


# Development Process: 

Piano tiles were built in small incremental iterations, all documented and viewable on our GitHub commit history tab. This was done purposefully to ensure each individual feature could be verified on the Nexys A7 - 100T board and functioning properly before moving on to the next portion since our game involved a lot of moving components at one time. We began first by utilizing labs 5 and 6 as our baseline for the VGA synchronization and Pmod I2S DAC interfacing. Once our inputs and outputs were finalized, we were then able to configure out .xdc constraints file with the goal of mapping our 100 MHZ system clock, VGA display pins, difficulty switches, navigation and column push buttons, onboard score LEDs, Pmod port and audio pins. 

add pic 

Our first iteration with visual components established our starter graphics module by comparing the VGA controller's current horizontal and vertical pixel coordinates and its screen boundaries to split the screen into three vertical gameplay columns and generate a single black test tile. In further commits, we added a vertical coordinate check at the very bottom of our screen this was done to create a bar that would turn green in the hitzone where a user was supposed to press the tile. We also developed a dedicated tile controller module to separate the gameplay logic and allow a single tile to move down by updating its vertical position on a divided clock signal rather than the raw 100 MHz clock. Once our team veritifed that the basic vetical scrolling worked correct we replaced the fixed movement with a configurable speed value so we were able to adjust the tile's falling rate across our different difficulty modes and increase the rate of speed slightly once each chrous of the song looped once. 

add pic 

With this completed, we then updated the tile controller to store and manage multiple tiles simultaneously across our screen and track each tile's vertical position and active status in parallel as our tiles moved downward on the screen. 

# Group Member Contributions: 
Maddison Parente: served as our lead developer, taking primary responsibility for architecting and writing the game's code and backend logic. She also conducted testing, running the project directly from her laptop connected to the Nexys A7 board to verify the game output.

Julianna Cifrodella: served as our team’s "piano expert," conducting backend research into musical notes and their audio implementation for our sound design. She also contributed to brainstorming the core functions of our game, selecting songs, and designing the Easy, Medium, and Hard difficulty tiers alongside other gameplay mechanics.

Mikayla Minton: Worked on project organization and repository management by structuring our GitHub documentation, and contributed to the design and layout of our project poster. Additionally, collaborated with Julie on audio research in order for our tiles to play the correct notes when pressed and helped implement core gameplay setup in brainstorming the game's key functions, selecting songs and designing the piano tiles game operations. 

All team members contributed to the project, working together in the lab to implement and test piano tiles. While team members were responsible for their sections, collaboration occurred throughout the project to ensure members had participation in many different aspects. 

# Conclusion 
