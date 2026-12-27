; Test harness for ENTRY_OUTPUTS (not part of main program)
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV STATE_PREV, 0
    MOV REC_CNT, 4
    MOV D, 100
    ; --- change these 4 values for each test ---
    MOV STATE, 0
    MOV GATE_POS, 0
    MOV DIV_POS, 0
    MOV GATE_JAM, 0
    MOV FAULT_U, 0
    MOV FAULT_D, 0
    MOV OVRIDE, 1
    MOV U, 50
    MOV ETA, 255
    MOV TICK, 1 
    MOV PEAK, 200

    JMP MAIN_LOOP

INCLUDE "..\main_loop.asm"
INCLUDE "..\state_machine.asm"
INCLUDE "..\calc_rate_eta.asm"

; ---------- stubs ----------
GATE_MOVE PROC
    INC MOVE_COUNT
    MOV LAST_GATE, AL
    MOV LAST_TARGET, AH
    RET
GATE_MOVE ENDP

SET_OUTPUTS PROC
    RET
SET_OUTPUTS ENDP

LCD_SHOW PROC
    RET
LCD_SHOW ENDP

SEND_STATUS PROC
    HLT
    RET 
SEND_STATUS ENDP

SHOW_7SEG PROC
    RET
SHOW_7SEG ENDP


; ---------- data ----------
INCLUDE "..\vars.inc"
MOVE_COUNT  DB 0
LAST_GATE   DB 0FFH
LAST_TARGET DB 0FFH