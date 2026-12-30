; IN: AL = character byte. All registers unchanged.
LCD_DATA PROC
        PUSH AX
        PUSH CX
        PUSH DX
        MOV DX, PORT_LCD_DATA
        OUT DX, AL              ; byte on Port B
        MOV DX, PORT_LCD_CTRL
        MOV AL, LCD_RS_HIGH
        OUT DX, AL              ; select RS
        MOV AL, LCD_E_HIGH
        OUT DX, AL
        MOV CX, DLY_50US
        CALL LCD_DELAY          ; short E pulse
        MOV AL, LCD_E_LOW
        OUT DX, AL              ; LCD reads on falling edge
        CALL LCD_DELAY          ; let LCD finish
        POP DX
        POP CX
        POP AX
        RET
LCD_DATA ENDP

; IN: CX = loop count (1 or more). All registers unchanged.
LCD_DELAY PROC
        PUSH CX
LDL_LOOP:
        LOOP LDL_LOOP
        POP CX
        RET
LCD_DELAY ENDP
