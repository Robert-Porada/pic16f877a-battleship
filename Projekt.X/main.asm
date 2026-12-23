#include <p16f877a.inc>
    __CONFIG _FOSC_EXTRC & _WDTE_OFF & _PWRTE_OFF & _BOREN_OFF & _LVP_ON & _CPD_OFF & _WRT_OFF & _CP_OFF
RES_VECT CODE 0x0000
    goto START
MAIN_PROG CODE
 
START
;   RAM MAP (bank 0)
;   0x20 - 0x27   player 1 ships, one byte per board row, one bit per column
;   0x28 - 0x29,
;   0x30 - 0x35   player 2 ships (0x2A - 0x2F hold other variables)
;   0x36 - 0x39,
;   0x40 - 0x43   player 1 shots
;   0x44 - 0x49,
;   0x50 - 0x51   player 2 shots
;   0x52          selected row (one bit set, read from PORTB)
;   0x53          selected column (one bit set, read from PORTC)
;   0x54          constant 0xFF used by the end-of-game check
;   0x70 - 0x71   LCD delay counters
;   0x72          player named on the LCD: b'00000001' player 1, b'00000010' player 2
;   0x73          flag: "SELECT COLUMN" already shown in this move
;   0x2A, bit 0   whose turn: 0 - player 1, 1 - player 2
;   0x2B, 0x2C    matrix row address and row data being sent
;   0x3A          copy of the shots row being updated
;   0x3B          bit counter used when sending data to the matrix
;   0x3C, bit 0   last shot: 1 - hit, 0 - miss
;   0x3C, bit 1   player 1 has won
;   0x3C, bit 2   player 2 has won
;   0x2D - 0x2F   DELAY counters
;
;   GAME DATA, KEPT IN BANK 0
    BCF	    STATUS, RP1
    BCF	    STATUS, RP0
;   Ship positions: one byte per board row, bit 7 = leftmost column, 1 = ship.
;   Fleet per player: 1 ship 4x1, 2 ships 3x1, 3 ships 2x1, 4 ships 1x1.
;
;   Ships must not touch, not even diagonally. Change these bytes to move them.
;   Player 1 starting board:
;     . # # # . . # .
;     . . . . . . . .
;     # . . . . # # .
;     # . . # . . . .
;     . . . # . . . #
;     # . . . . # . #
;     . . . . . . . #
;     # # # # . # . .
    movlw   b'01110010'
    movwf   0x20
    movlw   b'00000000'
    movwf   0x21
    movlw   b'10000110'
    movwf   0x22
    movlw   b'10010000'
    movwf   0x23
    movlw   b'00010001'
    movwf   0x24
    movlw   b'10000101'
    movwf   0x25
    movlw   b'00000001'
    movwf   0x26
    movlw   b'11110100'
    movwf   0x27
; 
;   Player 2 starting board:
;     # . # # # . . #
;     # . . . . . . #
;     # . # # . # . #
;     # . . . . # . .
;     . . . . . . . .
;     # # . # . # . .
;     . . . . . . . .
;     # . . . . . . #
    movlw   b'10111001'
    movwf   0x28
    movlw   b'10000001'
    movwf   0x29
    movlw   b'10110101'
    movwf   0x30
    movlw   b'10000100'
    movwf   0x31
    movlw   b'00000000'
    movwf   0x32
    movlw   b'11010100'
    movwf   0x33
    movlw   b'00000000'
    movwf   0x34
    movlw   b'10000001'
    movwf   0x35
;    
;   Player 1 shots, empty at start:
    movlw   b'00000000'
    movwf   0x36
    movlw   b'00000000'
    movwf   0x37
    movlw   b'00000000'
    movwf   0x38
    movlw   b'00000000'
    movwf   0x39
    movlw   b'00000000'
    movwf   0x40
    movlw   b'00000000'
    movwf   0x41
    movlw   b'00000000'
    movwf   0x42
    movlw   b'00000000'
    movwf   0x43
;    
;   Player 2 shots, empty at start:
    movlw   b'00000000'
    movwf   0x44
    movlw   b'00000000'
    movwf   0x45
    movlw   b'00000000'
    movwf   0x46
    movlw   b'00000000'
    movwf   0x47
    movlw   b'00000000'
    movwf   0x48
    movlw   b'00000000'
    movwf   0x49
    movlw   b'00000000'
    movwf   0x50
    movlw   b'00000000'
    movwf   0x51
    
