; Test for SHOW_7SEG (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; EMU8086 has no 8279 and only remembers the last byte sent to a port,
; so this test checks SEG_BUF (the 8 characters), the command byte, and
; the last digit sent. It cannot see the first 7 digits that were sent.
; In SEG_BUF: 30H-39H = 0-9, 3AH = blank, 3BH = dash.
; The buffer is printed too: ":" is a blank and ";" is a dash.
INCLUDE "..\defs.inc"

ORG 100H

START:

; ---------- test 1: state 0, ETA MAX gives --- ----------
    MOV STATE, 0
    MOV ETA, MAX
    MOV ETA_SHOW, MAX
    CALL SG_CALL
    MOV SI, OFFSET SG_X1
    CALL SG_COMPARE
    MOV DX, OFFSET SG_M1
    CALL SG_TEXT
    CMP SG_SAME, 1
    JNE SG_F1
    CALL SG_PASS
    JMP SG_E1
SG_F1:
    CALL SG_FAIL
SG_E1:

; ---------- test 2: state 2, ETA_SHOW 120 ----------
    MOV STATE, 2
    MOV ETA, 12
    MOV ETA_SHOW, 120
    CALL SG_CALL
    MOV SI, OFFSET SG_X2
    CALL SG_COMPARE
    MOV DX, OFFSET SG_M2
    CALL SG_TEXT
    CMP SG_SAME, 1
    JNE SG_F2
    CALL SG_PASS
    JMP SG_E2
SG_F2:
    CALL SG_FAIL
SG_E2:

; ---------- test 3: 85 after 120, no old digit ----------
    MOV STATE, 2
    MOV ETA, 8
    MOV ETA_SHOW, 85
    CALL SG_CALL
    MOV SI, OFFSET SG_X3
    CALL SG_COMPARE
    MOV DX, OFFSET SG_M3
    CALL SG_TEXT
    CMP SG_SAME, 1
    JNE SG_F3
    CALL SG_PASS
    JMP SG_E3
SG_F3:
    CALL SG_FAIL
SG_E3:

; ---------- test 4: state 9, 65535 fills digit 7 ----------
    MOV STATE, 9
    MOV ETA, 254
    MOV ETA_SHOW, 65535
    CALL SG_CALL
    MOV SI, OFFSET SG_X4
    CALL SG_COMPARE
    MOV DX, OFFSET SG_M4
    CALL SG_TEXT
    CMP SG_SAME, 1
    JNE SG_F4
    CALL SG_PASS
    JMP SG_E4
SG_F4:
    CALL SG_FAIL
SG_E4:

; ---------- test 5: state 4, ETA 0 gives 0 ----------
    MOV STATE, 4
    MOV ETA, 0
    MOV ETA_SHOW, 0
    CALL SG_CALL
    MOV SI, OFFSET SG_X5
    CALL SG_COMPARE
    MOV DX, OFFSET SG_M5
    CALL SG_TEXT
    CMP SG_SAME, 1
    JNE SG_F5
    CALL SG_PASS
    JMP SG_E5
SG_F5:
    CALL SG_FAIL
SG_E5:

; ---------- test 6: ETA_SHOW 255, ETA not MAX ----------
    MOV STATE, 1
    MOV ETA, 5
    MOV ETA_SHOW, 255
    CALL SG_CALL
    MOV SI, OFFSET SG_X6
    CALL SG_COMPARE
    MOV DX, OFFSET SG_M6
    CALL SG_TEXT
    CMP SG_SAME, 1
    JNE SG_F6
    CALL SG_PASS
    JMP SG_E6
SG_F6:
    CALL SG_FAIL
SG_E6:

; ---------- test 7: command 90H on FFEBH (all calls) ----------
    MOV DX, OFFSET SG_M7
    CALL SG_TEXT
    CMP SG_CBAD, 0
    JNE SG_F7
    CALL SG_PASS
    JMP SG_E7
SG_F7:
    CALL SG_FAIL
SG_E7:

; ---------- test 8: last byte on FFE9H = table code of digit 7 (all calls) ----------
    MOV DX, OFFSET SG_M8
    CALL SG_TEXT
    CMP SG_DBAD, 0
    JNE SG_F8
    CALL SG_PASS
    JMP SG_E8
SG_F8:
    CALL SG_FAIL
SG_E8:

; ---------- test 9: registers, stack, STATE and ETA same (all calls) ----------
    MOV DX, OFFSET SG_M9
    CALL SG_TEXT
    CMP SG_BAD, 0
    JNE SG_F9
    CALL SG_PASS
    JMP SG_E9
SG_F9:
    CALL SG_FAIL
SG_E9:
    HLT

SG_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
SG_TEXT ENDP

SG_PASS PROC
    MOV DX, OFFSET SG_OK
    CALL SG_TEXT
    RET
SG_PASS ENDP

SG_FAIL PROC
    MOV DX, OFFSET SG_NG
    CALL SG_TEXT
    RET
SG_FAIL ENDP

SG_CALL PROC                ; clear both ports, then call SHOW_7SEG
    MOV AL, 0
    MOV DX, 0FFEBH
    OUT DX, AL
    MOV AL, 0A5H            ; not a code in SEG_TABLE
    MOV DX, 0FFE9H
    OUT DX, AL
    MOV AL, STATE
    MOV SG_ST, AL
    MOV AL, ETA
    MOV SG_ETA, AL
    MOV AX, ETA_SHOW
    MOV SG_ES, AX
    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV DI, 6666H
    MOV BP, 7777H
    MOV SG_SP, SP
    CALL SHOW_7SEG
    CMP SP, SG_SP
    JNE SG_WRONG
    CMP AX, 1111H
    JNE SG_WRONG
    CMP BX, 2222H
    JNE SG_WRONG
    CMP CX, 3333H
    JNE SG_WRONG
    CMP DX, 4444H
    JNE SG_WRONG
    CMP SI, 5555H
    JNE SG_WRONG
    CMP DI, 6666H
    JNE SG_WRONG
    CMP BP, 7777H
    JNE SG_WRONG
    MOV AL, STATE
    CMP AL, SG_ST
    JNE SG_WRONG
    MOV AL, ETA
    CMP AL, SG_ETA
    JNE SG_WRONG
    MOV AX, ETA_SHOW
    CMP AX, SG_ES
    JNE SG_WRONG
    JMP SG_PORTS
SG_WRONG:
    MOV SG_BAD, 1
    MOV SP, SG_SP
SG_PORTS:
    MOV DX, 0FFEBH
    IN AL, DX
    CMP AL, 90H
    JE SG_CMDOK
    MOV SG_CBAD, 1
SG_CMDOK:
    RET
SG_CALL ENDP

SG_COMPARE PROC             ; SI = right answer (8 characters)
    MOV SG_SAME, 0
    MOV BX, 0
    MOV BL, [SI+7]          ; digit 7 is sent last
    SUB BL, 30H
    MOV AH, SEG_TABLE[BX]
    MOV DX, 0FFE9H
    IN AL, DX
    CMP AL, AH
    JE SG_LASTOK
    MOV SG_DBAD, 1
SG_LASTOK:
    MOV BX, OFFSET SEG_BUF
    MOV CX, 8
    MOV SG_SAME, 1
SG_NEXT:
    MOV DL, [BX]
    CMP DL, [SI]
    JE SG_CHAR
    MOV SG_SAME, 0
SG_CHAR:
    MOV AH, 2               ; print the character
    INT 21H
    INC SI
    INC BX
    LOOP SG_NEXT
    MOV DL, 20H
    INT 21H
    RET
SG_COMPARE ENDP

INCLUDE "..\show_7seg.asm"

INCLUDE "..\bin_to_dec.asm"

INCLUDE "..\vars.inc"

SG_SAME DB 0
SG_BAD  DB 0
SG_CBAD DB 0
SG_DBAD DB 0
SG_ST   DB 0
SG_ETA  DB 0
SG_ES   DW 0
SG_SP   DW 0
SG_X1   DB "0::;;;::"
SG_X2   DB "2::120::"
SG_X3   DB "2::85:::"
SG_X4   DB "9::65535"
SG_X5   DB "4::0::::"
SG_X6   DB "1::255::"
SG_M1   DB "1 state 0, ETA MAX gives ---   : $"
SG_M2   DB "2 state 2, ETA_SHOW 120        : $"
SG_M3   DB "3 85 after 120, no old digit   : $"
SG_M4   DB "4 state 9, 65535 fills digit 7 : $"
SG_M5   DB "5 state 4, ETA 0 gives 0       : $"
SG_M6   DB "6 ETA_SHOW 255, ETA not MAX    : $"
SG_M7   DB "7 command 90H sent                      : $"
SG_M8   DB "8 last digit sent is right              : $"
SG_M9   DB "9 registers and variables same          : $"
SG_OK   DB "PASS", 13, 10, "$"
SG_NG   DB "FAIL", 13, 10, "$"
