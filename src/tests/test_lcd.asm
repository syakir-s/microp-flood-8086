; Test for LCD_CMD and LCD_INIT (test only, not part of the main program)
; Put this file in src\tests and the routines in src.
; EMU8086 has no LCD, but it remembers the last value sent to each port,
; so the test reads the ports back after each CALL.
; If nothing prints after a "calling ..." line, that routine did not come back.
; LCD_INIT has long delays, so set the run speed to maximum (step delay 0 ms).
INCLUDE "..\defs.inc"

ORG 100H

START:

; ---------- LCD_CMD with command 80H ----------
    MOV AL, 0AAH
    MOV DX, 0FFE2H
    OUT DX, AL
    MOV AL, 55H
    MOV DX, 0FFE3H
    OUT DX, AL
    MOV AL, 66H
    MOV DX, 0FFE4H
    OUT DX, AL
    MOV AL, 0AAH
    MOV DX, 0FFE6H
    OUT DX, AL
    MOV AL, 77H
    MOV DX, 0FFE7H
    OUT DX, AL

    MOV DX, OFFSET TL_M0
    CALL TL_TEXT
    MOV AX, 1180H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV TL_SP, SP
    CALL LCD_CMD
    MOV TL_AX, AX
    MOV TL_BX, BX
    MOV TL_CX, CX
    MOV TL_DX, DX
    MOV TL_SP2, SP

; ---------- test 1: command byte reached the LCD data port ----------

    MOV DX, OFFSET TL_M1
    CALL TL_TEXT
    MOV DX, 0FFE2H
    IN AL, DX
    CMP AL, 80H
    JNE TL_F1
    CALL TL_PASS
    JMP TL_E1
TL_F1:
    CALL TL_FAIL
TL_E1:

; ---------- test 2: last control value is E = 0 (0AH) ----------

    MOV DX, OFFSET TL_M2
    CALL TL_TEXT
    MOV DX, 0FFE6H
    IN AL, DX
    CMP AL, 0AH
    JNE TL_F2
    CALL TL_PASS
    JMP TL_E2
TL_F2:
    CALL TL_FAIL
TL_E2:

; ---------- test 3: other 8255 ports not touched ----------

    MOV DX, OFFSET TL_M3
    CALL TL_TEXT
    MOV DX, 0FFE3H
    IN AL, DX
    CMP AL, 55H
    JNE TL_F3
    MOV DX, 0FFE4H
    IN AL, DX
    CMP AL, 66H
    JNE TL_F3
    MOV DX, 0FFE7H
    IN AL, DX
    CMP AL, 77H
    JNE TL_F3
    CALL TL_PASS
    JMP TL_E3
TL_F3:
    CALL TL_FAIL
TL_E3:

; ---------- test 4: registers and stack after LCD_CMD ----------

    MOV DX, OFFSET TL_M4
    CALL TL_TEXT
    CMP TL_AX, 1180H
    JNE TL_F4
    CMP TL_BX, 2222H
    JNE TL_F4
    CMP TL_CX, 3333H
    JNE TL_F4
    CMP TL_DX, 4444H
    JNE TL_F4
    MOV AX, TL_SP
    CMP AX, TL_SP2
    JNE TL_F4
    CALL TL_PASS
    JMP TL_E4
TL_F4:
    CALL TL_FAIL
TL_E4:

; ---------- LCD_INIT ----------
    MOV AL, 0AAH
    MOV DX, 0FFE2H
    OUT DX, AL
    MOV AL, 55H
    MOV DX, 0FFE3H
    OUT DX, AL
    MOV AL, 66H
    MOV DX, 0FFE4H
    OUT DX, AL
    MOV AL, 0AAH
    MOV DX, 0FFE6H
    OUT DX, AL
    MOV AL, 77H
    MOV DX, 0FFE7H
    OUT DX, AL

    MOV DX, OFFSET TL_M00
    CALL TL_TEXT
    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV TL_SP, SP
    CALL LCD_INIT
    MOV TL_AX, AX
    MOV TL_BX, BX
    MOV TL_CX, CX
    MOV TL_DX, DX
    MOV TL_SP2, SP

; ---------- test 5: last command is 06H and E is back to 0 ----------

    MOV DX, OFFSET TL_M5
    CALL TL_TEXT
    MOV DX, 0FFE2H
    IN AL, DX
    CMP AL, 06H
    JNE TL_F5
    MOV DX, 0FFE6H
    IN AL, DX
    CMP AL, 0AH
    JNE TL_F5
    CALL TL_PASS
    JMP TL_E5
TL_F5:
    CALL TL_FAIL
TL_E5:

; ---------- test 6: registers and stack after LCD_INIT ----------

    MOV DX, OFFSET TL_M6
    CALL TL_TEXT
    CMP TL_AX, 1111H
    JNE TL_F6
    CMP TL_BX, 2222H
    JNE TL_F6
    CMP TL_CX, 3333H
    JNE TL_F6
    CMP TL_DX, 4444H
    JNE TL_F6
    MOV AX, TL_SP
    CMP AX, TL_SP2
    JNE TL_F6
    CALL TL_PASS
    JMP TL_E6
TL_F6:
    CALL TL_FAIL
TL_E6:
    HLT

TL_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TL_TEXT ENDP

TL_PASS PROC
    MOV DX, OFFSET TL_OK
    CALL TL_TEXT
    RET
TL_PASS ENDP

TL_FAIL PROC
    MOV DX, OFFSET TL_NG
    CALL TL_TEXT
    RET
TL_FAIL ENDP

INCLUDE "..\lcd_cmd.asm"    ; LCD_CMD
INCLUDE "..\lcd_init.asm"   ; LCD_INIT
INCLUDE "..\vars.inc"

TL_AX  DW 0
TL_BX  DW 0
TL_CX  DW 0
TL_DX  DW 0
TL_SP  DW 0
TL_SP2 DW 0
TL_M0  DB "calling LCD_CMD with 80H", 13, 10, "$"
TL_M00 DB "calling LCD_INIT, please wait", 13, 10, "$"
TL_M1  DB "1 80H sent to FFE2H           : $"
TL_M2  DB "2 E ends at 0 (FFE6H = 0AH)   : $"
TL_M3  DB "3 other ports not touched     : $"
TL_M4  DB "4 LCD_CMD keeps registers     : $"
TL_M5  DB "5 LCD_INIT ends with 06H      : $"
TL_M6  DB "6 LCD_INIT keeps registers    : $"
TL_OK  DB "PASS", 13, 10, "$"
TL_NG  DB "FAIL", 13, 10, "$"
