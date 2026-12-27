; Test for INIT_TIMER_PIC (test only, not part of the main program)
; EMU8086 has no 8253 or 8259, so the OUT values must be checked by eye.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV AX, 0               ; empty the vector first
    MOV ES, AX
    MOV BX, TIMER_VEC
    MOV ES:[BX], AX
    MOV ES:[BX+2], AX
    MOV U_PREV, 0
    MOV TX_AL, 0
    MOV TX_CF, 0
    MOV TICK, 1
    MOV SUBCOUNT, 2
    MOV OVRIDE, 1

    MOV AX, 1111H
    MOV BX, 2222H
    MOV DX, 4444H
    MOV ES, AX
    MOV TX_SP, SP
    CALL INIT_TIMER_PIC
    MOV TX_AX, AX
    MOV TX_BX, BX
    MOV TX_DX, DX
    MOV AX, ES
    MOV TX_ES, AX
    MOV TX_SP2, SP

; ---------- test 1: vector table ----------
    MOV DX, OFFSET TV_M1
    CALL TV_TEXT
    MOV AX, 0
    MOV ES, AX
    MOV BX, TIMER_VEC
    MOV AX, OFFSET TIMER_ISR
    CMP ES:[BX], AX
    JNE TV_F1
    MOV AX, CS
    CMP ES:[BX+2], AX
    JNE TV_F1
    CALL TV_PASS
    JMP TV_E1
TV_F1:
    CALL TV_FAIL
TV_E1:

; ---------- test 2: first reading ----------
    MOV DX, OFFSET TV_M2
    CALL TV_TEXT
    CMP TX_AL, 1
    JNE TV_F2
    CMP U_PREV, 66
    JNE TV_F2
    CALL TV_PASS
    JMP TV_E2
TV_F2:
    CALL TV_FAIL
TV_E2:

; ---------- test 3: variables cleared ----------
    MOV DX, OFFSET TV_M3
    CALL TV_TEXT
    CMP TICK, 0
    JNE TV_F3
    CMP SUBCOUNT, 0
    JNE TV_F3
    CMP OVRIDE, 0
    JNE TV_F3
    CALL TV_PASS
    JMP TV_E3
TV_F3:
    CALL TV_FAIL
TV_E3:

; ---------- test 4: registers and stack ----------
    MOV DX, OFFSET TV_M4
    CALL TV_TEXT
    MOV AX, TX_SP2
    CMP TX_AX, 1111H
    JNE TV_F4
    CMP TX_BX, 2222H
    JNE TV_F4
    CMP TX_DX, 4444H
    JNE TV_F4
    CMP TX_ES, 1111H
    JNE TV_F4
    CMP TX_SP, AX
    JNE TV_F4
    CALL TV_PASS
    JMP TV_E4
TV_F4:
    CALL TV_FAIL
TV_E4:

; ---------- test 5: sensor timeout, U_PREV must stay ----------
    MOV U_PREV, 55
    MOV TX_CF, 1
    CALL INIT_TIMER_PIC
    MOV DX, OFFSET TV_M5
    CALL TV_TEXT
    CMP U_PREV, 55
    JNE TV_F5
    CALL TV_PASS
    JMP TV_E5
TV_F5:
    CALL TV_FAIL
TV_E5:
    HLT

; ---------- stub: pretends to read the sensor ----------
READ_ADC PROC
    MOV TX_AL, AL
    MOV AL, 66
    CMP TX_CF, 1
    JE TX_LATE
    CLC
    RET
TX_LATE:
    STC
    RET
READ_ADC ENDP

SENSOR_CHECK PROC
    RET
SENSOR_CHECK ENDP

TV_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TV_TEXT ENDP

TV_PASS PROC
    MOV DX, OFFSET TV_OK
    CALL TV_TEXT
    RET
TV_PASS ENDP

TV_FAIL PROC
    MOV DX, OFFSET TV_NG
    CALL TV_TEXT
    RET
TV_FAIL ENDP

INCLUDE "..\init_timer_pic.asm"
INCLUDE "..\check_button.asm"
INCLUDE "..\timer_isr.asm"
INCLUDE "..\calc_rate_eta.asm"
INCLUDE "..\vars.inc"

TX_AL  DB 0
TX_CF  DB 0
TX_AX  DW 0
TX_BX  DW 0
TX_DX  DW 0
TX_ES  DW 0
TX_SP  DW 0
TX_SP2 DW 0
TV_M1  DB "1 vector points to TIMER_ISR  : $"
TV_M2  DB "2 first reading in U_PREV     : $"
TV_M3  DB "3 TICK, SUBCOUNT, OVRIDE = 0  : $"
TV_M4  DB "4 registers and stack same    : $"
TV_M5  DB "5 sensor timeout, U_PREV kept : $"
TV_OK  DB "PASS", 13, 10, "$"
TV_NG  DB "FAIL", 13, 10, "$"
