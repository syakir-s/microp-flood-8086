
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

GATE_HOME PROC

    PUSH AX

    ; Move floodgate to OPEN position
    MOV AL, FLOODGATE
    MOV AH, GATE_OPEN

    CALL GATE_MOVE

    ; Move diversion gate to CLOSED position
    MOV AL, DIVGATE
    MOV AH, GATE_CLOSED

    CALL GATE_MOVE

    POP AX

    RET

GATE_HOME ENDP


