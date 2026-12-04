scope DraftKingCore {
begin_:
    lui t0,(((DraftKingStockpileHUD.sr_file_pointer) + 0x8000) >> 16)
    addiu t1,t0,((DraftKingStockpileHUD.sr_file_pointer) & 0xFFFF)
    addiu t2,t0,((DraftKingCore.phase) & 0xFFFF)
_reset:
    sw r0,0(t2)
    addiu t2,t2,4
    bne t2,t1,_reset
    or v0,r0,r0
    addiu t1,a0,-1
    sltiu t1,t1,254
    beqz t1,_begin_return
    nop
    sw a0,DraftKingCore.bucket_remaining & 0xFFFF(t0)
    sw a0,DraftKingCore.bucket_initial & 0xFFFF(t0)
    addiu v0,r0,1
    sw v0,DraftKingCore.phase & 0xFFFF(t0)
_begin_return:
    jr ra
    nop
credited_ko_:
    sltiu t0,a0,4
    beqz t0,_ko_return
    or v0,r0,r0
    sltiu t0,a1,4
    beqz t0,_ko_return
    nop
    beq a0,a1,_ko_return
    lui t0,(((DraftKingCore.phase) + 0x8000) >> 16)
    lw t1,DraftKingCore.phase & 0xFFFF(t0)
    addiu t2,r0,1
    bne t1,t2,_ko_return
    lw t3,DraftKingCore.bucket_remaining & 0xFFFF(t0)
    beqz t3,_ko_return
    sll t4,a0,2
    addu t5,t0,t4
    lw t6,DraftKingCore.stocks_earned & 0xFFFF(t5)
    sltiu t7,t6,254
    beqz t7,_ko_return
    addiu t6,t6,1
    sw t6,DraftKingCore.stocks_earned & 0xFFFF(t5)
    addiu t3,t3,-1
    sw t3,DraftKingCore.bucket_remaining & 0xFFFF(t0)
    bnez t3,_ko_return
    addiu v0,r0,1
    addiu t2,r0,2
    sw t2,DraftKingCore.phase & 0xFFFF(t0)
    sw r0,DraftKingCore.safe_streak & 0xFFFF(t0)
_ko_return:
    jr ra
    nop
// Leaf tick, integrates sole live safe_callback_ caller. 0x5758 roster,
// 575C ticks, 5760 successes, 5764 held_timer, 5768 valid, 576C armed.
tick_:
    lui t0,(((DraftKingCore.phase) + 0x8000) >> 16)
    lw t2,DraftKingCore.phase & 0xFFFF(t0)
    addiu t3,t2,-1
    sltiu t3,t3,2
    beqz t3,_tick_return
    lui t1,0x800A
    lbu t3,0x4D19(t1)
    addiu t4,r0,1
    bne t3,t4,_tick_return
    lw t3,DKSafetyGateLive.held_timer_valid & 0xFFFF(t0)
    bnez t3,_restore_timer
    lw t4,0x4D1C(t1)
    sw t4,DKSafetyGateLive.held_timer & 0xFFFF(t0)
    addiu t3,r0,1
    b _timer_done
    sw t3,DKSafetyGateLive.held_timer_valid & 0xFFFF(t0)
_restore_timer:
    lw t4,DKSafetyGateLive.held_timer & 0xFFFF(t0)
    sw t4,0x4D1C(t1)
_timer_done:
    lw t6,0x50E8(t1)
    beqz t6,_tick_return
    lw t5,DKSafetyGateLive.roster_mask & 0xFFFF(t0)
    or t8,r0,r0
    addiu t7,r0,1
    addiu t9,r0,16
_roster_loop:
    lw t3,0x78(t6)
    beqz t3,_next
    nop
    lw t4,0x84(t3)
    beqz t4,_next
    nop
    or t5,t5,t7
    lw t3,0x04(t4)
    beqz t3,_next
    nop
    lw t3,0x14C(t4)
    bnez t3,_next
    nop
    lw t3,0xEC(t4)
    addiu t3,t3,1
    beqz t3,_next
    nop
    or t8,t8,t7
_next:
    sll t7,t7,1
    bne t7,t9,_roster_loop
    addiu t6,t6,0x74
    sw t5,DKSafetyGateLive.roster_mask & 0xFFFF(t0)
    lw t3,DKSafetyGateLive.ticks & 0xFFFF(t0)
    addiu t3,t3,1
    sw t3,DKSafetyGateLive.ticks & 0xFFFF(t0)
    addiu t3,r0,2
    bne t2,t3,_tick_return
    andi t5,t5,0xF
    beqz t5,_unsafe
    and t8,t8,t5
    bne t8,t5,_unsafe
    lw t3,DraftKingCore.safe_streak & 0xFFFF(t0)
    addiu t3,t3,1
    sw t3,DraftKingCore.safe_streak & 0xFFFF(t0)
    sltiu t4,t3,6
    bnez t4,_tick_return
    nop
    addiu t2,r0,3
    sw t2,DraftKingCore.phase & 0xFFFF(t0)
    lw t3,DKSafetyGateLive.successes & 0xFFFF(t0)
    addiu t3,t3,1
    sw t3,DKSafetyGateLive.successes & 0xFFFF(t0)
    lw t6,0x50E8(t1)
    beqz t6,_tick_return
    addiu t7,r0,4
_clear_loop:
    sw r0,0x30(t6)
    sw r0,0x34(t6)
    addiu t7,t7,-1
    bnez t7,_clear_loop
    addiu t6,t6,0x74
    jr ra
    nop
_unsafe:
    sw r0,DraftKingCore.safe_streak & 0xFFFF(t0)
_tick_return:
    jr ra
    nop
    packed_end_:
}
