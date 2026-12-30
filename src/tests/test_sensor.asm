; Test for SENSOR_CHECK (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; The READ_ADC here is a stub: it returns the next reading from TC_ROWS.
; Rows follow Nah's revision list (RAW is saved before the jump check, MAX_JUMP = 30).
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV HAS_U, 0
    MOV HAS_D, 0
    MOV TC_REGS, 0
    MOV TC_NUM, 31H         ; "1"
    MOV TC_PTR, OFFSET TC_ROWS

TC_NEXT:
    MOV TC_CALLS, 0
    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV DI, 6666H
    MOV TC_SP, SP
    CALL SENSOR_CHECK
    CMP TC_SP, SP
    JNE TC_CHANGED
    CMP AX, 1111H
    JNE TC_CHANGED
    CMP BX, 2222H
    JNE TC_CHANGED
    CMP CX, 3333H
    JNE TC_CHANGED
    CMP DX, 4444H
    JNE TC_CHANGED
    CMP SI, 5555H
    JNE TC_CHANGED
    CMP DI, 6666H
    JE TC_SHOW
TC_CHANGED:
    MOV TC_REGS, 1

TC_SHOW:
    MOV DX, OFFSET TC_M1
    CALL TC_TEXT
    MOV DL, TC_NUM
    MOV AH, 2
    INT 21H
    MOV DX, OFFSET TC_M2
    CALL TC_TEXT

    MOV SI, TC_PTR
    CMP TC_CALLS, 2         ; both sensors read once
    JNE TC_BAD
    MOV AL, [SI+2]
    CMP U, AL
    JNE TC_BAD
    MOV AL, [SI+3]
    CMP FAULT_U, AL
    JNE TC_BAD
    MOV AL, [SI+4]
    CMP RAW_U, AL
    JNE TC_BAD
    MOV AL, [SI+7]
    CMP D, AL
    JNE TC_BAD
    MOV AL, [SI+8]
    CMP FAULT_D, AL
    JNE TC_BAD
    MOV AL, [SI+9]
    CMP RAW_D, AL
    JNE TC_BAD
    CALL TC_PASS
    JMP TC_ROWEND
TC_BAD:
    CALL TC_FAIL
TC_ROWEND:
    INC TC_NUM
    ADD TC_PTR, 10
    CMP TC_PTR, OFFSET TC_END
    JE TC_LAST
    JMP TC_NEXT

TC_LAST:
    MOV DX, OFFSET TC_M3
    CALL TC_TEXT
    CMP TC_REGS, 0
    JNE TC_F3
    CALL TC_PASS
    HLT
TC_F3:
    CALL TC_FAIL
    HLT

; ---------- stub: AL = 1 upstream, 2 gate ----------
READ_ADC PROC
    PUSH SI
    INC TC_CALLS
    MOV SI, TC_PTR
    CMP AL, 1
    JE TC_GIVE
    ADD SI, 5
TC_GIVE:
    MOV AL, [SI]
    CMP BYTE PTR [SI+1], 1
    JE TC_LATE
    POP SI
    CLC
    RET
TC_LATE:
    POP SI
    STC
    RET
READ_ADC ENDP

TC_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TC_TEXT ENDP

TC_PASS PROC
    MOV DX, OFFSET TC_OK
    CALL TC_TEXT
    RET
TC_PASS ENDP

TC_FAIL PROC
    MOV DX, OFFSET TC_NG
    CALL TC_TEXT
    RET
TC_FAIL ENDP

INCLUDE "..\sensor_check.asm"
INCLUDE "..\vars.inc"

TC_CALLS DB 0
TC_REGS  DB 0
TC_NUM   DB 0
TC_PTR   DW 0
TC_SP    DW 0
TC_M1    DB "row $"
TC_M2    DB " U and D as expected      : $"
TC_M3    DB "registers and stack same       : $"
TC_OK   DB "PASS", 13, 10, "$"
TC_NG   DB "FAIL", 13, 10, "$"

;  upstream sensor              gate sensor
;  gives,CF, U,FAULT_U,RAW_U    gives,CF, D,FAULT_D,RAW_D
TC_ROWS DB 100, 0, 100, 0, 100,    50, 0,  50, 0,  50   ; 1 first reading of both
    DB 120, 0, 120, 0, 120,    60, 0,  60, 0,  60   ; 2 small change
    DB 160, 0, 120, 1, 160,    55, 0,  55, 0,  55   ; 3 U jumps 40: fault, D falls 5: OK
    DB 125, 0, 120, 1, 125,    20, 0,  55, 1,  20   ; 4 U and D both fall 35: faults
    DB 125, 1, 120, 1, 125,    25, 0,  25, 0,  25   ; 5 U timeout, D recovers
    DB   0, 0, 120, 1, 125,    25, 1,  25, 1,  25   ; 6 U reads 0, D timeout
    DB 255, 0, 120, 1, 125,     0, 0,  25, 1,  25   ; 7 U reads 255, D reads 0
    DB 100, 0, 100, 0, 100,    55, 0,  55, 0,  55   ; 8 U falls 25, D rises exactly 30: OK
    DB 131, 0, 100, 1, 131,   255, 0,  55, 1,  55   ; 9 U rises 31: fault, D reads 255
TC_END  DB 0
