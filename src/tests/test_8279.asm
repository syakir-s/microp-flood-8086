; Test for INIT_8279 (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; EMU8086 has no 8279. Reading FFEBH gives back the last value sent (D1H),
; so bit 7 stays 1 and the chip looks busy forever. The routine must wait
; for the whole timeout and then come back by itself.
; So a wait before the results is CORRECT. If the results show at once,
; the bit 7 check is probably backwards.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV AL, 0AAH            ; put markers in the ports first
    MOV DX, 0FFEBH
    OUT DX, AL
    MOV AL, 55H
    MOV DX, 0FFECH
    OUT DX, AL
    MOV AL, 66H
    MOV DX, 0FFE9H
    OUT DX, AL

    MOV DX, OFFSET TK_M0
    CALL TK_TEXT

    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV TK_SP, SP
    CALL INIT_8279
    MOV TK_AX, AX
    MOV TK_BX, BX
    MOV TK_CX, CX
    MOV TK_DX, DX
    MOV TK_SP2, SP

; ---------- test 1: the clear command was sent ----------
    MOV DX, OFFSET TK_M1
    CALL TK_TEXT
    MOV DX, 0FFEBH
    IN AL, DX
    CMP AL, 0D1H
    JNE TK_F1
    CALL TK_PASS
    JMP TK_E1
TK_F1:
    CALL TK_FAIL
TK_E1:

; ---------- test 2: data port and FFECH not touched (OUT uses AL) ----------
    MOV DX, OFFSET TK_M2
    CALL TK_TEXT
    MOV DX, 0FFE9H
    IN AL, DX
    CMP AL, 66H
    JNE TK_F2
    MOV DX, 0FFECH
    IN AL, DX
    CMP AL, 55H
    JNE TK_F2
    CALL TK_PASS
    JMP TK_E2
TK_F2:
    CALL TK_FAIL
TK_E2:

; ---------- test 3: registers and stack ----------
    MOV DX, OFFSET TK_M3
    CALL TK_TEXT
    CMP TK_AX, 1111H
    JNE TK_F3
    CMP TK_BX, 2222H
    JNE TK_F3
    CMP TK_CX, 3333H
    JNE TK_F3
    CMP TK_DX, 4444H
    JNE TK_F3
    MOV AX, TK_SP
    CMP AX, TK_SP2
    JNE TK_F3
    CALL TK_PASS
    JMP TK_E3
TK_F3:
    CALL TK_FAIL
TK_E3:
    HLT

TK_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TK_TEXT ENDP

TK_PASS PROC
    MOV DX, OFFSET TK_OK
    CALL TK_TEXT
    RET
TK_PASS ENDP

TK_FAIL PROC
    MOV DX, OFFSET TK_NG
    CALL TK_TEXT
    RET
TK_FAIL ENDP

INCLUDE "..\init_8279.asm"

INCLUDE "..\vars.inc"

TK_AX  DW 0
TK_BX  DW 0
TK_CX  DW 0
TK_DX  DW 0
TK_SP  DW 0
TK_SP2 DW 0
TK_M0  DB "calling INIT_8279, a wait here is correct", 13, 10, "$"
TK_M1  DB "1 clear command D1H sent      : $"
TK_M2  DB "2 other ports not touched     : $"
TK_M3  DB "3 registers and stack same    : $"
TK_OK  DB "PASS", 13, 10, "$"
TK_NG  DB "FAIL", 13, 10, "$"