;   Whose turn: 0x2A = 0 player 1, 0x2A = 1 player 2
    MOVLW   0x00
    MOVWF   0x2A

;   Selected row and column: RAM is random after power-up, so clear them
    CLRF    0x52
    CLRF    0x53

;   Constant used by the end-of-game check
    MOVLW   0xFF
    MOVWF   0x54
    
;   Last shot flag: 0x3C bit 0 = 1 hit, 0 miss
    BCF	    0x3C, 0

;   End-of-game flags: 0x3C bit 1 = player 1 won, bit 2 = player 2 won
    BCF	    0x3C, 1
    BCF	    0x3C, 2
    
;   INITIAL SETUP
;   PORT DIRECTIONS (TRIS) ARE SET IN BANK 1
    BCF	    STATUS, RP1
    BSF	    STATUS, RP0
    
;   PORTA: outputs to the LED matrix, only bits 0-2 are used (DIN, LOAD, CLK)
    MOVLW   0x00
    MOVWF   TRISA
;   PORTB: inputs, row buttons
    MOVLW   0xFF
    MOVWF   TRISB
;   PORTC: inputs, column buttons
    MOVLW   0xFF
    MOVWF   TRISC
;   PORTD: outputs, LCD data bus
    MOVLW   0x00
    MOVWF   TRISD
;   PORTE: outputs, LCD control lines (RE0 = E, RE2 = RS)
    MOVLW   0x00
    MOVWF   TRISE
    
;   BACK TO BANK 0
    BCF	    STATUS, RP1
    BCF	    STATUS, RP0

;   Wake up the LED matrix driver and set up the LCD
    call MATRIX_WAKE_UP
    call INIT_LCD
;   Main game loop
GAME_LOOP
;   PLAYER 1
    movlw b'00000001' ; player 1's turn
    movwf 0x72
    call SHOW_SELECT_ROW
    movlw 0x00
    movwf 0x73
    
    call DISPLAY_PLAYER_BOARD ; show player 1's shots on the LED matrix
    call READ_MOVE ; read player 1's move
    call DISPLAY_PLAYER_BOARD_PLAYER_1 ; show the new shot right away
    call SHOW_SHOT_RESULT ; show HIT or MISS on the LCD
    call CHECK_PLAYER_1_WON
    BTFSC   0x3C, 1 ; if player 1 has won,
    call PLAYER_1_WON ; show it and stop

;   PLAYER 2
    movlw b'00000010' ; player 2's turn
    movwf 0x72
    call SHOW_SELECT_ROW
    movlw 0x00
    movwf 0x73
    call DISPLAY_PLAYER_BOARD ; show player 2's shots on the LED matrix
    call READ_MOVE ; read player 2's move
    call DISPLAY_PLAYER_BOARD_PLAYER_2 ; show the new shot right away
    call SHOW_SHOT_RESULT ; show HIT or MISS on the LCD
    call CHECK_PLAYER_2_WON
    BTFSC   0x3C, 2 ; if player 2 has won,
    call PLAYER_2_WON ; show it and stop

    goto GAME_LOOP

;   ==============================================================
;   ===========================FUNCTIONS==========================
;   ==============================================================
;
;   ======================= PLAYER 1 WON =========================
PLAYER_1_WON
    call SHOW_WIN
    goto $ ; stop the program
    return
;
;   ============== CHECK WHETHER PLAYER 1 HAS WON ================
CHECK_PLAYER_1_WON
; Assume a win, then clear the flag if any row fails the check.
    BSF	    0x3C, 1
    
; Every ship cell must have been shot: ships => shots,
; which per row means (NOT ships) OR shots == 0xFF.
    COMF    0x28, 0 ; NOT (player 2 ships in row 1)
    IORWF   0x36, 0 ; OR player 1 shots in row 1
    SUBWF   0x54, 0
    BTFSS   STATUS, Z ; Z = 1: every ship cell in the row was shot
    BCF	    0x3C, 1 ; Z = 0: not yet
