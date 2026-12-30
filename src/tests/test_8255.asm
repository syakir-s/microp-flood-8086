; Test for INIT_8255 (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; EMU8086 has no 8255 (I/O ports), but it remembers the last value sent to a port,
; so the test reads each port back after the CALL.
; defs.inc must have Faris's 9 names first (PPI1_MODE, PORT_MOTOR, PORT_LED ...).
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV AL, 0AAH            ; put rubbish in every port first
    MOV DX, 0FFE6H
    OUT DX, AL
    MOV DX, 0FFE7H
    OUT DX, AL
    MOV DX, 0FFE4H
    OUT DX, AL
    MOV DX, 0FFE1H
    OUT DX, AL
    MOV DX, 0FFE3H
    OUT DX, AL
    MOV MOTOR_SHADOW, 0AAH

    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV TI_SP, SP
    CALL INIT_8255
    MOV TI_AX, AX
    MOV TI_BX, BX
    MOV TI_CX, CX
    MOV TI_DX, DX
    MOV TI_SP2, SP

; ---------- test 1: 8255 #1 control word = 90H ----------
    MOV DX, 0FFE6H
    IN AL, DX
    MOV TI_VAL, AL
    MOV DX, OFFSET TI_M1
    CALL TI_TEXT
    CMP TI_VAL, 90H
    JNE TI_F1
    CALL TI_PASS
    JMP TI_E1
TI_F1:
    CALL TI_FAIL
TI_E1:

; ---------- test 2: 8255 #2 control word = 89H ----------
    MOV DX, 0FFE7H
    IN AL, DX
    MOV TI_VAL, AL
    MOV DX, OFFSET TI_M2
    CALL TI_TEXT
    CMP TI_VAL, 89H
    JNE TI_F2
    CALL TI_PASS
    JMP TI_E2
TI_F2:
    CALL TI_FAIL
TI_E2:

; ---------- test 3: 8255 #1 Port C = 07H (CS1, CS2, WR high) ----------
    MOV DX, 0FFE4H
    IN AL, DX
    MOV TI_VAL, AL
    MOV DX, OFFSET TI_M3
    CALL TI_TEXT
    CMP TI_VAL, 07H
    JNE TI_F3
    CALL TI_PASS
    JMP TI_E3
TI_F3:
    CALL TI_FAIL
TI_E3:

; ---------- test 4: motor port = 00H, and MOTOR_SHADOW = 0 ----------
    MOV DX, 0FFE1H
    IN AL, DX
    MOV TI_VAL, AL
    MOV DX, OFFSET TI_M4
    CALL TI_TEXT
    CMP TI_VAL, 00H
    JNE TI_F4
    CMP MOTOR_SHADOW, 0
    JNE TI_F4
    CALL TI_PASS
    JMP TI_E4
TI_F4:
    CALL TI_FAIL
TI_E4:

; ---------- test 5: LED port = 01H (green on, siren off) ----------
    MOV DX, 0FFE3H
    IN AL, DX
    MOV TI_VAL, AL
    MOV DX, OFFSET TI_M5
    CALL TI_TEXT
    CMP TI_VAL, 01H
    JNE TI_F5
    CALL TI_PASS
    JMP TI_E5
TI_F5:
    CALL TI_FAIL
TI_E5:

; ---------- test 6: registers and stack ----------
    MOV AX, TI_SP2
    MOV TI_TMP, AX
    MOV AX, TI_SP
    SUB TI_TMP, AX
    MOV DX, OFFSET TI_M6
    CALL TI_TEXT
    CMP TI_AX, 1111H
    JNE TI_F6
    CMP TI_BX, 2222H
    JNE TI_F6
    CMP TI_CX, 3333H
    JNE TI_F6
    CMP TI_DX, 4444H
    JNE TI_F6
    CMP TI_TMP, 0
    JNE TI_F6
    CALL TI_PASS
    JMP TI_E6
TI_F6:
    CALL TI_FAIL
TI_E6:
    HLT

TI_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TI_TEXT ENDP

TI_PASS PROC
    MOV DX, OFFSET TI_OK
    CALL TI_TEXT
    RET
TI_PASS ENDP

TI_FAIL PROC
    MOV DX, OFFSET TI_NG
    CALL TI_TEXT
    RET
TI_FAIL ENDP

INCLUDE "..\init_8255.asm"
INCLUDE "..\vars.inc"

TI_VAL DB 0
TI_AX  DW 0
TI_BX  DW 0
TI_CX  DW 0
TI_DX  DW 0
TI_SP  DW 0
TI_SP2 DW 0
TI_TMP DW 0
TI_M1  DB "1 8255 #1 control word 90H    : $"
TI_M2  DB "2 8255 #2 control word 89H    : $"
TI_M3  DB "3 Port C start value 07H      : $"
TI_M4  DB "4 motors off, MOTOR_SHADOW 0  : $"
TI_M5  DB "5 green LED on, siren off     : $"
TI_M6  DB "6 registers and stack same    : $"
TI_OK   DB "PASS", 13, 10, "$"
TI_NG   DB "FAIL", 13, 10, "$"
