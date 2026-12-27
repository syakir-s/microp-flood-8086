; Test for the keypad part of BLK_OVRIDE (test only, not part of the main program)
; The stub READ_KEY plays the part of the keypad: CF = 1 no key, CF = 0 key in AL.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV KT_PTR, OFFSET KT_TABLE
    MOV KT_MSG, OFFSET KT_M1
    MOV KT_NO, 0
    CALL KT_LOAD
    JMP MAIN_LOOP

INCLUDE "..\main_loop.asm"
INCLUDE "..\state_machine.asm"

; ---------- set up one case, then TICK = 1 ----------
KT_LOAD PROC
    MOV U, 60
    MOV D, 40
    MOV FAULT_U, 0
    MOV FAULT_D, 0
    MOV GATE_JAM, 0
    MOV GATE_POS, 2         ; partial, so both keys have something to do
    MOV DIV_POS, 1
    MOV STATE, 9
    MOV STATE_PREV, 9       ; already in Override, no entry outputs
    MOV KT_CALLS, 0
    MOV KT_AL, 0EEH
    MOV KT_AH, 0EEH
    MOV SI, KT_PTR
    MOV AL, [SI]
    MOV OVRIDE, AL
    MOV AL, [SI+1]
    MOV KT_NOKEY, AL
    MOV AL, [SI+2]
    MOV KT_KEY, AL
    MOV TICK, 1
    RET
KT_LOAD ENDP

; ---------- stubs ----------
READ_KEY PROC
    MOV AL, KT_KEY
    CMP KT_NOKEY, 1
    JE KT_NONE
    CLC
    RET
KT_NONE:
    STC
    RET
READ_KEY ENDP

GATE_MOVE PROC
    MOV KT_AL, AL
    MOV KT_AH, AH
    INC KT_CALLS
    RET
GATE_MOVE ENDP

SET_OUTPUTS PROC
    RET
SET_OUTPUTS ENDP

LCD_SHOW PROC
    RET
LCD_SHOW ENDP

SEND_STATUS PROC
    RET
SEND_STATUS ENDP

SHOW_7SEG PROC              ; called once per tick, so the check is here
    MOV DX, KT_MSG
    CALL KT_TEXT
    MOV SI, KT_PTR
    MOV AL, STATE
    CMP AL, [SI+3]
    JNE KT_WRONG
    MOV AL, KT_CALLS
    CMP AL, [SI+4]
    JNE KT_WRONG
    MOV AL, KT_AL
    CMP AL, [SI+5]
    JNE KT_WRONG
    MOV AL, KT_AH
    CMP AL, [SI+6]
    JNE KT_WRONG
    MOV DX, OFFSET KT_OK
    CALL KT_TEXT
    JMP KT_NEXT
KT_WRONG:
    MOV DX, OFFSET KT_NG
    CALL KT_TEXT
KT_NEXT:
    ADD KT_PTR, 7
    ADD KT_MSG, 32
    INC KT_NO
    CMP KT_NO, 5
    JE KT_DONE
    CALL KT_LOAD
    RET
KT_DONE:
    HLT
SHOW_7SEG ENDP

KT_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
KT_TEXT ENDP

INCLUDE "..\vars.inc"

KT_PTR   DW 0
KT_MSG   DW 0
KT_NO    DB 0
KT_NOKEY DB 0
KT_KEY   DB 0
KT_CALLS DB 0
KT_AL    DB 0
KT_AH    DB 0
; inputs: OVRIDE, no key, key   expected: STATE, GATE_MOVE calls, AL, AH
KT_TABLE:
    DB 1, 1, KEY_OPEN,  9, 0, 0EEH, 0EEH
    DB 1, 0, KEY_OPEN,  9, 1, 0, 0
    DB 1, 0, KEY_CLOSE, 9, 1, 0, 1
    DB 1, 0, 5,         9, 0, 0EEH, 0EEH
    DB 0, 0, KEY_OPEN,  1, 0, 0EEH, 0EEH
; every line is 32 characters long
KT_M1 DB "1 no key, gate stays         : $"
KT_M2 DB "2 O key, floodgate opens     : $"
KT_M3 DB "3 C key, floodgate closes    : $"
KT_M4 DB "4 other key ignored          : $"
KT_M5 DB "5 OVRIDE = 0, back to Watch  : $"
KT_OK DB "PASS", 13, 10, "$"
KT_NG DB "FAIL", 13, 10, "$"