; Repeated for the remaining 7 rows.
    COMF    0x29, 0
    IORWF   0x37, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 1

    COMF    0x30, 0
    IORWF   0x38, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 1

    COMF    0x31, 0
    IORWF   0x39, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 1

    COMF    0x32, 0
    IORWF   0x40, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 1

    COMF    0x33, 0
    IORWF   0x41, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 1

    COMF    0x34, 0
    IORWF   0x42, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 1

    COMF    0x35, 0
    IORWF   0x43, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 1
    
    return
;   ======================= PLAYER 2 WON =========================
PLAYER_2_WON
    call SHOW_WIN
    goto $ ; stop the program
    return
;
;   ============== CHECK WHETHER PLAYER 2 HAS WON ================
CHECK_PLAYER_2_WON
    BSF	    0x3C, 2
    
    COMF    0x20, 0 ; NOT (player 1 ships in row 1)
    IORWF   0x44, 0 ; OR player 2 shots in row 1
    SUBWF   0x54, 0
    BTFSS   STATUS, Z ; Z = 1: every ship cell in the row was shot
    BCF	    0x3C, 2 ; Z = 0: not yet
; Repeated for the remaining 7 rows.
    COMF    0x21, 0
    IORWF   0x45, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 2

    COMF    0x22, 0
    IORWF   0x46, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 2

    COMF    0x23, 0
    IORWF   0x47, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 2

    COMF    0x24, 0
    IORWF   0x48, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 2

    COMF    0x25, 0
    IORWF   0x49, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 2

    COMF    0x26, 0
    IORWF   0x50, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 2

    COMF    0x27, 0
    IORWF   0x51, 0
    SUBWF   0x54, 0
    BTFSS   STATUS, Z 
    BCF	    0x3C, 2
    
    return
;   ===================== SHOW HIT OR MISS =======================
SHOW_SHOT_RESULT
    BTFSC   0x3C, 0 ; hit flag set?
    call SHOW_HIT
    
    BTFSS   0x3C, 0 ; hit flag clear?
    call SHOW_MISS
    
    MOVLW   0x03 ; keep the message on screen for a moment
    MOVWF   0x2D
    call DELAY

    return
    
;   ================ READ A MOVE: ROW, THEN COLUMN ================
READ_MOVE
;    Row selection (PORTB)
    BTFSC   PORTB, 0
    BSF	    0x52, 0
    BTFSC   PORTB, 1
    BSF	    0x52, 1
    BTFSC   PORTB, 2
    BSF	    0x52, 2
    BTFSC   PORTB, 3
    BSF	    0x52, 3
    BTFSC   PORTB, 4
    BSF	    0x52, 4
    BTFSC   PORTB, 5
    BSF	    0x52, 5
    BTFSC   PORTB, 6
    BSF	    0x52, 6
    BTFSC   PORTB, 7
    BSF	    0x52, 7
;    If a button was pressed go on to the column, otherwise keep waiting
    INCF    0x52, 1
    DECFSZ  0x52, 1
    goto READ_COLUMN
    goto READ_MOVE
    
READ_COLUMN
    decfsz 0x73, 1 ; 0x73 is 0 on the first pass, so the prompt is shown once
    call SHOW_SELECT_COLUMN
    movlw 0x01
    movwf 0x73
    BTFSC   PORTC, 0
    BSF	    0x53, 0
    BTFSC   PORTC, 1
    BSF	    0x53, 1
    BTFSC   PORTC, 2
    BSF	    0x53, 2
    BTFSC   PORTC, 3
    BSF	    0x53, 3
    BTFSC   PORTC, 4
    BSF	    0x53, 4
    BTFSC   PORTC, 5
    BSF	    0x53, 5
    BTFSC   PORTC, 6
    BSF	    0x53, 6
    BTFSC   PORTC, 7
    BSF	    0x53, 7

;    If a button was pressed save the move, otherwise keep waiting
    INCF    0x53, 1
    DECFSZ  0x53, 1
    goto SAVE_MOVE
    goto READ_COLUMN    
    
SAVE_MOVE
    
;   Whose move is it?
    BTFSS   0x2A, 0 ; bit test, skip if set
    goto    SAVE_MOVE_PLAYER_1
    BTFSC   0x2A, 0 ; bit test, skip if clear
    goto    SAVE_MOVE_PLAYER_2
    
