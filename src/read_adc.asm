
; lebih kurang 1 ms
; IN : AL = 1 (upstream) atau 2 (gate)
; OUT: CF = 0, AL = bacaan 0-255
;      CF = 1, timeout (AL jangan pakai)
READ_ADC PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV BL, CS1_LOW
    MOV BH, CS1_HIGH
    MOV CL, INTR1_MASK
    CMP AL, 1
    JE  RA_START
    MOV BL, CS2_LOW
    MOV BH, CS2_HIGH
    MOV CL, INTR2_MASK

RA_START:
    MOV DX, PORT_ADC_CW
    MOV AL, BL          ; CS low
    OUT DX, AL
    MOV AL, WR_LOW
    OUT DX, AL
    MOV AL, WR_HIGH     ; start conversion
    OUT DX, AL
    MOV AL, BH          ; CS high dulu
    OUT DX, AL

    MOV SI, ADC_TIMEOUT
    MOV DX, PORT_ADC_C
RA_WAIT:
    IN   AL, DX
    TEST AL, CL         ; INTR dah low?
    JZ   RA_READY
    DEC  SI
    JNZ  RA_WAIT
    STC                 ; timeout
    JMP  RA_DONE

RA_READY:
    MOV DX, PORT_ADC_CW
    MOV AL, BL          ; CS low
    OUT DX, AL
    MOV DX, PORT_ADC_A
    IN  AL, DX
    MOV CL, AL          ; simpan value
    MOV DX, PORT_ADC_CW
    MOV AL, BH          ; CS high
    OUT DX, AL
    MOV AL, CL
    CLC

RA_DONE:
    POP SI
    POP DX
    POP CX
    POP BX
    RET
READ_ADC ENDP