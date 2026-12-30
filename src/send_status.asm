SEND_STATUS PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; ---- bina message ----
    MOV DI, OFFSET MSG_BUF
    MOV SI, OFFSET TXT_S
    CALL APPEND_STR
    MOV BL, STATE
    MOV BH, 0
    SHL BX, 1
    MOV SI, STATE_TAB[BX]   ; nama state
    CALL APPEND_STR

    MOV SI, OFFSET TXT_U
    CALL APPEND_STR
    MOV AL, U
    MOV AH, 0
    CALL BIN_TO_DEC         ; ?? Miy (check balik dia impan kat mana) 

    MOV SI, OFFSET TXT_D
    CALL APPEND_STR
    MOV AL, D
    MOV AH, 0
    CALL BIN_TO_DEC

    MOV SI, OFFSET TXT_ETA
    CALL APPEND_STR
    CMP ETA, 0FFH
    JE  SS_NO_ETA
    MOV AX, ETA_SHOW
    CALL BIN_TO_DEC
    JMP SS_END_MSG
SS_NO_ETA:
    MOV SI, OFFSET TXT_DASH
    CALL APPEND_STR
SS_END_MSG:
    MOV SI, OFFSET TXT_CRLF
    CALL APPEND_STR
    MOV BYTE PTR [DI], 0    ; end marker

    ; ---- hantar ----
    MOV SI, OFFSET MSG_BUF
SS_NEXT:
    MOV BL, [SI]
    CMP BL, 0
    JE  SS_SENT
    MOV CX, TX_TIMEOUT
    MOV DX, PORT_UART_CMD
SS_WAIT:
    IN   AL, DX
    TEST AL, 01H            ; TxRDY?
    JNZ  SS_SEND
    LOOP SS_WAIT
    MOV LINK_LOST, 1
    JMP SS_DONE
SS_SEND:
    MOV DX, PORT_UART_DATA
    MOV AL, BL
    OUT DX, AL
    INC SI
    JMP SS_NEXT
SS_SENT:
    MOV LINK_LOST, 0
SS_DONE:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
SEND_STATUS ENDP

APPEND_STR PROC             ; copy string [SI] ke [DI]
AS_LOOP:
    MOV AL, [SI]
    CMP AL, 0
    JE  AS_END
    MOV [DI], AL
    INC SI
    INC DI
    JMP AS_LOOP
AS_END:
    RET
APPEND_STR ENDP