SAVE_MOVE_PLAYER_1
;    Address of the selected row in player 1's shots
    
    BTFSC   0x52, 0
    MOVLW   0x36
    BTFSC   0x52, 1
    MOVLW   0x37
    BTFSC   0x52, 2
    MOVLW   0x38
    BTFSC   0x52, 3
    MOVLW   0x39
    BTFSC   0x52, 4
    MOVLW   0x40
    BTFSC   0x52, 5
    MOVLW   0x41
    BTFSC   0x52, 6
    MOVLW   0x42
    BTFSC   0x52, 7
    MOVLW   0x43
    
;    Indirect addressing: FSR points at that row
    MOVWF   FSR
    BCF	    STATUS, IRP
    
    BTFSC   0x52, 0
    MOVF    0x36, W
    BTFSC   0x52, 1
    MOVF    0x37, W
    BTFSC   0x52, 2
    MOVF    0x38, W
    BTFSC   0x52, 3
    MOVF    0x39, W
    BTFSC   0x52, 4
    MOVF    0x40, W
    BTFSC   0x52, 5
    MOVF    0x41, W
    BTFSC   0x52, 6
    MOVF    0x42, W
    BTFSC   0x52, 7
    MOVF    0x43, W
    
    MOVWF   0x3A
    
    BTFSC   0x53, 0
    BSF	    0x3A, 0
    BTFSC   0x53, 1
    BSF	    0x3A, 1
    BTFSC   0x53, 2
    BSF	    0x3A, 2
    BTFSC   0x53, 3
    BSF	    0x3A, 3
    BTFSC   0x53, 4
    BSF	    0x3A, 4
    BTFSC   0x53, 5
    BSF	    0x3A, 5
    BTFSC   0x53, 6
    BSF	    0x3A, 6
    BTFSC   0x53, 7
    BSF	    0x3A, 7
    
    MOVF    0x3A, W
    MOVWF   INDF
    
    ; Clear the hit flag left by the previous player
    BCF	    0x3C, 0 
    ; Did player 1 hit a ship of player 2?
    BTFSC   0x52, 0
    MOVF    0x28, W
    BTFSC   0x52, 1
    MOVF    0x29, W
    BTFSC   0x52, 2
    MOVF    0x30, W
    BTFSC   0x52, 3
    MOVF    0x31, W
    BTFSC   0x52, 4
    MOVF    0x32, W
    BTFSC   0x52, 5
    MOVF    0x33, W
    BTFSC   0x52, 6
    MOVF    0x34, W
    BTFSC   0x52, 7
    MOVF    0x35, W
    
    ; AND the ship row with the shot
    ANDWF   0x53, 0
    ; Z flag in STATUS:
    ; Z = 1 , The result of an arithmetic or logic operation is zero
    ; Z = 0 , The result of an arithmetic or logic operation is not zero
    BTFSS   STATUS, Z ; skip if Z = 1 (miss)
    BSF	    0x3C, 0 ; set the hit flag
    
    
;   NEXT PLAYER'S TURN
    BSF	    0x2A, 0

;   CLEAR THE SELECTED ROW AND COLUMN
    MOVLW   0x00
    MOVWF   0x52
    MOVLW   0x00
    MOVWF   0x53
  
    return

