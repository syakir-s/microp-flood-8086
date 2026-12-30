
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt


GATE_MOVE PROC

    PUSHF
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; Save gate number and target position
    MOV BX, AX

    ; Validate gate number
    CMP BL, DIVGATE
    JBE GM_VALID_GATE
    JMP GM_FAIL_RETURN

GM_VALID_GATE:

    ; Validate target position
    CMP BH, GATE_PARTIAL
    JBE GM_SELECT_GATE
    JMP GM_FAIL_RETURN

GM_SELECT_GATE:

    ; Default maximum step count
    MOV CX, MAX_STEPS

    CMP BL, FLOODGATE
    JNE GM_DIVERSION

    ; Load floodgate phase index
    XOR AX, AX
    MOV AL, FLOOD_PHASE
    MOV SI, AX

    ; Select floodgate limit switch
    MOV AH, FLOOD_CLOSE_SW

    CMP BH, GATE_CLOSED
    JE GM_PREPARE

    MOV AH, FLOOD_OPEN_SW
    JMP GM_PREPARE

GM_DIVERSION:

    ; Load diversion gate phase index
    XOR AX, AX
    MOV AL, DIV_PHASE
    MOV SI, AX

    ; Select diversion gate limit switch
    MOV AH, DIV_CLOSE_SW

    CMP BH, GATE_CLOSED
    JE GM_PREPARE

    MOV AH, DIV_OPEN_SW

GM_PREPARE:

    ; Partial opening uses fixed step count
    CMP BH, GATE_PARTIAL
    JNE GM_READ_SWITCH

    MOV CX, PARTIAL_STEPS

GM_READ_SWITCH:

    ; Read limit switches
    ; 8255 #2 (I/O ports), Port C
    MOV DX, PORT_SWITCH
    IN AL, DX

    ; Skip target switch check for partial
    CMP BH, GATE_PARTIAL
    JE GM_CHECK_STEPS

    ; Limit switches are active LOW
    TEST AL, AH
    JNZ GM_CHECK_STEPS

    ; Target limit switch reached
    JMP GM_SUCCESS

GM_CHECK_STEPS:

    CMP CX, 0
    JNE GM_NEXT_PHASE

    ; Partial opening completed normally
    CMP BH, GATE_PARTIAL
    JNE GM_TIMEOUT

    JMP GM_SUCCESS

GM_TIMEOUT:

    ; Target switch not reached
    JMP GM_JAM

GM_NEXT_PHASE:

    ; Closing: phase index + 1
    ; Opening/partial: phase index - 1
    CMP BH, GATE_CLOSED
    JE GM_CLOSE_PHASE

    DEC SI
    JMP GM_WRAP_PHASE

GM_CLOSE_PHASE:

    INC SI

GM_WRAP_PHASE:

    ; Wrap phase index between 0 and 3
    AND SI, 0003H

    ; Get next motor excitation pattern
    MOV AL, PHASE_TABLE[SI]

    CMP BL, FLOODGATE
    JNE GM_DIV_PATTERN

    ; Save floodgate phase index
    MOV DX, SI
    MOV FLOOD_PHASE, DL

    ; Preserve diversion motor bits
    MOV DL, MOTOR_SHADOW
    AND DL, DIV_MASK

    OR AL, DL
    JMP GM_MOTOR_OUTPUT

GM_DIV_PATTERN:

    ; Save diversion gate phase index
    MOV DX, SI
    MOV DIV_PHASE, DL

    ; Shift pattern into upper nibble
    SHL AL, 1
    SHL AL, 1
    SHL AL, 1
    SHL AL, 1

    ; Preserve floodgate motor bits
    MOV DL, MOTOR_SHADOW
    AND DL, FLOOD_MASK

    OR AL, DL

GM_MOTOR_OUTPUT:

    ; Save motor output pattern
    MOV MOTOR_SHADOW, AL

    ; Write to 8255 #2 (I/O ports), Port A
    MOV DX, PORT_MOTOR
    OUT DX, AL

    ; Delay between motor steps
    MOV DI, STEP_DELAY

    CMP DI, 0
    JE GM_DELAY_DONE

GM_DELAY:

    DEC DI
    JNZ GM_DELAY

GM_DELAY_DONE:

    ; Decrease remaining step count
    DEC CX
    JMP GM_READ_SWITCH

GM_SUCCESS:

    ; Update selected gate position
    CMP BL, FLOODGATE
    JNE GM_SAVE_DIV

    MOV GATE_POS, BH
    JMP GM_STOP_SUCCESS

GM_SAVE_DIV:

    MOV DIV_POS, BH

GM_STOP_SUCCESS:

    ; Successful movement
    MOV CL, 0
    JMP GM_STOP_MOTOR

GM_JAM:

    ; Gate jam detected
    MOV GATE_JAM, 1

    ; Movement failed
    MOV CL, 1

GM_STOP_MOTOR:

    MOV AL, MOTOR_SHADOW

    CMP BL, FLOODGATE
    JNE GM_STOP_DIV

    ; Turn OFF floodgate coils only
    AND AL, DIV_MASK
    JMP GM_FINAL_OUTPUT

GM_STOP_DIV:

    ; Turn OFF diversion coils only
    AND AL, FLOOD_MASK

GM_FINAL_OUTPUT:

    MOV MOTOR_SHADOW, AL

    ; Write final motor output
    MOV DX, PORT_MOTOR
    OUT DX, AL

    ; Check movement result
    CMP CL, 0
    JNE GM_FAIL_RETURN

GM_SUCCESS_RETURN:

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    POPF

    CLC
    RET

GM_FAIL_RETURN:

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    POPF

    STC
    RET

GATE_MOVE ENDP






