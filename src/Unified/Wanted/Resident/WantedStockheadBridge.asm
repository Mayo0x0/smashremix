scope WantedBountyRushCore {
  stockhead_bridge_:
    li t0,VersusModeState.wanted_selected
    lw t0,0(t0)
    beqz t0,_normal
    nop
    li t0,VersusModeState.br_mode_flag
    lw t0,0(t0)
    bnez t0,_normal
    nop
    li t0,Global.current_screen
    lbu t0,0(t0)
    addiu t1,r0,0x16
    bne t0,t1,_normal
    nop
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
    jal select_once_
    nop
    // Restore T9, saved at +0x18: the native caller owns this value.
    // The original K49 no-op pair inadvertently discarded it after the
    // WANTED selector returned.  Keep the native All Guns match-start hook.
    lw t9,0x18(sp)
    nop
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
  _normal:
    j DraftKingStockpileHUD.native_emblem_epilogue_
    nop
}