SAVE_MOVE_PLAYER_2
;    Address of the selected row in player 2's shots
    BTFSC   0x52, 0
    MOVLW   0x44
    BTFSC   0x52, 1
    MOVLW   0x45
    BTFSC   0x52, 2
    MOVLW   0x46
    BTFSC   0x52, 3
    MOVLW   0x47
    BTFSC   0x52, 4
    MOVLW   0x48
    BTFSC   0x52, 5
    MOVLW   0x49
    BTFSC   0x52, 6
    MOVLW   0x50
    BTFSC   0x52, 7
    MOVLW   0x51
    
    ;    Indirect addressing: FSR points at that row
    MOVWF   FSR
    BCF	    STATUS, IRP
    
    BTFSC   0x52, 0
    MOVF    0x44, W
    BTFSC   0x52, 1
    MOVF    0x45, W
    BTFSC   0x52, 2
    MOVF    0x46, W
    BTFSC   0x52, 3
    MOVF    0x47, W
    BTFSC   0x52, 4
    MOVF    0x48, W
    BTFSC   0x52, 5
    MOVF    0x49, W
    BTFSC   0x52, 6
    MOVF    0x50, W
    BTFSC   0x52, 7
    MOVF    0x51, W
    
    MOVWF   0x3A
    
    BTFSC   0x53, 0
    BSF	    0x3A, 0
    BTFSC   0x53, 1
    BSF	    0x3A, 1
    BTFSC   0x53, 2
    BSF	    0x3A, 2
    BTFSC   0x53, 3
    BSF	    0x3A, 3
    BTFSC   0x53, 4
    BSF	    0x3A, 4
    BTFSC   0x53, 5
    BSF	    0x3A, 5
    BTFSC   0x53, 6
    BSF	    0x3A, 6
    BTFSC   0x53, 7
    BSF	    0x3A, 7
    
    MOVF    0x3A, W
    MOVWF   INDF

    ; Clear the hit flag left by the previous player
    BCF	    0x3C, 0 
    ; Did player 2 hit a ship of player 1?
    BTFSC   0x52, 0
    MOVF    0x20, W
    BTFSC   0x52, 1
    MOVF    0x21, W
    BTFSC   0x52, 2
    MOVF    0x22, W
    BTFSC   0x52, 3
    MOVF    0x23, W
    BTFSC   0x52, 4
    MOVF    0x24, W
    BTFSC   0x52, 5
    MOVF    0x25, W
    BTFSC   0x52, 6
    MOVF    0x26, W
    BTFSC   0x52, 7
    MOVF    0x27, W
    
    ; AND the ship row with the shot
    ANDWF   0x53, 0
    ; Z flag in STATUS:
    ; Z = 1 , The result of an arithmetic or logic operation is zero
    ; Z = 0 , The result of an arithmetic or logic operation is not zero
    BTFSS   STATUS, Z ; skip if Z = 1 (miss)
    BSF	    0x3C, 0 ; set the hit flag
    
;   NEXT PLAYER'S TURN
    BCF	    0x2A, 0
    
;   CLEAR THE SELECTED ROW AND COLUMN
    MOVLW   0x00
    MOVWF   0x52
    MOVLW   0x00
    MOVWF   0x53
    
    return
    
    
;   ================ LED MATRIX (MAX7219 DRIVER) ==================
;   Clock pulse: the driver reads one bit from DIN
CLOCK_PULSE
    BSF	    PORTA, 2
    BCF	    PORTA, 2
    return

;   LOAD pulse: the driver latches the last 16 bits it received
LOAD_PULSE
    BSF	    PORTA, 1
    BCF	    PORTA, 1
    return
    
; Wake the driver up: write 0x01 to the shutdown register (0x0C)
MATRIX_WAKE_UP
;   Address byte: 0000 1100 (shutdown register)
    BCF	    PORTA, 0
    call CLOCK_PULSE
    call CLOCK_PULSE
    call CLOCK_PULSE
    call CLOCK_PULSE
    BSF	    PORTA, 0
    call CLOCK_PULSE
    call CLOCK_PULSE
    BCF	    PORTA, 0
    call CLOCK_PULSE
    call CLOCK_PULSE
;   Data byte: 0000 0001 (normal operation)
    call CLOCK_PULSE
    call CLOCK_PULSE
    call CLOCK_PULSE
    call CLOCK_PULSE
    call CLOCK_PULSE
    call CLOCK_PULSE
    call CLOCK_PULSE
    BSF	    PORTA, 0
    call CLOCK_PULSE
    call LOAD_PULSE
    return    


DISPLAY_PLAYER_BOARD
;    Whose shots to show?
    BTFSS   0x2A, 0 ;BIT TEST SKIP IF SET
    goto    DISPLAY_PLAYER_BOARD_PLAYER_1
    goto    DISPLAY_PLAYER_BOARD_PLAYER_2    
    
    
DISPLAY_PLAYER_BOARD_PLAYER_1
    MOVLW   0x01
    MOVWF   0x2B
    MOVF    0x36, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x02
    MOVWF   0x2B
    MOVF    0x37, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x03
    MOVWF   0x2B
    MOVF    0x38, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x04
    MOVWF   0x2B
    MOVF    0x39, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x05
    MOVWF   0x2B
    MOVF    0x40, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x06
    MOVWF   0x2B
    MOVF    0x41, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x07
    MOVWF   0x2B
    MOVF    0x42, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x08
    MOVWF   0x2B
    MOVF    0x43, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA

    return

