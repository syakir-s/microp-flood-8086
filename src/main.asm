; Group 7 - main.asm: joins all the files

INCLUDE "defs.inc"          ; constants first

ORG 100H                   ; trainer. Use 100H in EMU8086

INCLUDE "startup.asm"       ; must be the first code

INCLUDE "main_loop.asm"
INCLUDE "state_machine.asm"
INCLUDE "calc_rate_eta.asm"
INCLUDE "timer_isr.asm"
INCLUDE "init_timer_pic.asm"
INCLUDE "check_button.asm"

INCLUDE "init_8255.asm"
INCLUDE "gate_move.asm"
INCLUDE "gate_home.asm"
INCLUDE "set_outputs.asm"

INCLUDE "read_adc.asm"
INCLUDE "sensor_check.asm"
INCLUDE "init_8251.asm"
INCLUDE "send_status.asm"

INCLUDE "lcd_cmd.asm"
INCLUDE "lcd_data.asm"
INCLUDE "lcd_init.asm"
INCLUDE "lcd_show.asm"
INCLUDE "init_8279.asm"
INCLUDE "read_key.asm"
INCLUDE "show_7seg.asm"
INCLUDE "bin_to_dec.asm"

INCLUDE "vars.inc"          ; variables last

END