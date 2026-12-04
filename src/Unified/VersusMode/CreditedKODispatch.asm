scope DKLiveStockpile {
  // Original branch-likely behavior, after the exact native credited
  // KO-mode dispatch completes. Valid credited port is in t8.
  credit_after_native_:
    // Branch destination for nonnegative credited opponent port.
    // Negative killer takes the original noncredited path without
    // executing the former branch-likely LBU delay slot.
    // NOTE: the existing 805113B8 dispatcher overwrites t8 with the
    // result-screen score flag on return; t8 is NOT the killer port here.
    // The credited killer is the engine's 0x080C(s0) owner, already used
    // to update the native KO stats before this bridge.
    // Preserve all live temp/caller registers over our adapter invocation.
    addiu sp,sp,-0x60
    sw ra,0x5C(sp)
    sw at,0x58(sp)
    sw v0,0x54(sp)
    sw v1,0x50(sp)
    sw a0,0x4C(sp)
    sw a1,0x48(sp)
    sw a2,0x44(sp)
    sw a3,0x40(sp)
    sw t0,0x3C(sp)
    sw t1,0x38(sp)
    sw t2,0x34(sp)
    sw t3,0x30(sp)
    sw t4,0x2C(sp)
    sw t5,0x28(sp)
    sw t6,0x24(sp)
    sw t7,0x20(sp)
    sw t8,0x1C(sp)
    sw t9,0x18(sp)
    // Valid native killer and mode gate before accessing any fighter pointer.
    lw t0,0x080C(s0)
    sltiu t0,t0,4
    beqz t0,_credited_exit
    nop
    if {defined DK_NATIVE_ONLY} {
    } else {
    include "../Wanted/CreditedKOObserver.asm"
    }
  _after_wanted_observer:
    include "../DraftKing/Resident/CreditedKOObserver.asm"
  _credited_exit:
    lw t9,0x18(sp)
    lw t8,0x1C(sp)
    lw t7,0x20(sp)
    lw t6,0x24(sp)
    lw t5,0x28(sp)
    lw t4,0x2C(sp)
    lw t3,0x30(sp)
    lw t2,0x34(sp)
    lw t1,0x38(sp)
    lw t0,0x3C(sp)
    lw a3,0x40(sp)
    lw a2,0x44(sp)
    lw a1,0x48(sp)
    lw a0,0x4C(sp)
    lw v1,0x50(sp)
    lw v0,0x54(sp)
    lw at,0x58(sp)
    lw ra,0x5C(sp)
    addiu sp,sp,0x60
    // Restore native branch semantics after the DK-only transaction.
    bltz t8,_no_credit
    nop
    // Native BGEZL taken: its LBU delay slot was executed.
    if {defined DK_NATIVE_ONLY} {
    j 0x8013BEB4
    lbu v0,0x03(a2)
    } else {
    j Global.native_entry.fighter.credited_ko_taken_branch
    lbu v0,0x03(a2)
    }
  _no_credit:
    // Native branch-likely not taken: delay LBU must be annulled.
    if {defined DK_NATIVE_ONLY} {
    j 0x8013BE54
    nop
    } else {
    j Global.native_entry.fighter.uncredited_ko_fallthrough
    nop
    }
}
