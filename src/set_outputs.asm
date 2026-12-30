SET_OUTPUTS PROC

    PUSHF
    PUSH AX
    PUSH BX
    PUSH DX

    MOV BL, STATE
    XOR BH, BH

    CMP BL, ST_OVRIDE
    JBE SO_VALID_STATE
    MOV BL, ST_FAIL_SAFE

SO_VALID_STATE:

    ; Get LED pattern for current state
    MOV AL, LED_TABLE[BX]

    ; Check upstream sensor status
    CMP FAULT_U, 0
    JNE SO_CHECK_GATE

    OR AL, LED_UP_OK

SO_CHECK_GATE:

    ; Check gate sensor status
    CMP FAULT_D, 0
    JNE SO_CHECK_SIREN

    OR AL, LED_GATE_OK

SO_CHECK_SIREN:

    ; Pre-close state: toggle siren
    CMP BL, ST_PRECLOSE
    JE SO_TOGGLE_BEEP

    ; States requiring continuous siren
    CMP BL, ST_GATE_CLOSED
    JE SO_CONTINUOUS

    CMP BL, ST_OVERFLOW
    JE SO_CONTINUOUS

    CMP BL, ST_GATE_PROTECT
    JE SO_CONTINUOUS

    CMP BL, ST_FAIL_SAFE
    JE SO_CONTINUOUS

    ; All other states: siren OFF
    MOV BEEP, 0
    JMP SO_OUTPUT_PORT

SO_TOGGLE_BEEP:

    ; Toggle BEEP between 0 and 1
    XOR BEEP, 01H

    CMP BEEP, 0
    JE SO_OUTPUT_PORT

    OR AL, SIREN_MASK
    JMP SO_OUTPUT_PORT

SO_CONTINUOUS:

    ; Continuous siren ON
    MOV BEEP, 0
    OR AL, SIREN_MASK

SO_OUTPUT_PORT:

    ; Write to 8255 #2 (I/O ports)
    MOV DX, PORT_LED
    OUT DX, AL

    MOV LED_SHADOW, AL

    POP DX
    POP BX
    POP AX
    POPF

    RET

SET_OUTPUTS ENDP

;VERIFIED 7:45 PM, 27 DEC 2026