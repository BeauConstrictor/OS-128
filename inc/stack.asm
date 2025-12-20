  .ifndef STACK_DEFD
STACKDEFD = 1

  .include "../inc/globals.asm"

; TODO: check for stack overflow and underflow

; push gp_value to the data stack
; modifies: a, x
push:
  ldx dstack_top
  lda gp_value
  sta data_stack,x
  lda gp_value+1
  sta data_stack+1,x
  inc dstack_top
  inc dstack_top
  rts

; peek the top byte from the data stack
; modifies: a, x
peek:
  ldx dstack_top
  lda data_stack-2,x
  sta gp_value
  lda data_stack-1,x
  sta gp_value+1
  rts

; remove the top value from the stack
; modifies: 
pop:
  dec dstack_top
  dec dstack_top
  rts

; peek top value from the stack and then remove it
; to make this slightly faster, it doesn't just call the above 2 subroutines
; modifies: a, x
pull:
  ldx dstack_top
  lda data_stack-2,x
  sta gp_value
  lda data_stack-1,x
  sta gp_value+1
  dec dstack_top
  dec dstack_top
  rts

  .endif
