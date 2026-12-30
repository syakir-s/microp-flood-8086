; Test for SET_OUTPUTS (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; EMU8086 remembers the last value sent to a port, so the test reads FFE3H back.
; LEDs: PB0 green, PB1 yellow, PB2 red, PB3 siren, PB4 upstream OK, PB5 gate OK
INCLUDE "..\defs.inc"

ORG 100H

START:

; ---------- test 1: LEDs and siren in all 10 states ----------
    MOV SI, 0
TO_L1:
    MOV AX, SI
    MOV STATE, AL
    MOV BEEP, 0
    CALL TO_CALL
    CMP AL, TO_EXP[SI]
    JNE TO_BAD1
    INC SI
    CMP SI, 10
    JB TO_L1
    MOV DX, OFFSET TO_M1
    CALL TO_TEXT
    CALL TO_PASS
    JMP TO_E1
TO_BAD1:
    MOV DX, OFFSET TO_M1
    CALL TO_TEXT
    CALL TO_FAIL
    MOV DX, OFFSET TO_BADS   ; show which state is wrong
    CALL TO_TEXT
    MOV DX, SI
    ADD DL, '0'
    MOV AH, 2
    INT 21H
    MOV DX, OFFSET TO_NL
    CALL TO_TEXT
TO_E1:

; ---------- test 2: Pre-close siren goes on, off, on ----------
    MOV DX, OFFSET TO_M2
    CALL TO_TEXT
    MOV STATE, ST_PRECLOSE
    MOV BEEP, 0
    CALL TO_CALL
    CMP AL, 03AH
    JNE TO_F2
    CALL TO_CALL
    CMP AL, 032H
    JNE TO_F2
    CALL TO_CALL
    CMP AL, 03AH
    JNE TO_F2
    CALL TO_PASS
    JMP TO_E2
TO_F2:
    CALL TO_FAIL
TO_E2:

; ---------- test 3: BEEP goes back to 0 after Pre-close ----------
    MOV DX, OFFSET TO_M3
    CALL TO_TEXT
    MOV STATE, ST_PRECLOSE
    MOV BEEP, 0
    CALL TO_CALL
    CMP AL, 03AH
    JNE TO_F3
    MOV STATE, ST_NORMAL
    CALL TO_CALL
    CMP AL, 031H
    JNE TO_F3
    CMP BEEP, 0
    JNE TO_F3
    CALL TO_PASS
    JMP TO_E3
TO_F3:
    CALL TO_FAIL
TO_E3:

; ---------- test 4: sensor LEDs go off on a fault ----------
    MOV DX, OFFSET TO_M4
    CALL TO_TEXT
    MOV STATE, ST_NORMAL
    MOV FAULT_U, 1
    MOV FAULT_D, 0
    CALL TO_CALL
    CMP AL, 021H
    JNE TO_F4
    MOV FAULT_U, 0
    MOV FAULT_D, 1
    CALL TO_CALL
    CMP AL, 011H
    JNE TO_F4
    MOV FAULT_D, 0
    CALL TO_CALL
    CMP AL, 031H
    JNE TO_F4
    CALL TO_PASS
    JMP TO_E4
TO_F4:
    CALL TO_FAIL
TO_E4:

; ---------- test 5: a STATE above 9 is shown as Fail-safe ----------
    MOV DX, OFFSET TO_M5
    CALL TO_TEXT
    MOV STATE, 12
    CALL TO_CALL
    CMP AL, 03CH
    JNE TO_F5
    CALL TO_PASS
    JMP TO_E5
TO_F5:
    CALL TO_FAIL
TO_E5:

; ---------- test 6: other 8255 ports not touched ----------
    MOV STATE, ST_WATCH
    MOV AL, 55H
    MOV DX, 0FFE1H
    OUT DX, AL
    MOV AL, 66H
    MOV DX, 0FFE4H
    OUT DX, AL
    CALL TO_CALL
    MOV DX, OFFSET TO_M6
    CALL TO_TEXT
    MOV DX, 0FFE1H
    IN AL, DX
    CMP AL, 55H
    JNE TO_F6
    MOV DX, 0FFE4H
    IN AL, DX
    CMP AL, 66H
    JNE TO_F6
    CALL TO_PASS
    JMP TO_E6
TO_F6:
    CALL TO_FAIL
TO_E6:

; ---------- test 7: registers, stack and STATE ----------
    MOV STATE, ST_OVERFLOW
    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV TO_SP, SP
    CALL SET_OUTPUTS
    MOV TO_AX, AX
    MOV TO_BX, BX
    MOV TO_CX, CX
    MOV TO_DX, DX
    MOV TO_SP2, SP
    MOV DX, OFFSET TO_M7
    CALL TO_TEXT
    CMP TO_AX, 1111H
    JNE TO_F7
    CMP TO_BX, 2222H
    JNE TO_F7
    CMP TO_CX, 3333H
    JNE TO_F7
    CMP TO_DX, 4444H
    JNE TO_F7
    CMP STATE, ST_OVERFLOW
    JNE TO_F7
    MOV AX, TO_SP
    CMP AX, TO_SP2
    JNE TO_F7
    CALL TO_PASS
    JMP TO_E7
TO_F7:
    CALL TO_FAIL
TO_E7:
    HLT

TO_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TO_TEXT ENDP

TO_PASS PROC
    MOV DX, OFFSET TO_OK
    CALL TO_TEXT
    RET
TO_PASS ENDP

TO_FAIL PROC
    MOV DX, OFFSET TO_NG
    CALL TO_TEXT
    RET
TO_FAIL ENDP

TO_CALL PROC                ; call the routine, give back the LED port in AL
    CALL SET_OUTPUTS
    MOV DX, 0FFE3H
    IN AL, DX
    RET
TO_CALL ENDP

INCLUDE "..\set_outputs.asm"

INCLUDE "..\vars.inc"

TO_EXP DB 31H, 32H, 3AH, 3CH, 3CH, 3CH, 32H, 32H, 3CH, 32H   ; states 0-9
TO_AX  DW 0
TO_BX  DW 0
TO_CX  DW 0
TO_DX  DW 0
TO_SP  DW 0
TO_SP2 DW 0
TO_M1  DB "1 LEDs and siren, 10 states   : $"
TO_M2  DB "2 Pre-close siren on/off/on   : $"
TO_M3  DB "3 BEEP back to 0 afterwards   : $"
TO_M4  DB "4 sensor LEDs off on a fault  : $"
TO_M5  DB "5 bad STATE shows Fail-safe   : $"
TO_M6  DB "6 other ports not touched     : $"
TO_M7  DB "7 registers, stack, STATE     : $"
TO_BADS DB "  first wrong state: $"
TO_OK  DB "PASS", 13, 10, "$"
TO_NG  DB "FAIL"
TO_NL  DB 13, 10, "$"
