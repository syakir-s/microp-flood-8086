; Test for STARTUP (test only, not part of the main program)
; Put this file in src\tests and startup.asm in src.
; The 6 init routines and MAIN_LOOP here are stand-ins: they only record
; the order of the calls and check what STARTUP left behind.
; If nothing prints after "running STARTUP", it never reached MAIN_LOOP.
INCLUDE "..\defs.inc"

ORG 100H

    JMP TS_BEGIN

INCLUDE "..\startup.asm"

TS_BEGIN:
    MOV DX, OFFSET TS_M0
    CALL TS_TEXT
    MOV STATE, 77H
    MOV STATE_PREV, 77H
    MOV TICK, 77H
    MOV FAULT_U, 77H
    MOV FAULT_D, 77H
    MOV GATE_JAM, 77H
    MOV OVRIDE, 77H
    MOV SUBCOUNT, 77H
    MOV BTN_CNT, 77H
    MOV REC_CNT, 77H
    MOV LINK_LOST, 77H
    STI
    JMP START

MAIN_LOOP:                  ; STARTUP ends here
    PUSHF
    POP CX                  ; flags
    MOV BX, DS
    MOV AX, CS
    MOV DS, AX              ; so the test can reach its own data
    MOV TS_FL, CX
    MOV TS_DS, BX
    MOV TS_ES, ES
    MOV TS_SS, SS
    MOV TS_SP, SP

; ---------- test 1: DS and ES are the same as CS ----------
    MOV DX, OFFSET TS_M1
    CALL TS_TEXT
    MOV AX, CS
    CMP TS_DS, AX
    JNE TS_F1
    CMP TS_ES, AX
    JNE TS_F1
    CALL TS_PASS
    JMP TS_E1
TS_F1:
    CALL TS_FAIL
TS_E1:

; ---------- test 2: stack is even and above the vector table ----------
    MOV DX, OFFSET TS_M2
    CALL TS_TEXT
    TEST TS_SP, 1
    JNZ TS_F2
    MOV AX, TS_SP
    SHR AX, 1
    SHR AX, 1
    SHR AX, 1
    SHR AX, 1
    ADD AX, TS_SS
    CMP AX, 0050H
    JB TS_F2
    CALL TS_PASS
    JMP TS_E2
TS_F2:
    CALL TS_FAIL
TS_E2:

; ---------- test 3: STATE = ST_NORMAL, STATE_PREV = 0FFH ----------
    MOV DX, OFFSET TS_M3
    CALL TS_TEXT
    CMP STATE, ST_NORMAL
    JNE TS_F3
    CMP STATE_PREV, 0FFH
    JNE TS_F3
    CALL TS_PASS
    JMP TS_E3
TS_F3:
    CALL TS_FAIL
TS_E3:

; ---------- test 4: the other variables are 0 ----------
    MOV DX, OFFSET TS_M4
    CALL TS_TEXT
    CMP TICK, 0
    JNE TS_F4
    CMP FAULT_U, 0
    JNE TS_F4
    CMP FAULT_D, 0
    JNE TS_F4
    CMP GATE_JAM, 0
    JNE TS_F4
    CMP OVRIDE, 0
    JNE TS_F4
    CMP SUBCOUNT, 0
    JNE TS_F4
    CMP BTN_CNT, 0
    JNE TS_F4
    CMP REC_CNT, 0
    JNE TS_F4
    CMP LINK_LOST, 0
    JNE TS_F4
    CALL TS_PASS
    JMP TS_E4
TS_F4:
    CALL TS_FAIL
TS_E4:

; ---------- test 5: the 6 init routines were called in the right order ----------
    MOV DX, OFFSET TS_M5
    CALL TS_TEXT
    CMP TS_N, 6
    JNE TS_F5
    MOV BX, 0
TS_L5:
    MOV AL, TS_ORD[BX]
    MOV AH, BL
    ADD AH, '1'
    CMP AL, AH
    JNE TS_F5
    INC BX
    CMP BX, 6
    JB TS_L5
    CALL TS_PASS
    JMP TS_E5
TS_F5:
    CALL TS_FAIL
TS_E5:

; ---------- test 6: interrupts off during setup, on at the end ----------
    MOV DX, OFFSET TS_M6
    CALL TS_TEXT
    CMP TS_IF, 0
    JNE TS_F6
    TEST TS_FL, 0200H
    JZ TS_F6
    CALL TS_PASS
    JMP TS_E6
TS_F6:
    CALL TS_FAIL
TS_E6:
    HLT

TS_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TS_TEXT ENDP

TS_PASS PROC
    MOV DX, OFFSET TS_OK
    CALL TS_TEXT
    RET
TS_PASS ENDP

TS_FAIL PROC
    MOV DX, OFFSET TS_NG
    CALL TS_TEXT
    RET
TS_FAIL ENDP

; ---------- stand-in routines ----------
INIT_8255 PROC
    MOV AL, '1'
    CALL TS_REC
    RET
INIT_8255 ENDP

INIT_8251 PROC
    MOV AL, '2'
    CALL TS_REC
    RET
INIT_8251 ENDP

LCD_INIT PROC
    MOV AL, '3'
    CALL TS_REC
    RET
LCD_INIT ENDP

INIT_8279 PROC
    MOV AL, '4'
    CALL TS_REC
    RET
INIT_8279 ENDP

INIT_TIMER_PIC PROC
    MOV AL, '5'
    CALL TS_REC
    RET
INIT_TIMER_PIC ENDP

GATE_HOME PROC
    MOV AL, '6'
    CALL TS_REC
    RET
GATE_HOME ENDP

TS_REC PROC                 ; store the number in AL, note if interrupts are on
    PUSHF
    POP CX
    MOV BX, CS
    PUSH DS
    MOV DS, BX
    TEST CX, 0200H
    JZ TS_R1
    MOV TS_IF, 1
TS_R1:
    MOV BX, TS_N
    CMP BX, 6
    JAE TS_R2
    MOV TS_ORD[BX], AL
TS_R2:
    INC TS_N
    POP DS
    RET
TS_REC ENDP

INCLUDE "..\vars.inc"

TS_ORD DB 6 DUP(0)
TS_N   DW 0
TS_IF  DB 0
TS_FL  DW 0
TS_DS  DW 0
TS_ES  DW 0
TS_SS  DW 0
TS_SP  DW 0
TS_M0  DB "running STARTUP", 13, 10, "$"
TS_M1  DB "1 DS and ES same as CS        : $"
TS_M2  DB "2 stack even, not in vectors  : $"
TS_M3  DB "3 STATE and STATE_PREV set    : $"
TS_M4  DB "4 other variables cleared     : $"
TS_M5  DB "5 init routines in order      : $"
TS_M6  DB "6 interrupts off, then on     : $"
TS_OK  DB "PASS", 13, 10, "$"
TS_NG  DB "FAIL", 13, 10, "$"
