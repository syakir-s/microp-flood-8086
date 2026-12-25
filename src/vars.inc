; Role 4 (Syakir)
U           DB ?
U_PREV      DB 0
R           DW 0
PEAK        DB ?
D           DB 0
ETA         DB ?
ETA_SHOW    DW ?
MUL_RESULT  DW ?
T_REACH     DB ?
STATE       DB 0
STATE_PREV  DB 0FFH
TICK        DB 0
FAULT_U     DB 0
FAULT_D     DB 0
OVRIDE      DB 0
GATE_POS    DB 0
GATE_JAM    DB 0 
DIV_POS     DB 0
REC_CNT     DB 0

; ===== Role 3 (Sakinah) =====
HAS_U     DB 0
HAS_D     DB 0
RAW_U     DB 0
RAW_D     DB 0
LINK_LOST DB 0
MSG_BUF   DB 48 DUP(0)

TXT_S     DB "S=", 0
TXT_U     DB " U=", 0
TXT_D     DB " D=", 0
TXT_ETA   DB " ETA=", 0
TXT_DASH  DB "---", 0
TXT_CRLF  DB 13, 10, 0

NM_0      DB "NORMAL", 0
NM_1      DB "WATCH", 0
NM_2      DB "PRE-CLOSE", 0
NM_3      DB "GATE CLOSED", 0
NM_4      DB "OVERFLOW", 0
NM_5      DB "GATE PROTECT", 0
NM_6      DB "RECOVERY", 0
NM_7      DB "FAULT LOCAL", 0
NM_8      DB "FAIL SAFE", 0
NM_9      DB "OVERRIDE", 0

STATE_TAB DW OFFSET NM_0, OFFSET NM_1, OFFSET NM_2, OFFSET NM_3, OFFSET NM_4
          DW OFFSET NM_5, OFFSET NM_6, OFFSET NM_7, OFFSET NM_8, OFFSET NM_9




          