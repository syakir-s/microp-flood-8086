; Test for CHECK_BUTTON through TIMER_ISR (test only, not part of the main program)
; INT 40H plays the part of the timer. An OUT to PORT_SW_C plays the part of the button.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV AX, 0               ; put TIMER_ISR in the vector table, type 40H
    MOV ES, AX
    MOV BX, 100H
    MOV AX, OFFSET TIMER_ISR
    MOV ES:[BX], AX
    MOV AX, CS
    MOV ES:[BX+2], AX

    MOV SUBCOUNT, 0
    MOV OVRIDE, 0
    MOV BTN_CNT, 0
    MOV TB_REGS, 0

    MOV DX, OFFSET TB_M1
    CALL TB_TEXT
    MOV DX, PORT_SW_C
    MOV AL, 0EFH
    OUT DX, AL
    MOV AL, 0
    IN AL, DX
    CMP AL, 0EFH
    JNE TB_F1
    CALL TB_PASS
    JMP TB_E1
TB_F1:
    CALL TB_FAIL
TB_E1:

; ---------- test 2 ----------
    MOV TB_BTN, 0FFH
    MOV TB_N, 3
    CALL TB_RUN
    MOV DX, OFFSET TB_M2
    CALL TB_TEXT
    CMP OVRIDE, 0
    JNE TB_F2
    CALL TB_PASS
    JMP TB_E2
TB_F2:
    CALL TB_FAIL
TB_E2:

; ---------- test 3 ----------
    MOV TB_BTN, 0EFH
    MOV TB_N, 1
    CALL TB_RUN
    MOV TB_BTN, 0FFH
    MOV TB_N, 1
    CALL TB_RUN
    MOV TB_BTN, 0EFH
    MOV TB_N, 1
    CALL TB_RUN
    MOV TB_BTN, 0FFH
    MOV TB_N, 1
    CALL TB_RUN
    MOV DX, OFFSET TB_M3
    CALL TB_TEXT
    CMP OVRIDE, 0
    JNE TB_F3
    CALL TB_PASS
    JMP TB_E3
TB_F3:
    CALL TB_FAIL
TB_E3:

; ---------- test 4 ----------
    MOV TB_BTN, 0EFH
    MOV TB_N, 2
    CALL TB_RUN
    MOV DX, OFFSET TB_M4
    CALL TB_TEXT
    CMP OVRIDE, 1
    JNE TB_F4
    CALL TB_PASS
    JMP TB_E4
TB_F4:
    CALL TB_FAIL
TB_E4:

; ---------- test 5 ----------
    MOV TB_BTN, 0EFH
    MOV TB_N, 6
    CALL TB_RUN
    MOV DX, OFFSET TB_M5
    CALL TB_TEXT
    CMP OVRIDE, 1
    JNE TB_F5
    CALL TB_PASS
    JMP TB_E5
TB_F5:
    CALL TB_FAIL
TB_E5:

; ---------- test 6 ----------
    MOV TB_BTN, 0FFH
    MOV TB_N, 2
    CALL TB_RUN
    MOV DX, OFFSET TB_M6
    CALL TB_TEXT
    CMP OVRIDE, 1
    JNE TB_F6
    CALL TB_PASS
    JMP TB_E6
TB_F6:
    CALL TB_FAIL
TB_E6:

; ---------- test 7 ----------
    MOV TB_BTN, 0EFH
    MOV TB_N, 2
    CALL TB_RUN
    MOV DX, OFFSET TB_M7
    CALL TB_TEXT
    CMP OVRIDE, 0
    JNE TB_F7
    CALL TB_PASS
    JMP TB_E7
TB_F7:
    CALL TB_FAIL
TB_E7:

; ---------- test 8: registers ----------
    MOV DX, OFFSET TB_M8
    CALL TB_TEXT
    CMP TB_REGS, 0
    JNE TB_F8
    CALL TB_PASS
    HLT
TB_F8:
    CALL TB_FAIL
    HLT

; ---------- set the button, then TB_N timer interrupts ----------
TB_RUN PROC
    MOV DX, PORT_SW_C
    MOV AL, TB_BTN
    OUT DX, AL
TB_RUN_1:
    MOV AX, 1111H
    MOV DX, 4444H
    INT 40H
    CMP AX, 1111H
    JNE TB_CHANGED
    CMP DX, 4444H
    JNE TB_CHANGED
    JMP TB_RUN_2
TB_CHANGED:
    MOV TB_REGS, 1
TB_RUN_2:
    DEC TB_N
    JNZ TB_RUN_1
    RET
TB_RUN ENDP

SENSOR_CHECK PROC           ; stub
    RET
SENSOR_CHECK ENDP

TB_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TB_TEXT ENDP

TB_PASS PROC
    MOV DX, OFFSET TB_OK
    CALL TB_TEXT
    RET
TB_PASS ENDP

TB_FAIL PROC
    MOV DX, OFFSET TB_NG
    CALL TB_TEXT
    RET
TB_FAIL ENDP

INCLUDE "..\check_button.asm"
INCLUDE "..\timer_isr.asm"
INCLUDE "..\calc_rate_eta.asm"
INCLUDE "..\vars.inc"

TB_BTN  DB 0
TB_N    DB 0
TB_REGS DB 0
TB_M1 DB "1 port reads back (emulator)   : $"
TB_M2 DB "2 not pressed, OVRIDE stays 0  : $"
TB_M3 DB "3 bounce, one reading ignored  : $"
TB_M4 DB "4 pressed, OVRIDE becomes 1    : $"
TB_M5 DB "5 held down, stays 1           : $"
TB_M6 DB "6 released, stays 1            : $"
TB_M7 DB "7 pressed again, back to 0     : $"
TB_M8 DB "8 registers unchanged          : $"
TB_OK DB "PASS", 13, 10, "$"
TB_NG DB "FAIL", 13, 10, "$"
