; Test for GATE_MOVE and GATE_HOME (test only, not part of the main program)
; Put this file in src\tests and the routines in src.
; EMU8086 has no motors or limit switches. The test writes the switch
; pattern to Port C first (0 = pressed). The switches cannot change during a
; move here, so "gate moves, then reaches the switch" still needs the model.
; There are delays inside, so set the step delay to 0 ms and wait a little.
INCLUDE "..\defs.inc"

ORG 100H

START:

; ---------- test 1 floodgate already closed ----------
    MOV AL, 0FEH
    CALL GT_SETUP
    MOV AL, 0
    MOV AH, 1
    CALL GT_CALL
    MOV DX, OFFSET GT_M1
    CALL GT_TEXT
    CMP GATE_POS, 1
    JNE GT_F1
    CMP DIV_POS, 9
    JNE GT_F1
    CMP GATE_JAM, 0
    JNE GT_F1
    CMP GT_CF, 0
    JNE GT_F1
    CALL GT_PASS
    JMP GT_E1
GT_F1:
    CALL GT_FAIL
GT_E1:

; ---------- test 2 floodgate already open ----------
    MOV AL, 0FDH
    CALL GT_SETUP
    MOV AL, 0
    MOV AH, 0
    CALL GT_CALL
    MOV DX, OFFSET GT_M2
    CALL GT_TEXT
    CMP GATE_POS, 0
    JNE GT_F2
    CMP DIV_POS, 9
    JNE GT_F2
    CMP GATE_JAM, 0
    JNE GT_F2
    CMP GT_CF, 0
    JNE GT_F2
    CALL GT_PASS
    JMP GT_E2
GT_F2:
    CALL GT_FAIL
GT_E2:

; ---------- test 3 diversion gate already closed ----------
    MOV AL, 0FBH
    CALL GT_SETUP
    MOV AL, 1
    MOV AH, 1
    CALL GT_CALL
    MOV DX, OFFSET GT_M3
    CALL GT_TEXT
    CMP DIV_POS, 1
    JNE GT_F3
    CMP GATE_POS, 9
    JNE GT_F3
    CMP GATE_JAM, 0
    JNE GT_F3
    CMP GT_CF, 0
    JNE GT_F3
    CALL GT_PASS
    JMP GT_E3
GT_F3:
    CALL GT_FAIL
GT_E3:

; ---------- test 4 diversion gate already open ----------
    MOV AL, 0F7H
    CALL GT_SETUP
    MOV AL, 1
    MOV AH, 0
    CALL GT_CALL
    MOV DX, OFFSET GT_M4
    CALL GT_TEXT
    CMP DIV_POS, 0
    JNE GT_F4
    CMP GATE_POS, 9
    JNE GT_F4
    CMP GATE_JAM, 0
    JNE GT_F4
    CMP GT_CF, 0
    JNE GT_F4
    CALL GT_PASS
    JMP GT_E4
GT_F4:
    CALL GT_FAIL
GT_E4:

; ---------- test 5 floodgate partial, no jam ----------
    MOV AL, 0FFH
    CALL GT_SETUP
    MOV AL, 0
    MOV AH, 2
    CALL GT_CALL
    MOV DX, OFFSET GT_M5
    CALL GT_TEXT
    CMP GATE_POS, 2
    JNE GT_F5
    CMP DIV_POS, 9
    JNE GT_F5
    CMP GATE_JAM, 0
    JNE GT_F5
    CMP GT_CF, 0
    JNE GT_F5
    CALL GT_PASS
    JMP GT_E5
GT_F5:
    CALL GT_FAIL
GT_E5:

; ---------- test 6 floodgate jam ----------
    MOV AL, 0FFH
    CALL GT_SETUP
    MOV AL, 0
    MOV AH, 1
    CALL GT_CALL
    MOV DX, OFFSET GT_M6
    CALL GT_TEXT
    CMP GATE_POS, 9
    JNE GT_F6
    CMP GATE_JAM, 1
    JNE GT_F6
    CMP GT_CF, 1
    JNE GT_F6
    CALL GT_PASS
    JMP GT_E6
GT_F6:
    CALL GT_FAIL
GT_E6:

; ---------- test 7 diversion gate jam ----------
    MOV AL, 0FFH
    CALL GT_SETUP
    MOV AL, 1
    MOV AH, 0
    CALL GT_CALL
    MOV DX, OFFSET GT_M7
    CALL GT_TEXT
    CMP DIV_POS, 9
    JNE GT_F7
    CMP GATE_JAM, 1
    JNE GT_F7
    CMP GT_CF, 1
    JNE GT_F7
    CALL GT_PASS
    JMP GT_E7
GT_F7:
    CALL GT_FAIL
