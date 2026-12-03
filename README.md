# Digital System Design Final Project: "Piano-Tiles"
By Julianne Cifrodella, Mikayla Minton, and Madison Parente

# Expected Behavior
This project is a recreation of the app "Piano Tiles 2" using the NexysA7-100T FPGA board in SystemVerilog, run through Vivado. The "Piano Tiles 2" game consists of black tiles moving down the screen, running from top to bottom, and the user is in charge of pressing them before they reach the bottom in order to play the notes of a song until it is completed. The screen has a green section at the bottom where users are expected to press the P17 for the left column, N17 for the middle column, and M17 for the right column. If the user fails to press the correct button for the corresponding tile, the bottom green part of the screen turns red and an "off-note" key is played to signal the mistake and the game is over. The score is then displayed as collected on the LED display. 

Our game has three modes, easy featuring "Twinkle Twinkle Little Star", medium featuring "Jingle Bells" and hard featuring "_____". Each song iterates through the chorus three times, becoming slightly faster once the user completes each iteration. Our recreation features sound output based on the song played, corresponding to notes in C major. Users when joining the game are taken to the home page where they are able to choose between one of the three levels via the switches SW15 for easy, SW14 for medium and SW13 for hard. 

// Add some pics of the screen + board 

// Add Block Diagram 

# Video of Behavior 
Video: ENTER LINK HERE 

Example of Game Loss: 
// add picture 

Example of Game play: 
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

# Outputs: 

# Starting Code/Changes: 

# Development Process: 

-everything in iterations 
- view in commits
- independently tested notes beforehand
- test wrong note sound

# Group Member Contributions: 
Maddison Parente:  

Julianna Cifrodella: 

Mikayla Minton: 

# Conclusion 
