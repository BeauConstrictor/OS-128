    .ifndef SHELL_DEFD
SHELL_DEFD = 1

  .include "../inc/globals.asm"
  .include "../inc/io.asm"
  .include "../inc/forth.asm"

main:
  lda #0
  sta dstack_top

  lda #<welcome_msg
  sta PRINT
  lda #>welcome_msg
  sta PRINT+1
  jsr print

shell:
  jsr prompt
  jsr buffer_line
  jsr interpret_line
  jmp shell

welcome_msg:
  .byte "**** OS/128 Shell ****\n    (Kernel 0.0.0)\n\n", 0

  .endif
