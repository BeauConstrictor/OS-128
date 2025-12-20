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

ROOT_DEVICE =   $00 ; 1 B ; the device containing the os
PRINT       =   $01 ; 2 B ; the pointer to null-terminated string to print
LOAD_PTR    =   $03 ; 2 B ; the pointer where we are loading to kernel to

KERNEL_ADDR = $0400

  .org $0200

main:
  lda DEVI_SELECT
  sta ROOT_DEVICE

  jsr verify_fs
  jsr load_kernel
  jmp KERNEL_ADDR

; in this subroutine, we assume that the kernel file always starts at sector 6
load_kernel:
  lda #<KERNEL_ADDR     ; start writing to the start of the kernel address
  sta LOAD_PTR          ; ...
  lda #>KERNEL_ADDR     ; ...
  sta LOAD_PTR+1        ; ...

  ldy #0                ; for (ptr),y addressing

  lda #6                ; assume kernel is the first file on disk
  sta DEVI_SECTOR       ; ...
  ldx #0                ; start at the first byte in the sector
_load_kernel_loop:
  lda BLCK_DEVICE,x     ; read the byte
  sta (LOAD_PTR),y      ; store the byte to the loaded kernel
  inc LOAD_PTR          ; move to the next byte in the loaded kernel
  bne _load_kernel_inc_no_carry
  inc LOAD_PTR+1        ; ...
_load_kernel_inc_no_carry:
  inx                   ; move to the next byte in the sector
  cpx #255            ; check if we're at the last byte
  bne _load_kernel_loop ; if not, just keep copying bytes
  lda BLCK_DEVICE,x     ; otherwise, check which sector to go to next
  cmp #0                ; check if it's sector 0
  beq _load_kernel_done ; if so, we have finished reading the file
  sta DEVI_SECTOR       ; otherwise, move to the new sector
  ldx #0                ; move to the start of that sector
  jmp _load_kernel_loop ; start copying bytes again
_load_kernel_done:
  rts

; check the the first 6 sectors are marked as 'in use' ($FF)
verify_fs:
  lda #1
  sta DEVI_SECTOR
  ldx #0
verify_fs_loop:
  lda BLCK_DEVICE,x
  cmp #$ff
  bne _verify_fs_fail
  inx
  cpx #$06
  bne verify_fs_loop
  rts
_verify_fs_fail:
  lda #<no_fs_found_msg
  sta PRINT
  lda #>no_fs_found_msg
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

no_fs_found_msg:
  .byte "No filesystem found on this disk.", 0

; ------------------ ;

  .org $03ff
  .byte $b007ab1e
