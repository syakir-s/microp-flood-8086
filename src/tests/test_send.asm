; Test for SEND_STATUS (test only, not part of the main program)
; Put this file in src\tests and the routine in src.
; EMU8086 has no 8251 (serial), but it remembers the last value sent to a port,
; so an OUT to PORT_UART_CMD plays TxRDY (bit 0).
; It uses the real bin_to_dec.asm.
INCLUDE "..\defs.inc"

ORG 100H

START:
    MOV TM_REGS, 0

; ---------- test 1: normal message ----------
    MOV STATE, ST_GATE_CLOSED
    MOV U, 150
    MOV D, 90
    MOV ETA, 12
    MOV ETA_SHOW, 12
    MOV LINK_LOST, 1        ; must go back to 0
    MOV TM_STAT, 01H        ; TxRDY = 1
    MOV TM_WANT, OFFSET TM_T1
    CALL TM_RUN
    MOV DX, OFFSET TM_M1
    CALL TM_TEXT
    CMP TM_SAME, 1
    JNE TM_F1
    CMP TM_LAST, 10
    JNE TM_F1
    CMP LINK_LOST, 0
    JNE TM_F1
    CALL TM_PASS
    JMP TM_E1
TM_F1:
    CALL TM_FAIL
TM_E1:

; ---------- test 2: no ETA, shows --- ----------
    MOV STATE, ST_NORMAL
    MOV U, 0
    MOV D, 5
    MOV ETA, MAX
    MOV ETA_SHOW, 12
    MOV LINK_LOST, 1        ; must go back to 0
    MOV TM_STAT, 01H        ; TxRDY = 1
    MOV TM_WANT, OFFSET TM_T2
    CALL TM_RUN
    MOV DX, OFFSET TM_M2
    CALL TM_TEXT
    CMP TM_SAME, 1
    JNE TM_F2
    CMP TM_LAST, 10
    JNE TM_F2
    CMP LINK_LOST, 0
    JNE TM_F2
    CALL TM_PASS
    JMP TM_E2
TM_F2:
    CALL TM_FAIL
TM_E2:

; ---------- test 3: longest message ----------
    MOV STATE, ST_GATE_PROTECT
    MOV U, 255
    MOV D, 255
    MOV ETA, 200
    MOV ETA_SHOW, 0FFFFH
    MOV LINK_LOST, 1        ; must go back to 0
    MOV TM_STAT, 01H        ; TxRDY = 1
    MOV TM_WANT, OFFSET TM_T3
    CALL TM_RUN
    MOV DX, OFFSET TM_M3
    CALL TM_TEXT
    CMP TM_SAME, 1
    JNE TM_F3
    CMP TM_LAST, 10
    JNE TM_F3
    CMP LINK_LOST, 0
    JNE TM_F3
    CALL TM_PASS
    JMP TM_E3
TM_F3:
    CALL TM_FAIL
TM_E3:

; ---------- test 4: TxRDY never comes, must give up (slow) ----------
    MOV LINK_LOST, 0
    MOV TM_STAT, 0FEH       ; every bit on except TxRDY
    CALL TM_RUN
    MOV DX, OFFSET TM_M4
    CALL TM_TEXT
    CMP LINK_LOST, 1
    JNE TM_F4
    CMP TM_LAST, 55H
    JNE TM_F4
    CALL TM_PASS
    JMP TM_E4
TM_F4:
    CALL TM_FAIL
TM_E4:

; ---------- test 5: registers and stack, all 4 calls ----------
    MOV DX, OFFSET TM_M5
    CALL TM_TEXT
    CMP TM_REGS, 0
    JNE TM_F5
    CALL TM_PASS
    JMP TM_E5
TM_F5:
    CALL TM_FAIL
TM_E5:
    HLT

; ---------- set the ports, call SEND_STATUS once, check the message ----------
TM_RUN PROC
    MOV DX, PORT_UART_CMD
    MOV AL, TM_STAT
    OUT DX, AL
    MOV DX, PORT_UART_DATA
    MOV AL, 55H             ; so we can see if anything was sent
    OUT DX, AL
    MOV AX, 1111H
    MOV BX, 2222H
    MOV CX, 3333H
    MOV DX, 4444H
    MOV SI, 5555H
    MOV DI, 6666H
    MOV TM_SP, SP
    CALL SEND_STATUS
    CMP TM_SP, SP
    JNE TM_CHANGED
    CMP AX, 1111H
    JNE TM_CHANGED
    CMP BX, 2222H
    JNE TM_CHANGED
    CMP CX, 3333H
    JNE TM_CHANGED
    CMP DX, 4444H
    JNE TM_CHANGED
    CMP SI, 5555H
    JNE TM_CHANGED
    CMP DI, 6666H
    JE TM_READ
TM_CHANGED:
    MOV TM_REGS, 1
TM_READ:
    MOV DX, PORT_UART_DATA  ; last byte sent, should be 10 (LF)
    IN AL, DX
    MOV TM_LAST, AL

    MOV TM_SAME, 1          ; print MSG_BUF and compare it
    MOV SI, OFFSET MSG_BUF
    MOV DI, TM_WANT
    MOV CX, 48              ; size of MSG_BUF
TM_CMP:
    MOV AL, [SI]
    CMP AL, [DI]
    JE TM_CHAR
    MOV TM_SAME, 0
TM_CHAR:
    CMP AL, 0
    JE TM_CMPEND
    MOV DL, AL
    MOV AH, 2
    INT 21H
    INC SI
    INC DI
    LOOP TM_CMP
    MOV TM_SAME, 0          ; no end marker inside MSG_BUF
TM_CMPEND:
    RET
TM_RUN ENDP

TM_TEXT PROC                ; print text at DX
    MOV AH, 9
    INT 21H
    RET
TM_TEXT ENDP

TM_PASS PROC
    MOV DX, OFFSET TM_OK
    CALL TM_TEXT
    RET
TM_PASS ENDP

TM_FAIL PROC
    MOV DX, OFFSET TM_NG
    CALL TM_TEXT
    RET
TM_FAIL ENDP

INCLUDE "..\send_status.asm"

INCLUDE "..\bin_to_dec.asm"

INCLUDE "..\vars.inc"

TM_STAT DB 0
TM_LAST DB 0
TM_SAME DB 0
TM_REGS DB 0
TM_WANT DW 0
TM_SP   DW 0
TM_M1   DB "1 normal message              : $"
TM_M2   DB "2 no ETA shows ---            : $"
TM_M3   DB "3 longest message             : $"
TM_M4   DB "4 TxRDY stuck, LINK_LOST = 1  : $"
TM_M5   DB "5 registers and stack same    : $"
TM_OK   DB "PASS", 13, 10, "$"
TM_NG   DB "FAIL", 13, 10, "$"
TM_T1   DB "S=GATE CLOSED U=150 D=90 ETA=12", 13, 10, 0
TM_T2   DB "S=NORMAL U=0 D=5 ETA=---", 13, 10, 0
TM_T3   DB "S=GATE PROTECT U=255 D=255 ETA=65535", 13, 10, 0
