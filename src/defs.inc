TH_PRECLOSE     EQU 100     ; TODO measure (ADC counts)
TH_GATE_SAFE    EQU 180
TH_PRECLOSE_D   EQU 100     ; TODE measure
T_TRAVEL        EQU 5       ; TODO measure (seconds upstream -> gate)
SCALE           EQU 1
MAX             EQU 0FFH    ; ETA "not coming"
TH_LEVEL_MAX    EQU 0FFH    ; PEAK cap
ST_NORMAL       EQU 0
ST_WATCH        EQU 1
ST_PRECLOSE     EQU 2
ST_GATE_CLOSED  EQU 3
ST_OVERFLOW     EQU 4
ST_GATE_PROTECT EQU 5
ST_RECOVERY     EQU 6
ST_FAULT_LOCAL  EQU 7
ST_FAIL_SAFE    EQU 8
ST_OVRIDE       EQU 9
GATE_OPEN       EQU 0
GATE_CLOSED     EQU 1
GATE_PARTIAL    EQU 2
H_BAND          EQU 10 
RECOVERY_COUNT  EQU 5
FLOODGATE       EQU 0 
DIVGATE         EQU 1 
TH_WATCH        EQU 70
T_CLOSE         EQU 10
T_MARGIN        EQU 5
PRESCALE        EQU 3
OCW1            EQU 0FEH
OCW2            EQU 20H
ICW1            EQU 13H 
ICW2            EQU 40H
ICW4            EQU 01H 
PORT_PIC_CMD    EQU 0FFF4H 
PORT_PIC_DATA   EQU 0FFF6H
PORT_TMR_C1     EQU 0FFFBH
PORT_TMR_CW     EQU 0FFFFH
TMR_CW          EQU 74H     ; counter 1, LSB+MSB, mode 2, binary
COUNT           EQU 20000   ; TODO trainer clock
TIMER_VEC       EQU 100H    ; TODO type 40H x 4
PORT_SW_C       EQU 0FFE5H   ; 8255 #2 Port C
BTN_MASK        EQU 10H      ; PC4, 0 = pressed
BTN_HOLD        EQU 2        ; readings in a row
KEY_OPEN        EQU 0AH     ; TODO real code from Miy
KEY_CLOSE       EQU 0CH     ; TODO real code from Miy
UART_MODE       EQU 4EH
UART_CMD_INIT   EQU 37H 

; ===== Role 3: ADC (Sakinah) =====
PORT_ADC_A     EQU 0FFE0H
PORT_ADC_C     EQU 0FFE5H   ; INTR on 8255 #2 Port C
PORT_ADC_CW    EQU 0FFE6H


CS1_LOW        EQU 00H      ; PC0
CS1_HIGH       EQU 01H
CS2_LOW        EQU 02H      ; PC1
CS2_HIGH       EQU 03H
WR_LOW         EQU 04H      ; PC2
WR_HIGH        EQU 05H

INTR1_MASK     EQU 20H      ; PC5
INTR2_MASK     EQU 40H      ; PC6

ADC_TIMEOUT    EQU 250      ; TODO test on trainer
MAX_JUMP       EQU 30       ; TODO measure

; ===== Role 3: 8251 =====
PORT_UART_DATA EQU 0FFF0H
PORT_UART_CMD  EQU 0FFF2H
TX_TIMEOUT     EQU 1000

; ===== Role 2: 8255 (Faris) =====
PPI1_MODE      EQU 90H
PPI2_MODE      EQU 89H
PORT_PPI2_CW   EQU 0FFE7H
PORT_PPI1_C    EQU 0FFE4H
PPI1_C_INIT    EQU 07H
PORT_MOTOR     EQU 0FFE1H
MOTOR_INIT     EQU 00H
PORT_LED       EQU 0FFE3H
LED_INIT       EQU 01H

; ===== Role 5: 8279 (Miy) =====
PORT_KD_DATA    EQU 0FFE9H
PORT_KD_CMD     EQU 0FFEBH
CLR_8279        EQU 0D1H    ; TODO 0DDH if all segments light up
CLR_TIMEOUT     EQU 1000    ; TODO test on trainer
RD_KEY_CMD      EQU 40H     ; read key memory
DLY_15MS        EQU 7000    ; about 17 ms at 8 MHz
DLY_5MS         EQU 2500    ; about 6 ms
DLY_2MS         EQU 1000    ; about 2.5 ms

; ===== Role 5: LCD =====
PORT_LCD_DATA   EQU 0FFE2H  ; 8255 #1 Port B
PORT_LCD_CTRL   EQU 0FFE6H  ; sets one Port C bit at a time
LCD_RS_LOW      EQU 08H     ; PC4 = 0, command
LCD_RS_HIGH     EQU 09H     ; PC4 = 1, character
LCD_E_LOW       EQU 0AH     ; PC5 = 0
LCD_E_HIGH      EQU 0BH     ; PC5 = 1
DLY_50US        EQU 40      ; about 100 us at 8 MHz

; ADD FARIS DEFS (3:04 PM , 27 DEC 2026)

; ===== Role 2: LEDs and siren (Faris) =====
SIREN_MASK   EQU 08H    ; PB3
LED_UP_OK    EQU 10H    ; PB4
LED_GATE_OK  EQU 20H    ; PB5

WR_DISP_CMD EQU 90H    ; 8279: write display from digit 0




; ===== Role 2: gate motors (Faris) =====
PORT_SWITCH     EQU 0FFE5H  ; limit switches, 8255 #2 Port C
FLOOD_MASK      EQU 0FH
DIV_MASK        EQU 0F0H
FLOOD_CLOSE_SW  EQU 01H     ; PC0, 0 = pressed
FLOOD_OPEN_SW   EQU 02H     ; PC1
DIV_CLOSE_SW    EQU 04H     ; PC2
DIV_OPEN_SW     EQU 08H     ; PC3
MAX_STEPS       EQU 20      ; TODO measure
PARTIAL_STEPS   EQU 5       ; TODO measure
STEP_DELAY      EQU 100     ; TODO tune on trainer
