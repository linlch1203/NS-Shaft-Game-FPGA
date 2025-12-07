# NS-Shaft Game (FPGA)

This is a hardware design project created by Hans Lin and Jonathan. It implements a clone of the classic "NS-Shaft" game on an FPGA using Verilog HDL.

## Project Overview

The game is displayed on a VGA monitor and controlled using a PS/2 keyboard. The player controls a character that must navigate through platforms ("stairs") while avoiding obstacles ("spikes"). The game features scoring, difficulty levels, and different game states (playing, win, dead).

## Features

- **VGA Display**: 640x480 resolution @ 60Hz.
- **Game Logic**: Implemented entirely in hardware (Verilog).
- **Input**: PS/2 Keyboard (Keys: A, S, D).
- **Output**: 
  - VGA Monitor (Game visuals).
  - 7-Segment Display (Score).
  - LEDs (Game status/Debug).
- **Assets**: Custom graphics for player, spikes, and stairs stored in ROMs.
- **Difficulty Levels**: Toggleable via switch (Easy/Hard).
- **Game States**: Stop, Playing, Win, Dead.

## Game Rules

- **Goal**: Survive and climb as high as possible to increase your score.
- **Controls**:
  - `A`: Move Left
  - `D`: Move Right
  - `S`: Start Game (from Stop state)
- **Scoring**: Score increases over time.
- **Health**: You have 3 lives. Hitting spikes decreases life. Falling off the screen or hitting the top ceiling results in immediate death.
- **Win Condition**:
  - Easy Mode: Reach score 200.
  - Hard Mode: Reach score 999.

## Hardware Requirements

- Xilinx FPGA Development Board (e.g., Basys 3, Nexys 4).
- VGA Monitor.
- PS/2 Keyboard (or USB keyboard with PS/2 support if the board supports it).

## File Structure

- `Final project.xpr`: Vivado project file.
- `Final project.srcs/`: Source code directory.
  - `sources_1/new/`: Verilog source files (`.v`).
    - `main.v`: Top-level module containing the game engine.
    - `Keyboard.v`: PS/2 Keyboard driver.
    - `SyncGeneration.v`: VGA timing generator.
    - `segment.v`: 7-segment display controller.
    - `debounce.v`: Button debouncer.
    - `frequency_divider.v`: Clock divider.
  - `sources_1/ip/`: Xilinx IP cores (Block RAMs for graphics, Clock Wizard).
  - `constrs_1/new/`: Constraints file (`.xdc`) defining pin mappings.
- `png and coe/`: Source images and Coefficient files (`.coe`) used for initializing ROMs.

## How to Run

1. Open `Final project.xpr` in Xilinx Vivado.
2. Generate Bitstream.
3. Program the FPGA device.
4. Connect VGA monitor and Keyboard.
5. Use keys 'A' (Left), 'D' (Right), and 'S' (Down/Start?) to play.

## Authors

- Hans Lin
- Jonathan

## License

This project is for educational purposes.
