; Test for BIN_TO_DEC (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; BIN_TO_DEC gets AX = number and DI = buffer address.
; It must write the digits as text (ASCII) from [DI], leave DI just after
; the last digit, and give back all other registers the same.
; The buffer is filled with # first, so a digit too many shows up.
; If EMU8086 stops with a divide error, DX was not 0 before DIV.
INCLUDE "..\defs.inc"

ORG 100H

START:

; ---------- test 1: 0 must give "0" ----------
    MOV AX, 0
    CALL BD_CALL
    MOV SI, OFFSET BD_X1
    CALL BD_COMPARE
    MOV DX, OFFSET BD_M1
    CALL BD_TEXT
    CMP BD_SAME, 1
    JNE BD_F1
    CALL BD_PASS
    JMP BD_E1
BD_F1:
    CALL BD_FAIL
BD_E1:

; ---------- test 2: 7 must give "7" ----------
    MOV AX, 7
    CALL BD_CALL
    MOV SI, OFFSET BD_X2
    CALL BD_COMPARE
    MOV DX, OFFSET BD_M2
    CALL BD_TEXT
    CMP BD_SAME, 1
    JNE BD_F2
    CALL BD_PASS
    JMP BD_E2
BD_F2:
    CALL BD_FAIL
BD_E2:

; ---------- test 3: 10 must give "10" ----------
    MOV AX, 10
    CALL BD_CALL
    MOV SI, OFFSET BD_X3
    CALL BD_COMPARE
    MOV DX, OFFSET BD_M3
    CALL BD_TEXT
    CMP BD_SAME, 1
    JNE BD_F3
    CALL BD_PASS
    JMP BD_E3
BD_F3:
    CALL BD_FAIL
BD_E3:

; ---------- test 4: 255 must give "255" ----------
    MOV AX, 255
    CALL BD_CALL
    MOV SI, OFFSET BD_X4
    CALL BD_COMPARE
    MOV DX, OFFSET BD_M4
    CALL BD_TEXT
    CMP BD_SAME, 1
    JNE BD_F4
    CALL BD_PASS
    JMP BD_E4
BD_F4:
    CALL BD_FAIL
BD_E4:

; ---------- test 5: 1203 must give "1203" ----------
    MOV AX, 1203
    CALL BD_CALL
    MOV SI, OFFSET BD_X5
    CALL BD_COMPARE
    MOV DX, OFFSET BD_M5
    CALL BD_TEXT
    CMP BD_SAME, 1
    JNE BD_F5
    CALL BD_PASS
    JMP BD_E5
BD_F5:
    CALL BD_FAIL
BD_E5:

; ---------- test 6: 65535 must give "65535" ----------
    MOV AX, 65535
    CALL BD_CALL
    MOV SI, OFFSET BD_X6
    CALL BD_COMPARE
    MOV DX, OFFSET BD_M6
    CALL BD_TEXT
    CMP BD_SAME, 1
    JNE BD_F6
    CALL BD_PASS
    JMP BD_E6
BD_F6:
    CALL BD_FAIL
BD_E6:

; ---------- test 7: DI just after the last digit (all 6 calls) ----------
    MOV DX, OFFSET BD_M7
    CALL BD_TEXT
    CMP BD_DIBAD, 0
    JNE BD_F7
    CALL BD_PASS
    JMP BD_E7
BD_F7:
    CALL BD_FAIL
BD_E7:

; ---------- test 8: AX, BX, CX, DX, SI, BP and stack (all 6 calls) ----------
    MOV DX, OFFSET BD_M8
    CALL BD_TEXT
    CMP BD_BAD, 0
    JNE BD_F8
    CALL BD_PASS
    JMP BD_E8
BD_F8:
    CALL BD_FAIL
BD_E8:
    HLT

BD_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
BD_TEXT ENDP

BD_PASS PROC
    MOV DX, OFFSET BD_OK
    CALL BD_TEXT
    RET
BD_PASS ENDP

BD_FAIL PROC
    MOV DX, OFFSET BD_NG
    CALL BD_TEXT
    RET
BD_FAIL ENDP

BD_CALL PROC                ; fill the buffer with #, then call BIN_TO_DEC
    MOV BD_AX, AX
    MOV DI, OFFSET BD_BUF
    MOV CX, 8
BD_FILL:
    MOV BYTE PTR [DI], "#"
    INC DI
    LOOP BD_FILL
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV BP, 6666H
    MOV DI, OFFSET BD_BUF
    MOV BD_SP, SP
    CALL BIN_TO_DEC
    MOV BD_DI, DI
    CMP SP, BD_SP
    JNE BD_WRONG
    CMP AX, BD_AX
    JNE BD_WRONG
    CMP BX, 2222H
    JNE BD_WRONG
    CMP CX, 3333H
    JNE BD_WRONG
    CMP DX, 4444H
    JNE BD_WRONG
    CMP SI, 5555H
    JNE BD_WRONG
    CMP BP, 6666H
    JNE BD_WRONG
    RET
BD_WRONG:
    MOV BD_BAD, 1
    MOV SP, BD_SP
    RET
BD_CALL ENDP

BD_COMPARE PROC             ; SI = right answer, 8 characters with # at the end
    MOV BD_SAME, 0
    MOV BX, OFFSET BD_BUF
    MOV DI, BX              ; DI will count to the first # (right end)
    MOV CX, 8
BD_NEXT:
    MOV AL, [SI]
    CMP AL, "#"
    JE BD_CHAR
    INC DI
BD_CHAR:
    CMP AL, [BX]
    JNE BD_DIFF
    INC SI
    INC BX
    LOOP BD_NEXT
    MOV BD_SAME, 1
    CMP DI, BD_DI
    JE BD_DIFF
    MOV BD_DIBAD, 1
BD_DIFF:
    CMP BD_SAME, 1
    JE BD_DONE
    MOV BD_DIBAD, 1         ; wrong digits, so DI cannot be trusted
BD_DONE:
    RET
BD_COMPARE ENDP

INCLUDE "..\bin_to_dec.asm"

INCLUDE "..\vars.inc"

BD_BUF   DB 8 DUP("#")
BD_SAME  DB 0
BD_DIBAD DB 0
BD_BAD   DB 0
BD_SP    DW 0
BD_AX    DW 0
BD_DI    DW 0
BD_X1    DB "0#######"
BD_X2    DB "7#######"
BD_X3    DB "10######"
BD_X4    DB "255#####"
BD_X5    DB "1203####"
BD_X6    DB "65535###"
BD_M1  DB "1 0 gives 0                   : $"
BD_M2  DB "2 7 gives 7                   : $"
BD_M3  DB "3 10 gives 10                 : $"
BD_M4  DB "4 255 gives 255               : $"
BD_M5  DB "5 1203 gives 1203             : $"
BD_M6  DB "6 65535 gives 65535           : $"
BD_M7  DB "7 DI just after last digit    : $"
BD_M8  DB "8 other registers and stack   : $"
BD_OK  DB "PASS", 13, 10, "$"
BD_NG  DB "FAIL", 13, 10, "$"
