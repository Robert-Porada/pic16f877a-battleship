# Battleship on a PIC16F877A, in assembly

A two-player Battleship game written in assembly for the PIC16F877A microcontroller and played in the PICSimLab simulator. Players choose a row and a column with push buttons. An 8×8 LED matrix shows their shots, and a 16×2 LCD reports hits, misses and the winner.

There is no C and no library code: the game logic and the drivers for the LCD and the LED matrix are all hand-written assembly.

![Demo game in PICSimLab](media/demo.gif)

*A scripted demo game in PICSimLab at real speed. Yellow rings mark the button being pressed (added for the clip). Most of the game is skipped.*

## Running it

1. Install [PICSimLab](https://github.com/lcgamboa/picsimlab) (tested with version 0.9.3 on Windows).
2. Choose **File → Load Workspace** and open `PicsimLab/battleship.pzw`. The workspace contains the board, the parts and the compiled program.
3. Play with the **Rows** and **Columns** buttons in the *Spare parts* window.

## How to play

- Players take turns, and the LCD shows whose turn it is.
- Press a row button (RB0–RB7, row 1 to row 8), then a column button (RC7–RC0, left to right).
- The matrix shows all shots of the player whose turn it is. The LCD shows `HIT!` or `MISS`, then the turn passes to the other player.
- Each player has a fleet of 10 ships: one of 4 cells, two of 3, three of 2 and four of 1, 20 cells in total. The first player to hit all 20 cells of the other fleet wins.

## How it works

The clip below shows the four boards in RAM during the demo game. It starts with the ship bytes in `main.asm` and draws each byte as a row of cells. Each player's shots are shown next to the ships they aim at. The panel under the boards shows the bit operations of each move: the buttons give one bit for the row and one for the column, the shot is saved with OR, and the hit test is an AND with the ships row. The first two moves are shown step by step, the next two only with the hit test. At the end, the win test checks all 8 rows of player 2's fleet.

![The game state in memory](media/memory.gif)

*The same game as in the clip above, as it looks in RAM. The board bytes were read from the simulator's memory after every move. Hit colours and ✓ marks are computed from them.*

### Boards as bits

A board is 8 bytes, one per row, and each bit is one cell (bit 7 is the leftmost column). Each player has two boards: ships and shots. With this layout the game rules become bitwise operations:

- **Taking a shot** sets the column bit in the selected row of the shots board. The row byte is found by indirect addressing (`FSR`/`INDF`).
- **Hit test:** AND the shot with the same row of the opponent's ships. If the result is not zero (`Z` = 0), it is a hit.
- **Win test:** a player has won when every ship cell has been shot, i.e. ships ⇒ shots. For one row that is `(NOT ships) OR shots == 0xFF`, so the check is `COMF`, `IORWF` and a compare with `0xFF`, once for each of the 8 rows.

### Buttons

The row buttons are on `PORTB` and the column buttons on `PORTC`. The program polls `PORTB` until a bit is set, keeps that bit as the selected row, then does the same for the column on `PORTC`.

### LED matrix

The matrix module is driven by a MAX7219 chip connected to three pins of `PORTA` (DIN, LOAD, CLK). The program sends its serial protocol bit by bit: each command is 16 bits (register address, then data), sent MSB first with one clock pulse per bit and latched with a LOAD pulse. At startup it writes `0x01` to the shutdown register (`0x0C`) to turn the display on. To show a board, it writes the 8 row bytes to the digit registers 1–8.

The clip below shows the three pins after player 1's first shot in the demo game (row 3, column 6). The program redraws the whole matrix with 8 commands, one per row. The clip zooms in on the command for row 3 and reads its 16 bits one by one: 4 ignored bits, the register number (3 = row 3) and the data byte (`00000100` = column 6 on). Next to it you can see the code line that sets each bit. The LOAD pulse at the end lights the new dot.

![The LED matrix signals](media/matrix-signals.gif)

*Recorded in PICSimLab with its VCD Dump part. The time axis is real; the clip itself is slowed down.*

### LCD

An HD44780 display on an 8-bit bus: data on `PORTD`, the E and RS lines on `PORTE`. Each letter has a short routine that writes its ASCII code, and each message is a sequence of these calls.

The full RAM map is described at the top of [`Projekt.X/main.asm`](Projekt.X/main.asm).

## Changing the ships

The starting boards are at the top of `Projekt.X/main.asm`. Each `movlw` line is one row (`1` = ship), with a drawing of the board above it:

```asm
;   Player 1 starting board:
;     . # # # . . # .
;     . . . . . . . .
;     ...
    movlw   b'01110010'
    movwf   0x20
    movlw   b'00000000'
    movwf   0x21
```

After a change, rebuild the program (see below) and load the new hex file in PICSimLab with **File → Load Hex**.

## Building

The project was created in MPLAB X v5.15 with the MPASM assembler: open the `Projekt.X` folder as a project and choose **Clean and Build** (Shift+F11). The program is written to `Projekt.X/dist/default/production/Projekt.X.production.hex`. MPASM ships only with MPLAB X up to v5.35.

It also builds with the free [gputils](https://gputils.sourceforge.io/) (replace `<gputils>` with its install folder):

```sh
gpasm --mpasm-compatible -c -p p16f877a -o Projekt.X/main.o Projekt.X/main.asm
gplink -s <gputils>/lkr/16f877a_g.lkr -o PicsimLab/battleship.hex Projekt.X/main.o
```

## Limitations

- Ship positions are fixed in the program. There is no placement phase.
- The game reports hits and misses but not sunk ships, and it does not stop a player from shooting the same cell twice.
- It was tested only in PICSimLab. Real hardware would need longer LCD delays.

## Background

A project for the Autonomous Systems course at university, written in April 2024.

## Documentation

- [PIC16F877A datasheet](https://ww1.microchip.com/downloads/en/devicedoc/39582b.pdf)
- [PICSimLab documentation](https://lcgamboa.github.io/picsimlab_docs/stable/)
