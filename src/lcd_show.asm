; Line 1: state name. Line 2: U and ETA. Writes only on change.
; Uses STATE, U, ETA, ETA_SHOW, STATE_TAB. All registers unchanged.
LCD_SHOW PROC
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH SI
        PUSH DI
        MOV BX, ETA_SHOW
        CMP ETA, MAX
        JNE LS_CHECK
        MOV BX, 0FFFFH          ; marks "not coming"
LS_CHECK:
        MOV AL, STATE
        CMP AL, LAST_STATE
        JNE LS_DRAW
        MOV AL, U
        CMP AL, LAST_U
        JNE LS_DRAW
        CMP BX, LAST_ETA
        JNE LS_DRAW
        JMP LS_DONE             ; too far for a conditional jump
LS_DRAW:
        MOV AL, STATE
        MOV LAST_STATE, AL
        MOV AL, U
        MOV LAST_U, AL
        MOV LAST_ETA, BX

        CALL LS_CLEAR           ; line 1
        MOV BL, STATE
        XOR BH, BH
        SHL BX, 1               ; table of words
        MOV SI, STATE_TAB[BX]
        LEA DI, LINE_BUF
LS_NAME:
        MOV AL, [SI]
        CMP AL, 0
        JE LS_NAME_END
        MOV [DI], AL
        INC SI
        INC DI
        JMP LS_NAME
LS_NAME_END:
        MOV AL, 80H
        CALL LCD_CMD
        CALL LS_SEND

        CALL LS_CLEAR           ; line 2
        LEA DI, LINE_BUF
        MOV BYTE PTR [DI], 'U'
        MOV BYTE PTR [DI+1], '='
        ADD DI, 2
        MOV AL, U
        XOR AH, AH
        CALL BIN_TO_DEC
        INC DI                  ; space
        MOV BYTE PTR [DI], 'E'
        MOV BYTE PTR [DI+1], 'T'
        MOV BYTE PTR [DI+2], 'A'
        MOV BYTE PTR [DI+3], '='
        ADD DI, 4
        CMP ETA, MAX
        JNE LS_ETA
        MOV BYTE PTR [DI], '-'
        MOV BYTE PTR [DI+1], '-'
        JMP LS_LINE2
LS_ETA:
        MOV AX, ETA_SHOW
        CALL BIN_TO_DEC
LS_LINE2:
        MOV AL, 0C0H
        CALL LCD_CMD
        CALL LS_SEND
LS_DONE:
        POP DI
        POP SI
        POP CX
        POP BX
        POP AX
        RET
LCD_SHOW ENDP

LS_CLEAR PROC                   ; fill LINE_BUF with spaces
        LEA DI, LINE_BUF
        MOV CX, 16
LSC_LOOP:
        MOV BYTE PTR [DI], ' '
        INC DI
        LOOP LSC_LOOP
        RET
LS_CLEAR ENDP

LS_SEND PROC                    ; send 16 characters
        LEA SI, LINE_BUF
        MOV CX, 16
LSS_LOOP:
        MOV AL, [SI]
        CALL LCD_DATA
        INC SI
        LOOP LSS_LOOP
        RET
LS_SEND ENDP
