    .ifndef GLOBALS_DEFD
GLOBALS_DEFD = 1

; ------------------ ;
; memory address map ;

;   serial devices   ;
SERIAL_PORT = $C000
TIMER_PORTA = $C001
TIMER_PORTB = $C002
DEVI_SECTOR = $C003
DEVI_SELECT = $C004
DEVI_STATUS = $C005
;    block device    ;
BLCK_DEVICE = $C100

; ------------------ ;

DELETE = 127

root_device   =   $00 ; 1   B ; the device containing the os ; from bootloader
byte_build    =   $49 ; 1   B ; 
PRINT         =   $50 ; 2   B ; 
line_ptr      =   $52 ; 1   B ; 
line_buf      = $be00 ; 256 B ;
data_stack    = $bf00 ; 256 B ; 
dstack_top    =   $53 ; 1   B ;
gp_value      =   $54 ; 2   B ; passed to and from various subroutines

  .endif
