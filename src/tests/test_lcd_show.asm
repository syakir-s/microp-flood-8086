; Test for LCD_SHOW (test only, not part of the main program)
; Put this file in src\tests and the routines in src.
; The LCD_CMD and LCD_DATA in this file are stand-ins: they only write down
; what LCD_SHOW sends, so the test can check all 32 characters.
INCLUDE "..\defs.inc"

ORG 100H

START:

; ---------- test 1: longest line ----------
    MOV STATE, 5
    MOV U, 255
    MOV ETA, 10
    MOV ETA_SHOW, 65535
    CALL LT_RUN
    MOV SI, OFFSET LT_X1
    CALL LT_COMPARE
    MOV DX, OFFSET LT_M1
    CALL LT_TEXT
    CMP LT_SAME, 1
    JNE LT_F1
    CALL LT_PASS
    JMP LT_E1
LT_F1:
    CALL LT_FAIL
LT_E1:

; ---------- test 2: no flood coming, no old text ----------
    MOV STATE, 0
    MOV U, 0
    MOV ETA, MAX
    MOV ETA_SHOW, MAX
    CALL LT_RUN
    MOV SI, OFFSET LT_X2
    CALL LT_COMPARE
    MOV DX, OFFSET LT_M2
    CALL LT_TEXT
    CMP LT_SAME, 1
    JNE LT_F2
    CALL LT_PASS
    JMP LT_E2
LT_F2:
    CALL LT_FAIL
LT_E2:

; ---------- test 3: normal values ----------
    MOV STATE, 9
    MOV U, 150
    MOV ETA, 12
    MOV ETA_SHOW, 12
    CALL LT_RUN
    MOV SI, OFFSET LT_X3
    CALL LT_COMPARE
    MOV DX, OFFSET LT_M3
    CALL LT_TEXT
    CMP LT_SAME, 1
    JNE LT_F3
    CALL LT_PASS
    JMP LT_E3
LT_F3:
    CALL LT_FAIL
LT_E3:

; ---------- test 4: nothing changed: nothing sent ----------
    CALL LT_RUN
    MOV DX, OFFSET LT_M4
    CALL LT_TEXT
    CMP LT_N, 0
    JNE LT_F4
    CMP LT_C, 0
    JNE LT_F4
    CALL LT_PASS
    JMP LT_E4
LT_F4:
    CALL LT_FAIL
LT_E4:

; ---------- test 5: only ETA changed: LCD is written again ----------
    MOV ETA, 11
    MOV ETA_SHOW, 11
    CALL LT_RUN
    MOV SI, OFFSET LT_X5
    CALL LT_COMPARE
    MOV DX, OFFSET LT_M5
    CALL LT_TEXT
    CMP LT_SAME, 1
    JNE LT_F5
    CALL LT_PASS
    JMP LT_E5
LT_F5:
    CALL LT_FAIL
LT_E5:

; ---------- test 6: registers and stack (all calls) ----------
    MOV DX, OFFSET LT_M6
    CALL LT_TEXT
    CMP LT_BAD, 0
    JNE LT_F6
    CALL LT_PASS
    JMP LT_E6
LT_F6:
    CALL LT_FAIL
LT_E6:
    HLT

LT_RUN PROC                 ; forget the last text, then call LCD_SHOW
    MOV LT_N, 0
    MOV LT_C, 0
    MOV AX, 1111H
    CALL LT_CALL
    RET
LT_RUN ENDP

LT_CALL PROC                ; call the routine in LT_ROUT and check registers
    MOV LT_AX, AX
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV DI, 6666H
    MOV BP, 7777H
    MOV LT_SP, SP
    CALL WORD PTR LT_ROUT
    CMP SP, LT_SP
    JNE LT_WRONG
    CMP AX, LT_AX
    JNE LT_WRONG
    CMP BX, 2222H
    JNE LT_WRONG
    CMP CX, 3333H
    JNE LT_WRONG
    CMP DX, 4444H
    JNE LT_WRONG
    CMP SI, 5555H
    JNE LT_WRONG
    CMP DI, 6666H
    JNE LT_WRONG
    CMP BP, 7777H
    JNE LT_WRONG
    RET
