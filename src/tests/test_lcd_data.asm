; Test for LCD_DATA (test only, not part of the main program)
; Put this file in src\tests and the routines in src.
; EMU8086 has no LCD and only remembers the last byte sent to a port, so it
; cannot see RS. Set the step delay to 0 ms: there are delays inside.
INCLUDE "..\defs.inc"

ORG 100H

START:

; ---------- test 1: sends the character, E ends low ----------
    MOV AL, 0
    MOV DX, PORT_LCD_DATA
    OUT DX, AL
    MOV DX, PORT_LCD_CTRL
    OUT DX, AL
    MOV AX, 1141H           ; "A"
    CALL LD_CALL
    MOV DX, PORT_LCD_DATA
    IN AL, DX
    MOV LD_P1, AL
    MOV DX, PORT_LCD_CTRL
    IN AL, DX
    MOV LD_P2, AL
    MOV DX, OFFSET LD_M1
    CALL LD_TEXT
    CMP LD_P1, "A"
    JNE LD_F1
    CMP LD_P2, LCD_E_LOW
    JNE LD_F1
    CALL LD_PASS
    JMP LD_E1
LD_F1:
    CALL LD_FAIL
LD_E1:

; ---------- test 2: registers and stack ----------
    MOV DX, OFFSET LD_M2
    CALL LD_TEXT
    CMP LD_BAD, 0
    JNE LD_F2
    CALL LD_PASS
    JMP LD_E2
LD_F2:
    CALL LD_FAIL
LD_E2:
    HLT

LD_CALL PROC                ; call the routine in LD_ROUT and check registers
    MOV LD_AX, AX
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV DI, 6666H
    MOV BP, 7777H
    MOV LD_SP, SP
    CALL WORD PTR LD_ROUT
    CMP SP, LD_SP
    JNE LD_WRONG
    CMP AX, LD_AX
    JNE LD_WRONG
    CMP BX, 2222H
    JNE LD_WRONG
    CMP CX, 3333H
    JNE LD_WRONG
    CMP DX, 4444H
    JNE LD_WRONG
    CMP SI, 5555H
    JNE LD_WRONG
    CMP DI, 6666H
    JNE LD_WRONG
    CMP BP, 7777H
    JNE LD_WRONG
    RET
LD_WRONG:
    MOV LD_BAD, 1
    MOV SP, LD_SP
    RET
LD_CALL ENDP

LD_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
LD_TEXT ENDP

LD_PASS PROC
    MOV DX, OFFSET LD_OK
    CALL LD_TEXT
    RET
LD_PASS ENDP

LD_FAIL PROC
    MOV DX, OFFSET LD_NG
    CALL LD_TEXT
    RET
LD_FAIL ENDP

INCLUDE "..\lcd_data.asm"

INCLUDE "..\vars.inc"

LD_ROUT DW OFFSET LCD_DATA
LD_AX   DW 0
LD_SP   DW 0
LD_BAD  DB 0
LD_P1   DB 0
LD_P2   DB 0
LD_M1   DB "1 sends the character             : $"
LD_M2   DB "2 keeps registers                 : $"
LD_OK   DB "PASS", 13, 10, "$"
LD_NG   DB "FAIL", 13, 10, "$"
