SENSOR_CHECK PROC
    PUSH AX
    PUSH BX

    ; ---- upstream ----
    MOV AL, 1
    CALL READ_ADC
    JC  SC_BAD_U          ; timeout
    CMP AL, 0             ; ?? check kat lab
    JE  SC_BAD_U
    CMP AL, 0FFH
    JE  SC_BAD_U
    MOV BL, AL            ; BL = bacaan baru
    MOV BH, RAW_U         ; BH = bacaan lama
    MOV RAW_U, AL
    CMP HAS_U, 1
    JE  SC_JUMP_U
    MOV HAS_U, 1          ; first reading, skip jump check
    JMP SC_OK_U 
    
SC_JUMP_U:
    SUB AL, BH
    JNC SC_DIFF_U
    NEG AL                ; jadikan positif
SC_DIFF_U:
    CMP AL, MAX_JUMP
    JA  SC_BAD_U
SC_OK_U:
    MOV U, BL
    MOV FAULT_U, 0
    JMP SC_GATE
SC_BAD_U:
    MOV FAULT_U, 1        ; U lama kekal
  
  
    ; ---- gate ----
SC_GATE:
    MOV AL, 2
    CALL READ_ADC
    JC  SC_BAD_D
    CMP AL, 0             ; ?? XX Sensor Kering nak baca 0 ke????
    JE  SC_BAD_D
    CMP AL, 0FFH
    JE  SC_BAD_D
    MOV BL, AL
    MOV BH, RAW_D
    MOV RAW_D, AL
    CMP HAS_D, 1
    JE  SC_JUMP_D
    MOV HAS_D, 1
    JMP SC_OK_D 
    
SC_JUMP_D:
    SUB AL, BH
    JNC SC_DIFF_D
    NEG AL 
    
SC_DIFF_D:
    CMP AL, MAX_JUMP
    JA  SC_BAD_D   
    
SC_OK_D:
    MOV D, BL
    MOV FAULT_D, 0
    JMP SC_DONE   
    
SC_BAD_D:
    MOV FAULT_D, 1

SC_DONE:
    POP BX
    POP AX
    RET      
    
SENSOR_CHECK ENDP