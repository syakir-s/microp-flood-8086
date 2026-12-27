; Full flood test for MAIN_LOOP (test only, not part of the main program)
; Runs 57 ticks by itself: one storm, one flash flood, override, both sensor faults.
; It plays the part of TIMER_ISR: new U and D, CALC_RATE_ETA, then TICK = 1.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV STATE, 0
    MOV STATE_PREV, 0FFH
    MOV GATE_POS, 0         ; floodgate open
    MOV DIV_POS, 1          ; diversion closed
    MOV GATE_JAM, 0
    MOV REC_CNT, 0
    MOV U_PREV, 66
    MOV FT_PTR, OFFSET FT_TABLE
    MOV FT_NO, 0
    MOV FT_BAD, 0
    CALL FT_LOAD
    JMP MAIN_LOOP

INCLUDE "..\main_loop.asm"
INCLUDE "..\state_machine.asm"
INCLUDE "..\calc_rate_eta.asm"

; ---------- load one row, then do the timer's job ----------
FT_LOAD PROC
    MOV SI, FT_PTR
    MOV AL, [SI]
    MOV U, AL
    MOV AL, [SI+1]
    MOV D, AL
    MOV AL, [SI+2]
    MOV FAULT_U, AL
    MOV AL, [SI+3]
    MOV FAULT_D, AL
    MOV AL, [SI+4]
    MOV OVRIDE, AL
    CALL CALC_RATE_ETA
    MOV TICK, 1
    RET
FT_LOAD ENDP

; ---------- stubs ----------
GATE_MOVE PROC              ; pretends the gate reaches its target
    CMP AL, 0
    JNE FT_DIV
    MOV GATE_POS, AH
    RET
FT_DIV:
    MOV DIV_POS, AH
    RET
GATE_MOVE ENDP

READ_KEY PROC               ; no key pressed
    STC
    RET
READ_KEY ENDP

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
    MOV SI, FT_PTR
    MOV BL, FT_NO
    MOV BH, 0
    INC FT_NO

    MOV AL, STATE
    MOV FT_GOT_S[BX], AL
    CMP AL, [SI+5]
    JNE FT_WRONG
    MOV AL, GATE_POS
    CMP AL, [SI+6]
    JNE FT_WRONG
    MOV AL, DIV_POS
    CMP AL, [SI+7]
    JE FT_NEXT

FT_WRONG:
    CMP FT_BAD, 0           ; keep only the first wrong tick
    JNE FT_NEXT
    MOV AL, FT_NO
    MOV FT_BAD, AL

FT_NEXT:
    MOV AL, GATE_POS
    MOV FT_GOT_G[BX], AL
    MOV AL, DIV_POS
    MOV FT_GOT_D[BX], AL
    ADD FT_PTR, 8
    CMP FT_NO, 57
    JE FT_DONE
    CALL FT_LOAD
    RET
FT_DONE:
    JMP FT_REPORT
SHOW_7SEG ENDP

; ---------- report ----------
FT_REPORT:
    MOV DX, OFFSET FT_M1
    CALL FT_TEXT
    MOV SI, OFFSET FT_GOT_S
    MOV DI, 1
    CALL FT_LINE
    MOV DX, OFFSET FT_M2
    CALL FT_TEXT
    MOV SI, OFFSET FT_TABLE + 5
    MOV DI, 8
    CALL FT_LINE
    MOV DX, OFFSET FT_M3
    CALL FT_TEXT
    MOV SI, OFFSET FT_GOT_G
    MOV DI, 1
    CALL FT_LINE
    MOV DX, OFFSET FT_M4
    CALL FT_TEXT
    MOV SI, OFFSET FT_TABLE + 6
    MOV DI, 8
    CALL FT_LINE
    MOV DX, OFFSET FT_M5
    CALL FT_TEXT
    MOV SI, OFFSET FT_GOT_D
    MOV DI, 1
    CALL FT_LINE
    MOV DX, OFFSET FT_M6
    CALL FT_TEXT
    MOV SI, OFFSET FT_TABLE + 7
    MOV DI, 8
    CALL FT_LINE

    CMP FT_BAD, 0
    JNE FT_FAIL
    MOV DX, OFFSET FT_OK
    CALL FT_TEXT
    HLT
FT_FAIL:
    MOV DX, OFFSET FT_NG
    CALL FT_TEXT
    MOV AL, FT_BAD
    MOV AH, 0
    MOV BL, 10
    DIV BL
    MOV BX, AX
    MOV DL, BL
    ADD DL, 30H
    MOV AH, 2
    INT 21H
    MOV DL, BH
    ADD DL, 30H
    MOV AH, 2
    INT 21H
    HLT

FT_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
FT_TEXT ENDP

FT_LINE PROC                ; print 57 digits from SI, step DI
    MOV CX, 57
FT_LINE_1:
    MOV DL, [SI]
    ADD DL, 30H
    MOV AH, 2
    INT 21H
    ADD SI, DI
    LOOP FT_LINE_1
    RET
FT_LINE ENDP

; ---------- data ----------
INCLUDE "..\vars.inc"

FT_PTR   DW 0
FT_NO    DB 0
FT_BAD   DB 0
FT_GOT_S DB 57 DUP(0)
FT_GOT_G DB 57 DUP(0)
FT_GOT_D DB 57 DUP(0)
FT_M1    DB "STATE got  $"
FT_M2    DB 13, 10, "STATE want $"
FT_M3    DB 13, 10, 13, 10, "FLOOD got  $"
FT_M4    DB 13, 10, "FLOOD want $"
FT_M5    DB 13, 10, 13, 10, "DIVER got  $"
FT_M6    DB 13, 10, "DIVER want $"
FT_OK    DB 13, 10, 13, 10, "PASS: all 57 ticks$"
FT_NG    DB 13, 10, 13, 10, "FAIL: first wrong tick = $"

