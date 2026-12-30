; Test for INIT_8251 (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; EMU8086 has no 8251 (serial), but it remembers the last value sent to a port,
; so the test reads the ports back after the CALL.
; If nothing prints after "calling INIT_8251", the routine did not come back.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV AL, 0AAH            ; put markers in the ports first
    MOV DX, 0FFF2H
    OUT DX, AL
    MOV AL, 55H
    MOV DX, 0FFF3H
    OUT DX, AL
    MOV AL, 66H
    MOV DX, 0FFF0H
    OUT DX, AL

    MOV DX, OFFSET TU_M0
    CALL TU_TEXT

    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV TU_SP, SP
    CALL INIT_8251
    MOV TU_AX, AX
    MOV TU_BX, BX
    MOV TU_CX, CX
    MOV TU_DX, DX
    MOV TU_SP2, SP

; ---------- test 1: last value sent to FFF2H is the command word ----------
    MOV DX, 0FFF2H
    IN AL, DX
    MOV TU_VAL, AL
    MOV DX, OFFSET TU_M1
    CALL TU_TEXT
    CMP TU_VAL, 37H
    JNE TU_F1
    CALL TU_PASS
    JMP TU_E1
TU_F1:
    CALL TU_FAIL
TU_E1:

; ---------- test 2: FFF3H not touched (byte OUT, not word OUT) ----------
    MOV DX, 0FFF3H
    IN AL, DX
    MOV TU_VAL, AL
    MOV DX, OFFSET TU_M2
    CALL TU_TEXT
    CMP TU_VAL, 55H
    JNE TU_F2
    CALL TU_PASS
    JMP TU_E2
TU_F2:
    CALL TU_FAIL
TU_E2:

; ---------- test 3: data port FFF0H not touched ----------
    MOV DX, 0FFF0H
    IN AL, DX
    MOV TU_VAL, AL
    MOV DX, OFFSET TU_M3
    CALL TU_TEXT
    CMP TU_VAL, 66H
    JNE TU_F3
    CALL TU_PASS
    JMP TU_E3
TU_F3:
    CALL TU_FAIL
TU_E3:

; ---------- test 4: registers and stack ----------
    MOV DX, OFFSET TU_M4
    CALL TU_TEXT
    CMP TU_AX, 1111H
    JNE TU_F4
    CMP TU_BX, 2222H
    JNE TU_F4
    CMP TU_CX, 3333H
    JNE TU_F4
    CMP TU_DX, 4444H
    JNE TU_F4
    MOV AX, TU_SP
    CMP AX, TU_SP2
    JNE TU_F4
    CALL TU_PASS
    JMP TU_E4
TU_F4:
    CALL TU_FAIL
TU_E4:
    HLT

TU_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TU_TEXT ENDP

TU_PASS PROC
    MOV DX, OFFSET TU_OK
    CALL TU_TEXT
    RET
TU_PASS ENDP

TU_FAIL PROC
    MOV DX, OFFSET TU_NG
    CALL TU_TEXT
    RET
TU_FAIL ENDP

INCLUDE "..\init_8251.asm"
INCLUDE "..\vars.inc"

TU_VAL DB 0
TU_AX  DW 0
TU_BX  DW 0
TU_CX  DW 0
TU_DX  DW 0
TU_SP  DW 0
TU_SP2 DW 0
TU_M0  DB "calling INIT_8251", 13, 10, "$"
TU_M1  DB "1 last word to FFF2H is 37H   : $"
TU_M2  DB "2 FFF3H not touched (AL only) : $"
TU_M3  DB "3 data port FFF0H not touched : $"
TU_M4  DB "4 registers and stack same    : $"
TU_OK  DB "PASS", 13, 10, "$"
TU_NG  DB "FAIL", 13, 10, "$"