LT_WRONG:
    MOV LT_BAD, 1
    MOV SP, LT_SP
    RET
LT_CALL ENDP

LT_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
LT_TEXT ENDP

LT_PASS PROC
    MOV DX, OFFSET LT_OK
    CALL LT_TEXT
    RET
LT_PASS ENDP

LT_FAIL PROC
    MOV DX, OFFSET LT_NG
    CALL LT_TEXT
    RET
LT_FAIL ENDP

LCD_CMD PROC                ; stand-in: remembers the command
    PUSH BX
    MOV BL, LT_C
    MOV BH, 0
    CMP BX, 2
    JAE LT_CMDSKIP
    MOV LT_CMDS[BX], AL
LT_CMDSKIP:
    INC LT_C
    POP BX
    RET
LCD_CMD ENDP

LCD_DATA PROC               ; stand-in: remembers the character
    PUSH BX
    MOV BL, LT_N
    MOV BH, 0
    CMP BX, 32
    JAE LT_DATASKIP
    MOV LT_GOT[BX], AL
LT_DATASKIP:
    INC LT_N
    POP BX
    RET
LCD_DATA ENDP

LT_COMPARE PROC             ; SI = right answer (32 characters), prints both lines
    MOV LT_SAME, 1
    CMP LT_N, 32
    JNE LT_DIFF
    CMP LT_C, 2
    JNE LT_DIFF
    CMP LT_CMDS[0], 80H
    JNE LT_DIFF
    CMP LT_CMDS[1], 0C0H
    JE LT_START
LT_DIFF:
    MOV LT_SAME, 0
LT_START:
    MOV BX, OFFSET LT_GOT
    MOV CX, 32
LT_NEXT:
    CMP CX, 32
    JE LT_NEWLINE
    CMP CX, 16
    JNE LT_CHAR
LT_NEWLINE:
    MOV DX, OFFSET LT_NL
    CALL LT_TEXT
LT_CHAR:
    MOV DL, [BX]
    CMP DL, [SI]
    JE LT_PRINT
    MOV LT_SAME, 0
LT_PRINT:
    MOV AH, 2
    INT 21H
    INC SI
    INC BX
    LOOP LT_NEXT
    MOV DX, OFFSET LT_BAR
    CALL LT_TEXT
    RET
LT_COMPARE ENDP

INCLUDE "..\lcd_show.asm"

INCLUDE "..\bin_to_dec.asm"

INCLUDE "..\vars.inc"

LT_ROUT DW OFFSET LCD_SHOW
LT_AX   DW 0
LT_SP   DW 0
LT_BAD  DB 0
LT_SAME DB 0
LT_N    DB 0
LT_C    DB 0
LT_CMDS DB 0, 0
LT_GOT  DB 32 DUP(20H)
LT_NL   DB 13, 10, "|$"
LT_BAR  DB "|", 13, 10, "$"
LT_X1   DB "GATE PROTECT    "
        DB "U=255 ETA=65535 "
LT_X2   DB "NORMAL          "
        DB "U=0 ETA=--      "
LT_X3   DB "OVERRIDE        "
        DB "U=150 ETA=12    "
LT_X5   DB "OVERRIDE        "
        DB "U=150 ETA=11    "
LT_M1   DB "1 GATE PROTECT, longest line      : $"
LT_M2   DB "2 NORMAL, ETA=--, no old text     : $"
LT_M3   DB "3 OVERRIDE, U=150 ETA=12          : $"
LT_M4   DB "4 same values: nothing sent       : $"
LT_M5   DB "5 only ETA changed: sent again    : $"
LT_M6   DB "6 keeps registers                 : $"
LT_OK   DB "PASS", 13, 10, "$"
LT_NG   DB "FAIL", 13, 10, "$"
