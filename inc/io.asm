    .ifndef IO_DEFD
IO_DEFD = 1

  .include "../inc/globals.asm"

; wait until the current block device is not busy
; modifies: a
busy_wait:
  lda $c005      ; read the device status
  and #%00000010 ; check the busy flag
  bne busy_wait  ; keep checking if the device is busy
  rts

; return (in a) the a register as hex
; modifies: a (duh)
hex_nibble:
  cmp #10
  bcc _hex_nibble_digit
  clc
  adc #"a" - 10
  rts
_hex_nibble_digit:
  adc #"0"
  rts

; print the a register as hex
; modifies: a
hex_byte:
  pha ; save the full value for later
  ; get just the MSN
  lsr
  lsr
  lsr
  lsr
  jsr hex_nibble
  sta SERIAL_PORT

  pla ; bring back the full value
  and #$0f ; get just the LSN
  jsr hex_nibble
  sta SERIAL_PORT

  rts

; write the address of a null-terminated string to PRINT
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

; buffer a single line of input so you can call get_key on it
; modifies: a, x
buffer_line:
  ldx #0
  stx line_ptr
_buffer_line_loop:
  lda SERIAL_PORT
  beq _buffer_line_loop     ; if no key pressed, try again


  cmp #"\b"
  beq _buffer_line_backspace
  cmp #DELETE
  beq _buffer_line_backspace

  sta SERIAL_PORT          ; output the char

  cmp #"\n"
  beq _buffer_line_done

  sta line_buf,x            ; move to next space in input array
  inx

  jmp _buffer_line_loop    ; read the next char
_buffer_line_done:
  lda #0
  sta line_buf,x
  rts
_buffer_line_backspace:
  cpx #0
  beq _buffer_line_loop
  dex                      ; move back in the input array

  lda #"\b"                ; delete the char in the terminal
  sta SERIAL_PORT          ; ...
  pha                      ; ...
  lda #" "                 ; ...
  sta SERIAL_PORT          ; ...
  pla                      ; ...
  sta SERIAL_PORT          ; ...

  jmp _buffer_line_loop    ; read the next char

; return (in a) a single key, ignoring spaces
; modifies: a, x
get_key:
  ldx line_ptr
  lda line_buf,x
  inc line_ptr

  rts

get_nibble:
  jsr get_key
  cmp #"0"
  bcc get_nibble          ; retry if < 0
  cmp #"9"
  bcc _get_nibble_digit   ; check for 0-9
  cmp #"a"
  bcc _get_nibble_fail    ; panic if < a
  cmp #"f"+1
  bcs _get_nibble_fail    ; panic if > f
  sec
  sbc #"a" - 10
  rts
_get_nibble_digit:
  sec
  sbc #"0"
  rts
_get_nibble_fail:
  lda #$00
  jmp panic

; expect two keys and return (in a) the value of a byte (2 hex chars)
; modifies: a (duh)
get_byte:
  ; get the MS nibble and move it to the MS area of the a reg
  jsr get_nibble
  asl
  asl
  asl
  asl
  ; move the MSN to memory
  sta byte_build

  ; get the LSN and combine it with the MSN
  jsr get_nibble
  ora byte_build
  rts

; general error handling, a placeholder before a better error is in place
; expects: an error code in a
; modifies: a
panic:
  pha
  lda #<panic_msg_start
  sta PRINT
  lda #>panic_msg_start
  sta PRINT+1
  jsr print
  pla
  jsr hex_byte
  lda #<panic_msg_end
  sta PRINT
  lda #>panic_msg_end
  sta PRINT+1
  jsr print
_panic_wait:
  lda SERIAL_PORT
  beq _panic_wait
  lda #"\n"
  sta SERIAL_PORT
  sta SERIAL_PORT
  jmp ($fffc)

panic_msg_start:
  .byte "kernel panic $", 0
panic_msg_end:
  .byte " - see panic.txt for details.\n"
  .byte "press any key to reboot.", 0

  .endif
