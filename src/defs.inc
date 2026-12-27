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




