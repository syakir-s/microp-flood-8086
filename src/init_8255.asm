
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

INIT_8255 PROC

    PUSH AX
    PUSH DX

    ; Configure 8255 #1 (I/O ports)
    MOV DX, PORT_ADC_CW
    MOV AL, PPI1_MODE
    OUT DX, AL

    ; Configure 8255 #2 (I/O ports)
    MOV DX, PORT_PPI2_CW
    MOV AL, PPI2_MODE
    OUT DX, AL

    ; ADC and LCD idle conditions
    MOV DX, PORT_PPI1_C
    MOV AL, PPI1_C_INIT
    OUT DX, AL

    ; Switch OFF both stepper motors
    MOV DX, PORT_MOTOR
    MOV AL, MOTOR_INIT
    OUT DX, AL

    MOV MOTOR_SHADOW, AL

    ; Green LED ON, siren OFF
    MOV DX, PORT_LED
    MOV AL, LED_INIT
    OUT DX, AL

    POP DX
    POP AX

    RET

INIT_8255 ENDP