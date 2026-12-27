; Test for TIMER_ISR (test only, not part of the main program)
; INT 40H plays the part of the timer. Needs PRESCALE EQU 3 and SUBCOUNT DB 0.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV AX, 0               ; put TIMER_ISR in the vector table, type 40H
    MOV ES, AX
    MOV BX, 100H            ; 40H x 4
    MOV AX, OFFSET TIMER_ISR
    MOV ES:[BX], AX
    MOV AX, CS
    MOV ES:[BX+2], AX

    MOV SUBCOUNT, 0
    MOV TICK, 0
    MOV U_PREV, 70
    MOV TT_CALLS, 0
    MOV TT_REGS, 0
    MOV TT_NEW_U, 80
    MOV TT_NEW_F, 0
    MOV TT_SP, SP

; ---------- test 1: 1 interrupt : counts only, no reading ----------
    CALL TT_INT
    MOV DX, OFFSET TT_M1
    CALL TT_TEXT
    CMP SUBCOUNT, 1
    JNE TT_F1
    CMP TICK, 0
    JNE TT_F1
    CMP TT_CALLS, 0
    JNE TT_F1
    CMP U_PREV, 70
    JNE TT_F1
    CALL TT_PASS
    JMP TT_E1
TT_F1:
    CALL TT_FAIL
TT_E1:

; ---------- test 2: 3 interrupts: one reading, TICK = 1 ----------
    CALL TT_INT
    CALL TT_INT
    MOV DX, OFFSET TT_M2
    CALL TT_TEXT
    CMP SUBCOUNT, 0
    JNE TT_F2
    CMP TICK, 1
    JNE TT_F2
    CMP TT_CALLS, 1
    JNE TT_F2
    CMP U_PREV, 80
    JNE TT_F2
    CMP BYTE PTR R, 10
    JNE TT_F2
    CMP ETA, 7
    JNE TT_F2
    CMP PEAK, 110
    JNE TT_F2
    CALL TT_PASS
    JMP TT_E2
TT_F2:
    CALL TT_FAIL
TT_E2:

    MOV TICK, 0
    MOV TT_NEW_U, 90        ; U_PREV must not become 90
    MOV TT_NEW_F, 1

; ---------- test 3: sensor fault: ETA = MAX, R kept ----------
    CALL TT_INT
    CALL TT_INT
    CALL TT_INT
    MOV DX, OFFSET TT_M3
    CALL TT_TEXT
    CMP TICK, 1
    JNE TT_F3
    CMP TT_CALLS, 2
    JNE TT_F3
    CMP ETA, MAX
    JNE TT_F3
    CMP BYTE PTR R, 10
    JNE TT_F3
    CMP U_PREV, 80
    JNE TT_F3
    CALL TT_PASS
    JMP TT_E3
TT_F3:
    CALL TT_FAIL
TT_E3:

; ---------- test 4: registers and stack ----------
    MOV DX, OFFSET TT_M4
    CALL TT_TEXT
    CMP TT_REGS, 0
    JNE TT_F4
    CMP TT_SP, SP
    JNE TT_F4
    CALL TT_PASS
    JMP TT_E4
TT_F4:
    CALL TT_FAIL
TT_E4:
    HLT

; ---------- one timer interrupt, then check the registers ----------
TT_INT PROC
    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV DI, 6666H
    INT 40H
    CMP AX, 1111H
    JNE TT_CHANGED
    CMP BX, 2222H
    JNE TT_CHANGED
    CMP CX, 3333H
    JNE TT_CHANGED
    CMP DX, 4444H
    JNE TT_CHANGED
    CMP SI, 5555H
    JNE TT_CHANGED
    CMP DI, 6666H
    JNE TT_CHANGED
    RET
TT_CHANGED:
    MOV TT_REGS, 1
    RET
TT_INT ENDP

; ---------- stub: pretends to read the two sensors ----------
SENSOR_CHECK PROC
    PUSH AX
    INC TT_CALLS
    MOV AL, TT_NEW_U
    MOV U, AL
    MOV D, 40
    MOV AL, TT_NEW_F
    MOV FAULT_U, AL
    MOV FAULT_D, 0
    POP AX
    RET
SENSOR_CHECK ENDP

TT_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TT_TEXT ENDP

TT_PASS PROC
    MOV DX, OFFSET TT_OK
    CALL TT_TEXT
    RET
TT_PASS ENDP

TT_FAIL PROC
    MOV DX, OFFSET TT_NG
    CALL TT_TEXT
    RET
TT_FAIL ENDP

INCLUDE "..\check_button.asm"
INCLUDE "..\timer_isr.asm"
INCLUDE "..\calc_rate_eta.asm"
INCLUDE "..\vars.inc"

TT_CALLS DB 0
TT_REGS  DB 0
TT_NEW_U DB 80
TT_NEW_F DB 0
TT_SP    DW 0
TT_M1    DB "1 one interrupt, no reading yet : $"
TT_M2    DB "2 third interrupt, new sample   : $"
TT_M3    DB "3 upstream fault, ETA = MAX     : $"
TT_M4    DB "4 registers and stack unchanged : $"
TT_OK    DB "PASS", 13, 10, "$"
TT_NG    DB "FAIL", 13, 10, "$"
