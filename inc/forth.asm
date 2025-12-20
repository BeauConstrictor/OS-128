    .ifndef FORTH_DEFD
FORTH_DEFD = 1

  .include "../inc/stack.asm"
  .include "../inc/io.asm"

; show the contents of the stack and prompt the user
; modifies: TODO:
prompt:
  lda #"|"
  sta SERIAL_PORT
  lda #" "
  sta SERIAL_PORT

  ldx #0
_prompt_loop:
  cpx dstack_top
  bcs _prompt_loop_skip
  
  inx
  lda data_stack,x ; load the value on the stack
  jsr hex_byte
  dex
  lda data_stack,x
  jsr hex_byte
  inx
  inx
  
  lda #" "
  sta SERIAL_PORT

  jmp _prompt_loop
_prompt_loop_skip:

  lda #"<"          ; output the input prompt
  sta SERIAL_PORT
  lda #"\n"
  sta SERIAL_PORT
  lda #"#"
  sta SERIAL_PORT
  lda #" "
  sta SERIAL_PORT

  rts

; interpret and execute each word from the input buffer
; modifies: TODO:
_interpret_line_done:
  rts
interpret_line:
  ldx line_ptr
  lda line_buf,x
  inc line_ptr
  cmp #" "
  beq interpret_line
  cmp #0
  beq _interpret_line_done
  cmp #"$"
  bne _interpret_line_not_hex
  jsr get_byte
  sta gp_value+1
  jsr get_byte
  sta gp_value
  jsr push
  jmp interpret_line
_interpret_line_not_hex:
  rts

  .endif
