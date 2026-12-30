; Test for READ_ADC (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; EMU8086 has no ADC0804, but it remembers the last value sent to a port,
; so an OUT to Port A plays the reading and an OUT to PORT_ADC_C plays INTR1 / INTR2.
; INTR is low (0) when the ADC is ready.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV TA_REGS, 0

; ---------- test 1: upstream, ready, reading 66 ----------
    MOV TA_ID, 1
    MOV TA_INTR, INTR2_MASK
    MOV TA_DATA, 66
    CALL TA_RUN
    MOV DX, OFFSET TA_M1
    CALL TA_TEXT
    CMP TA_CF, 0
    JNE TA_F1
    CMP TA_AL, 66
    JNE TA_F1
    CMP TA_CS, CS1_HIGH
    JNE TA_F1
    CALL TA_PASS
    JMP TA_E1
TA_F1:
    CALL TA_FAIL
TA_E1:

; ---------- test 2: gate, ready, reading 200 ----------
    MOV TA_ID, 2
    MOV TA_INTR, INTR1_MASK
    MOV TA_DATA, 200
    CALL TA_RUN
    MOV DX, OFFSET TA_M2
    CALL TA_TEXT
    CMP TA_CF, 0
    JNE TA_F2
    CMP TA_AL, 200
    JNE TA_F2
    CMP TA_CS, CS2_HIGH
    JNE TA_F2
    CALL TA_PASS
    JMP TA_E2
TA_F2:
    CALL TA_FAIL
TA_E2:

; ---------- test 3: smallest reading 0 ----------
    MOV TA_ID, 1
    MOV TA_INTR, 0
    MOV TA_DATA, 0
    CALL TA_RUN
    MOV DX, OFFSET TA_M3
    CALL TA_TEXT
    CMP TA_CF, 0
    JNE TA_F3
    CMP TA_AL, 0
    JNE TA_F3
    CALL TA_PASS
    JMP TA_E3
TA_F3:
    CALL TA_FAIL
TA_E3:

; ---------- test 4: biggest reading 255 ----------
    MOV TA_ID, 2
    MOV TA_INTR, 0
    MOV TA_DATA, 255
    CALL TA_RUN
    MOV DX, OFFSET TA_M4
    CALL TA_TEXT
    CMP TA_CF, 0
    JNE TA_F4
    CMP TA_AL, 255
    JNE TA_F4
    CALL TA_PASS
    JMP TA_E4
TA_F4:
    CALL TA_FAIL
TA_E4:

; ---------- test 5: upstream not ready, must time out (slow) ----------
    MOV TA_ID, 1
    MOV TA_INTR, INTR1_MASK
    MOV TA_DATA, 66
    CALL TA_RUN
    MOV DX, OFFSET TA_M5
    CALL TA_TEXT
    CMP TA_CF, 1
    JNE TA_F5
    CMP TA_CS, CS1_HIGH
    JNE TA_F5
    CALL TA_PASS
    JMP TA_E5
TA_F5:
    CALL TA_FAIL
TA_E5:

; ---------- test 6: gate not ready, must time out (slow) ----------
    MOV TA_ID, 2
    MOV TA_INTR, INTR2_MASK
    MOV TA_DATA, 200
    CALL TA_RUN
    MOV DX, OFFSET TA_M6
    CALL TA_TEXT
    CMP TA_CF, 1
    JNE TA_F6
    CMP TA_CS, CS2_HIGH
    JNE TA_F6
    CALL TA_PASS
    JMP TA_E6
TA_F6:
    CALL TA_FAIL
TA_E6:

; ---------- test 7: registers and stack, all 6 calls ----------
    MOV DX, OFFSET TA_M7
    CALL TA_TEXT
    CMP TA_REGS, 0
    JNE TA_F7
    CALL TA_PASS
    JMP TA_E7
TA_F7:
    CALL TA_FAIL
TA_E7:
    HLT

; ---------- set the ports, call READ_ADC once, save the result ----------
TA_RUN PROC
    MOV DX, PORT_ADC_A
    MOV AL, TA_DATA
    OUT DX, AL
    MOV DX, PORT_ADC_C
    MOV AL, TA_INTR
    OUT DX, AL
    MOV TA_CF, 0
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV DI, 6666H
    MOV TA_SP, SP
    MOV AL, TA_ID
    CALL READ_ADC
    JNC TA_NOCF
    MOV TA_CF, 1
TA_NOCF:
    MOV TA_AL, AL
    CMP TA_SP, SP
    JNE TA_CHANGED
    CMP BX, 2222H
    JNE TA_CHANGED
    CMP CX, 3333H
    JNE TA_CHANGED
    CMP DX, 4444H
    JNE TA_CHANGED
    CMP SI, 5555H
    JNE TA_CHANGED
    CMP DI, 6666H
    JNE TA_CHANGED
    JMP TA_LAST
TA_CHANGED:
    MOV TA_REGS, 1
TA_LAST:
    MOV DX, PORT_ADC_CW     ; last value sent = CS back to high
    IN AL, DX
    MOV TA_CS, AL
    RET
TA_RUN ENDP

TA_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TA_TEXT ENDP

TA_PASS PROC
    MOV DX, OFFSET TA_OK
    CALL TA_TEXT
    RET
TA_PASS ENDP

TA_FAIL PROC
    MOV DX, OFFSET TA_NG
    CALL TA_TEXT
    RET
TA_FAIL ENDP

INCLUDE "..\read_adc.asm"
INCLUDE "..\vars.inc"

TA_ID   DB 0
TA_INTR DB 0
TA_DATA DB 0
TA_AL   DB 0
TA_CF   DB 0
TA_CS   DB 0
TA_REGS DB 0
TA_SP   DW 0
TA_M1   DB "1 upstream reading 66         : $"
TA_M2   DB "2 gate reading 200            : $"
TA_M3   DB "3 reading 0                   : $"
TA_M4   DB "4 reading 255                 : $"
TA_M5   DB "5 upstream timeout, CF = 1    : $"
TA_M6   DB "6 gate timeout, CF = 1        : $"
TA_M7   DB "7 registers and stack same    : $"
TA_OK   DB "PASS", 13, 10, "$"
TA_NG   DB "FAIL", 13, 10, "$"
