; Test for READ_KEY (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; EMU8086 has no 8279. The test puts a value in each port with OUT,
; and IN gives the same value back, so it looks like a key was pressed.
;   FFEBH = status, the low 4 bits say how many keys are waiting
;   FFE9H = the key code
; READ_KEY must give: no key -> CF = 1, key -> AL = key code and CF = 0
INCLUDE "..\defs.inc"

ORG 100H

START:

; ---------- test 1: no key (low 4 bits 0, other bits 1) ----------
    MOV AL, 0F0H
    MOV DX, 0FFEBH
    OUT DX, AL
    MOV AL, 55H
    MOV DX, 0FFE9H
    OUT DX, AL
    CALL RK_CALL
    MOV DX, OFFSET RK_M1
    CALL RK_TEXT
    CMP RK_CF, 1
    JNE RK_F1
    CALL RK_PASS
    JMP RK_E1
RK_F1:
    CALL RK_FAIL
RK_E1:

; ---------- test 2: no key, so no command is sent ----------
    MOV DX, OFFSET RK_M2
    CALL RK_TEXT
    MOV DX, 0FFEBH
    IN AL, DX
    CMP AL, 0F0H
    JNE RK_F2
    MOV DX, 0FFE9H
    IN AL, DX
    CMP AL, 55H
    JNE RK_F2
    CALL RK_PASS
    JMP RK_E2
RK_F2:
    CALL RK_FAIL
RK_E2:

; ---------- test 3: 1 key waiting, key 0AH ----------
    MOV AL, 01H
    MOV DX, 0FFEBH
    OUT DX, AL
    MOV AL, 0AH
    MOV DX, 0FFE9H
    OUT DX, AL
    CALL RK_CALL
    MOV DX, OFFSET RK_M3
    CALL RK_TEXT
    CMP RK_AL, 0AH
    JNE RK_F3
    CALL RK_PASS
    JMP RK_E3
RK_F3:
    CALL RK_FAIL
RK_E3:

; ---------- test 4: CF = 0 when there is a key ----------
    MOV DX, OFFSET RK_M4
    CALL RK_TEXT
    CMP RK_CF, 0
    JNE RK_F4
    CALL RK_PASS
    JMP RK_E4
RK_F4:
    CALL RK_FAIL
RK_E4:

; ---------- test 5: command 40H sent to FFEBH, data port not written ----------
    MOV DX, OFFSET RK_M5
    CALL RK_TEXT
    MOV DX, 0FFEBH
    IN AL, DX
    CMP AL, 40H
    JNE RK_F5
    MOV DX, 0FFE9H
    IN AL, DX
    CMP AL, 0AH
    JNE RK_F5
    CALL RK_PASS
    JMP RK_E5
RK_F5:
    CALL RK_FAIL
RK_E5:

; ---------- test 6: 8 keys waiting, key 0CH ----------
    MOV AL, 08H
    MOV DX, 0FFEBH
    OUT DX, AL
    MOV AL, 0CH
    MOV DX, 0FFE9H
    OUT DX, AL
    CALL RK_CALL
    MOV DX, OFFSET RK_M6
    CALL RK_TEXT
    CMP RK_AL, 0CH
    JNE RK_F6
    CMP RK_CF, 0
    JNE RK_F6
    CALL RK_PASS
    JMP RK_E6
RK_F6:
    CALL RK_FAIL
RK_E6:

; ---------- test 7: BX, CX, DX and stack (all 3 calls) ----------
    MOV DX, OFFSET RK_M7
    CALL RK_TEXT
    CMP RK_BAD, 0
    JNE RK_F7
    CALL RK_PASS
    JMP RK_E7
RK_F7:
    CALL RK_FAIL
RK_E7:
    HLT

RK_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
RK_TEXT ENDP

RK_PASS PROC
    MOV DX, OFFSET RK_OK
    CALL RK_TEXT
    RET
RK_PASS ENDP

RK_FAIL PROC
    MOV DX, OFFSET RK_NG
    CALL RK_TEXT
    RET
RK_FAIL ENDP

RK_CALL PROC                ; call READ_KEY and save what it gives back
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV RK_SP, SP
    CALL READ_KEY
    MOV RK_AL, AL
    MOV RK_CF, 0
    JNC RK_NOCF
    MOV RK_CF, 1
RK_NOCF:
    CMP SP, RK_SP
    JNE RK_WRONG
    CMP BX, 2222H
    JNE RK_WRONG
    CMP CX, 3333H
    JNE RK_WRONG
    CMP DX, 4444H
    JNE RK_WRONG
    RET
RK_WRONG:
    MOV RK_BAD, 1
    MOV SP, RK_SP
    RET
RK_CALL ENDP

INCLUDE "..\read_key.asm"

INCLUDE "..\vars.inc"

RK_AL  DB 0
RK_CF  DB 0
RK_BAD DB 0
RK_SP  DW 0
RK_M1  DB "1 no key gives CF = 1         : $"
RK_M2  DB "2 no key, no command sent     : $"
RK_M3  DB "3 key code 0AH in AL          : $"
RK_M4  DB "4 key gives CF = 0            : $"
RK_M5  DB "5 command 40H sent            : $"
RK_M6  DB "6 8 keys waiting, code 0CH    : $"
RK_M7  DB "7 BX CX DX and stack same     : $"
RK_OK  DB "PASS", 13, 10, "$"
RK_NG  DB "FAIL", 13, 10, "$"