GT_E7:

; ---------- test 8: own coils off, other gate unchanged (all 7 moves) ----------
    MOV DX, OFFSET GT_M8
    CALL GT_TEXT
    CMP GT_COIL, 0
    JNE GT_F8
    CALL GT_PASS
    JMP GT_E8
GT_F8:
    CALL GT_FAIL
GT_E8:

; ---------- test 9: registers and stack (all 7 moves) ----------
    MOV DX, OFFSET GT_M9
    CALL GT_TEXT
    CMP GT_BAD, 0
    JNE GT_F9
    CALL GT_PASS
    JMP GT_E9
GT_F9:
    CALL GT_FAIL
GT_E9:

; ---------- test 10: GATE_HOME ----------
    MOV AL, 0F9H            ; floodgate open and diversion closed pressed
    CALL GT_SETUP
    MOV GT_BAD, 0
    MOV GT_ROUT, OFFSET GATE_HOME
    MOV AX, 1234H
    CALL GT_CALL
    MOV DX, OFFSET GT_M10
    CALL GT_TEXT
    CMP GATE_POS, 0
    JNE GT_F10
    CMP DIV_POS, 1
    JNE GT_F10
    CMP GATE_JAM, 0
    JNE GT_F10
    CMP GT_BAD, 0
    JNE GT_F10
    CALL GT_PASS
    JMP GT_E10
GT_F10:
    CALL GT_FAIL
GT_E10:
    HLT

GT_SETUP PROC               ; AL = switches (0 = pressed)
    MOV DX, PORT_SWITCH
    OUT DX, AL
    MOV GATE_POS, 9
    MOV DIV_POS, 9
    MOV GATE_JAM, 0
    MOV MOTOR_SHADOW, 99H   ; both motors have a coil on
    RET
GT_SETUP ENDP

GT_CALL PROC                ; call GT_ROUT, check registers, CF and coils
    MOV GT_AX, AX
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV DI, 6666H
    MOV BP, 7777H
    MOV GT_SP, SP
    CALL WORD PTR GT_ROUT
    MOV GT_CF, 0
    JNC GT_NOCARRY
    MOV GT_CF, 1
GT_NOCARRY:
    CMP SP, GT_SP
    JNE GT_WRONG
    CMP AX, GT_AX
    JNE GT_WRONG
    CMP BX, 2222H
    JNE GT_WRONG
    CMP CX, 3333H
    JNE GT_WRONG
    CMP DX, 4444H
    JNE GT_WRONG
    CMP SI, 5555H
    JNE GT_WRONG
    CMP DI, 6666H
    JNE GT_WRONG
    CMP BP, 7777H
    JE GT_COILS
GT_WRONG:
    MOV GT_BAD, 1
    MOV SP, GT_SP
GT_COILS:
    MOV BL, 90H             ; floodgate moved: only its coils go off
    CMP BYTE PTR GT_AX, 0
    JE GT_WANT
    MOV BL, 09H             ; diversion gate moved
GT_WANT:
    MOV DX, PORT_MOTOR
    IN AL, DX
    CMP AL, BL
    JNE GT_COILBAD
    CMP MOTOR_SHADOW, BL
    JE GT_COILOK
GT_COILBAD:
    MOV GT_COIL, 1
GT_COILOK:
    RET
GT_CALL ENDP

GT_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
GT_TEXT ENDP

GT_PASS PROC
    MOV DX, OFFSET GT_OK
    CALL GT_TEXT
    RET
GT_PASS ENDP

GT_FAIL PROC
    MOV DX, OFFSET GT_NG
    CALL GT_TEXT
    RET
GT_FAIL ENDP

INCLUDE "..\gate_move.asm"

INCLUDE "..\gate_home.asm"

INCLUDE "..\vars.inc"

GT_ROUT DW OFFSET GATE_MOVE
GT_AX   DW 0
GT_SP   DW 0
GT_CF   DB 0
GT_BAD  DB 0
GT_COIL DB 0
GT_M1   DB "1 floodgate already closed     : $"
GT_M2   DB "2 floodgate already open       : $"
GT_M3   DB "3 diversion gate already closed: $"
GT_M4   DB "4 diversion gate already open  : $"
GT_M5   DB "5 floodgate partial, no jam    : $"
GT_M6   DB "6 floodgate jam                : $"
GT_M7   DB "7 diversion gate jam           : $"
GT_M8   DB "8 own coils off, other kept    : $"
GT_M9   DB "9 registers kept               : $"
GT_M10   DB "10 GATE_HOME sets both gates   : $"
GT_OK   DB "PASS", 13, 10, "$"
GT_NG   DB "FAIL", 13, 10, "$"