DISPLAY_PLAYER_BOARD_PLAYER_2
    MOVLW   0x01
    MOVWF   0x2B
    MOVF    0x44, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x02
    MOVWF   0x2B
    MOVF    0x45, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x03
    MOVWF   0x2B
    MOVF    0x46, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x04
    MOVWF   0x2B
    MOVF    0x47, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x05
    MOVWF   0x2B
    MOVF    0x48, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x06
    MOVWF   0x2B
    MOVF    0x49, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x07
    MOVWF   0x2B
    MOVF    0x50, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA
    MOVLW   0x08
    MOVWF   0x2B
    MOVF    0x51, W
    MOVWF   0x2C
    call DISPLAY_ON_MATRIX_ROW_DATA

    return    
; Send one row: digit address from 0x2B, then row data from 0x2C, MSB first
DISPLAY_ON_MATRIX_ROW_DATA
    BCF	    PORTA, 0
    MOVLW   0x08
    MOVWF   0x3B   
DISPLAY_ADDRESS_LOOP
    BTFSC   0x2B, 7 ;bit test skip if clear
    BSF	    PORTA, 0
    call    CLOCK_PULSE
    BCF	    PORTA, 0
    BCF	    STATUS, C
    RLF	    0x2B, 1
    
    DECFSZ  0x3B, 1
    goto DISPLAY_ADDRESS_LOOP

    
    MOVLW   0x08
    MOVWF   0x3B
DISPLAY_VALUE_LOOP
    BCF	    PORTA, 0
    BTFSC   0x2C, 7 ;bit test skip if clear
    BSF	    PORTA, 0
    call    CLOCK_PULSE
    BCF	    PORTA, 0
    BCF	    STATUS, C
    RLF	    0x2C, 1
    
    DECFSZ  0x3B, 1
    goto DISPLAY_VALUE_LOOP
    call LOAD_PULSE
    return
    
;================ DELAY =======================
DELAY
    movlw 0xff
    movwf 0x2E
    decfsz 0x2D, 1
    goto DELAY_1
    return
DELAY_1
    movlw 0xff
    movwf 0x2F
    decfsz 0x2E, 1
    goto DELAY_2
    goto DELAY
DELAY_2
    decfsz 0x2F, 1
    goto DELAY_2
    goto DELAY_1
    
;================ LCD (HD44780, 8-bit bus) =======================
 
LCD_DELAY
    movlw 0x02
    movwf 0x70
LCD_DELAY_1
    movlw 0x02
    movwf 0x71
    decf 0x70, 1
    btfsc STATUS,Z
    return
LCD_DELAY_2
    decf 0x71, 1
    btfsc STATUS,Z
    goto LCD_DELAY_1
    goto LCD_DELAY_2
 
INIT_LCD
    movlw b'00000000' ;RS = 0: command
    movwf PORTE
    
    movlw b'00111000' ;function set: 8-bit bus, 2 lines
    movwf PORTD
    call LCD_PULSE_ENABLE
;    
    movlw b'00001110' ;display on, cursor on
    movwf PORTD
    call LCD_PULSE_ENABLE
    return
 
NEXT_LINE
    movlw b'0000001' ;RS = 0: command
    movwf PORTE
;    
    movlw b'11000000' ;cursor to the start of line 2
    movwf PORTD
    call LCD_PULSE_ENABLE
; falls through to WRITE, which switches the LCD back to data
WRITE
    movlw b'00000101' ;RS = 1: data
    movwf PORTE
    return
    
LCD_PULSE_ENABLE
    btfss PORTE, 0
    incf PORTE, 1
    call LCD_DELAY
    movlw b'11111110'
    andwf PORTE, 1
    call LCD_DELAY
    return
    
MAKE_SHIFT
    movlw b'00000111' ;entry mode: increment and shift
    movwf PORTD
    movlw b'00000001'
    movwf PORTE
    call LCD_PULSE_ENABLE
    return
 