; inputs: U, D, FAULT_U, FAULT_D, OVRIDE   expected: STATE, floodgate, diversion
; gates: 0 open, 1 closed, 2 partial
FT_TABLE:
    DB  66,  40, 0, 0, 0, 0, 0, 1   ;  1 calm
    DB  68,  40, 0, 0, 0, 0, 0, 1   ;  2
    DB  70,  40, 0, 0, 0, 0, 0, 1   ;  3
    DB  72,  40, 0, 0, 0, 1, 0, 1   ;  4 U > 70: Watch
    DB  74,  42, 0, 0, 0, 1, 0, 1   ;  5
    DB  76,  42, 0, 0, 0, 1, 0, 1   ;  6
    DB  78,  44, 0, 0, 0, 1, 0, 1   ;  7
    DB  80,  45, 0, 0, 0, 2, 0, 1   ;  8 ETA = 15: Pre-close
    DB  85,  50, 0, 0, 0, 3, 1, 1   ;  9 floodgate shut: Gate closed
    DB  95,  60, 0, 0, 0, 3, 1, 1   ; 10
    DB 120, 100, 0, 0, 0, 4, 1, 1   ; 11 PEAK > 180: Overflow
    DB 140, 150, 0, 0, 0, 4, 1, 0   ; 12 diversion opens
    DB 150, 185, 0, 0, 0, 5, 2, 0   ; 13 D >= 180: Gate protect, partial lift
    DB 150, 182, 0, 0, 0, 5, 2, 0   ; 14
    DB 145, 175, 0, 0, 0, 5, 2, 0   ; 15
    DB 140, 165, 0, 0, 0, 3, 2, 0   ; 16 D < 170: Gate closed
    DB 135, 160, 0, 0, 0, 3, 1, 1   ; 17 both gates shut
    DB 110, 140, 0, 0, 0, 3, 1, 1   ; 18
    DB  90, 120, 0, 0, 0, 3, 1, 1   ; 19
    DB  69, 110, 0, 0, 0, 3, 1, 1   ; 20 calm 1
    DB  72, 105, 0, 0, 0, 3, 1, 1   ; 21 not calm: count back to 0
    DB  68, 100, 0, 0, 0, 3, 1, 1   ; 22 calm 1
    DB  66,  95, 0, 0, 0, 3, 1, 1   ; 23 calm 2
    DB  64,  90, 0, 0, 0, 3, 1, 1   ; 24 calm 3
    DB  62,  85, 0, 0, 0, 3, 1, 1   ; 25 calm 4
    DB  60,  80, 0, 0, 0, 6, 1, 1   ; 26 calm 5: Recovery
    DB  58,  75, 0, 0, 0, 0, 0, 1   ; 27 floodgate opens: Normal
    DB  55,  70, 0, 0, 0, 0, 0, 1   ; 28
    DB  90,  70, 0, 0, 0, 2, 0, 1   ; 29 flash flood: skips Watch
    DB  90,  70, 0, 0, 0, 3, 1, 1   ; 30 Gate closed
    DB  60,  65, 0, 0, 0, 3, 1, 1   ; 31 calm 1
    DB  60,  65, 0, 0, 0, 3, 1, 1   ; 32 calm 2
    DB  60,  65, 0, 0, 0, 3, 1, 1   ; 33 calm 3
    DB  60,  65, 0, 0, 0, 3, 1, 1   ; 34 calm 4
    DB  60,  65, 0, 0, 0, 6, 1, 1   ; 35 calm 5: Recovery
    DB  60,  65, 0, 0, 0, 0, 0, 1   ; 36 Normal
    DB  50,  65, 0, 0, 1, 9, 0, 1   ; 37 button on: Override
    DB  50,  65, 0, 0, 1, 9, 0, 1   ; 38
    DB  50,  65, 0, 0, 0, 1, 0, 1   ; 39 button off: Watch
    DB  50,  65, 0, 0, 0, 0, 0, 1   ; 40 Normal
    DB  50,  65, 1, 0, 0, 7, 0, 1   ; 41 upstream sensor fails: Fault local
    DB  50, 120, 1, 0, 0, 7, 1, 1   ; 42 D > 100: floodgate shuts
    DB  50, 120, 1, 0, 0, 7, 1, 1   ; 43
    DB  50,  90, 0, 0, 0, 7, 1, 1   ; 44 sensors OK 1
    DB  50,  90, 0, 0, 0, 7, 1, 1   ; 45 sensors OK 2
    DB  50,  90, 0, 0, 0, 7, 1, 1   ; 46 sensors OK 3
    DB  50,  90, 0, 0, 0, 7, 1, 1   ; 47 sensors OK 4
    DB  50,  90, 0, 0, 0, 6, 1, 1   ; 48 sensors OK 5: Recovery
    DB  50,  90, 0, 0, 0, 0, 0, 1   ; 49 Normal
    DB  50,  90, 0, 1, 0, 8, 1, 1   ; 50 gate sensor fails: Fail-safe, shuts
    DB  50,  90, 0, 1, 0, 8, 1, 1   ; 51
    DB  50,  90, 0, 0, 0, 8, 1, 1   ; 52 sensors OK 1
    DB  50,  90, 0, 0, 0, 8, 1, 1   ; 53 sensors OK 2
    DB  50,  90, 0, 0, 0, 8, 1, 1   ; 54 sensors OK 3
    DB  50,  90, 0, 0, 0, 8, 1, 1   ; 55 sensors OK 4
    DB  50,  90, 0, 0, 0, 6, 1, 1   ; 56 sensors OK 5: Recovery
    DB  50,  90, 0, 0, 0, 0, 0, 1   ; 57 Normal
