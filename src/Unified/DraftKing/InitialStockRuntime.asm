scope DKInitialStockBridge {
 call_:
  addiu sp,sp,-0x20
  sw ra,0x1c(sp)
  jal StockMode.set_initial_stock_count_
  nop
  sw t0,0x18(sp)
  sw t1,0x14(sp)
  // Draft King and WANTED both start with one stock; their other gameplay
  // rules remain independent.  Flags are adjacent at 805B5304/5308.
    if {defined DK_NATIVE_ONLY} {
  li t0,VersusModeState.draft_selected
  lw t1,0(t0)
  beqz t1,_finish
  nop
    } else {
  li t0,VersusModeState.draft_selected
  lw t1,0(t0)
  lw t0,4(t0)             // WANTED flag, same owned state page
  or t1,t1,t0
  beqz t1,_finish
  nop
  li t0,VersusModeState.br_mode_flag
  lw t1,0(t0)
  bnez t1,_finish
  nop
    }
  li t0,Global.current_screen
  lbu t1,0(t0)
  addiu t0,r0,0x16
  bne t1,t0,_finish
  nop
  // Native zero-based reserve: 0 means one stock, all active slots.
  or t8,r0,r0
 _finish:
  // The original dispatcher writes to native frame sp+0x77.
  // Our temporary frame relocates that output, so copy it to caller.
  sb t8,0x97(sp)
  lw t1,0x14(sp)
  lw t0,0x18(sp)
  lw ra,0x1c(sp)
  jr ra
  addiu sp,sp,0x20
}
