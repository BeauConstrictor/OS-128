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

ROOT_DEVICE =   $00 ; 1 B ; the device containing the os ; from bootloader
PRINT       =   $01 ; 2 B ; the pointer to null-terminated string to print

  .org $0300

main:
  lda #<hello_world_msg
  sta PRINT
  lda #>hello_world_msg
  sta PRINT+1
  jsr print
  jmp halt

halt:
  jmp halt

; print a null-terminated string (PRINT) to the stdio serial port
; modifies: a, y
print:
  ldy #0
_print_loop:
  lda (PRINT),y
  beq _print_done
  sta SERIAL_PORT
  iny
  jmp _print_loop
_print_done:
  rts

; ------------------ ;
; strings & messages ;

hello_world_msg:
  .byte "Hello, world!", 0

; ------------------ ;