WRITE_A
    movlw b'01000001' ;A
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_B
    movlw b'01000010' ;B
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_C
    movlw b'01000011' ;C
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_D
    movlw b'01000100' ;D
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_E
    movlw b'01000101' ;E
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_F
    movlw b'01000110' ;F
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_G
    movlw b'01000111' ;G
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_H
    movlw b'01001000' ;H
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_I
    movlw b'01001001' ;I
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_J
    movlw b'01001010' ;J
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_K
    movlw b'01001011' ;K
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_L
    movlw b'01001100' ;L
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_M
    movlw b'01001101' ;M
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_N
    movlw b'01001110' ;N
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_O
    movlw b'01001111' ;O
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_P
    movlw b'01010000' ;P
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_R
    movlw b'01010010' ;R
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_S
    movlw b'01010011' ;S
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_T
    movlw b'01010100' ;T
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_U
    movlw b'01010101' ;U
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_W
    movlw b'01010111' ;W
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_Y
    movlw b'01011001' ;Y
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_Z
    movlw b'01011010' ;Z
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_ONE
    movlw b'00110001' ;1
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_TWO
    movlw b'00110010' ;2
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_WHITESPACE
    movlw b'00100000' ;space
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_DOT
    movlw b'00101110' ;.
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
WRITE_EXCLAMATION
    movlw b'00100001' ;!
    movwf PORTD
    call WRITE
    call LCD_PULSE_ENABLE
    return
CLEAR_LCD
    movlw b'00000001' ;clear display
    movwf PORTD
    movlw b'00000001' ;RS = 0: command
    movwf PORTE
    call LCD_PULSE_ENABLE
    movlw b'00000010' ;cursor home
    movwf PORTD
    movlw b'00000001' ;RS = 0: command
    movwf PORTE
    call LCD_PULSE_ENABLE
    return
SHOW_SELECT_COLUMN
    BTFSC 0x72, 0
    call SHOW_PLAYER_1
    BTFSC 0x72, 1
    call SHOW_PLAYER_2
    call NEXT_LINE
    call WRITE_S
    call WRITE_E
    call WRITE_L
    call WRITE_E
    call WRITE_C
    call WRITE_T
    call WRITE_WHITESPACE
    call WRITE_C
    call WRITE_O
    call WRITE_L
    call WRITE_U
    call WRITE_M
    call WRITE_N
    return
SHOW_SELECT_ROW
    BTFSC 0x72, 0
    call SHOW_PLAYER_1
    BTFSC 0x72, 1
    call SHOW_PLAYER_2
    call NEXT_LINE
    call WRITE_S
    call WRITE_E
    call WRITE_L
    call WRITE_E
    call WRITE_C
    call WRITE_T
    call WRITE_WHITESPACE
    call WRITE_R
    call WRITE_O
    call WRITE_W
    return
SHOW_HIT
    BTFSC 0x72, 0
    call SHOW_PLAYER_1
    BTFSC 0x72, 1
    call SHOW_PLAYER_2
    call NEXT_LINE
    call WRITE_H
    call WRITE_I
    call WRITE_T
    call WRITE_EXCLAMATION
    return
SHOW_MISS
    BTFSC 0x72, 0
    call SHOW_PLAYER_1
    BTFSC 0x72, 1
    call SHOW_PLAYER_2
    call NEXT_LINE
    call WRITE_M
    call WRITE_I
    call WRITE_S
    call WRITE_S
    return
SHOW_WIN
    BTFSC 0x72, 0
    call SHOW_PLAYER_1
    BTFSC 0x72, 1
    call SHOW_PLAYER_2
    call NEXT_LINE
    call WRITE_W
    call WRITE_I
    call WRITE_N
    call WRITE_S
    call WRITE_EXCLAMATION
    return
SHOW_PLAYER_1
    call CLEAR_LCD
    call WRITE_P
    call WRITE_L
    call WRITE_A
    call WRITE_Y
    call WRITE_E
    call WRITE_R
    call WRITE_WHITESPACE
    call WRITE_ONE
    return
SHOW_PLAYER_2
    call CLEAR_LCD
    call WRITE_P
    call WRITE_L
    call WRITE_A
    call WRITE_Y
    call WRITE_E
    call WRITE_R
    call WRITE_WHITESPACE
    call WRITE_TWO
    return
   end
