include "../P6/ResultsTitleRuntime.asm"
fill 0xC, 0 // original zero padding
include "../P6/AIEnemyRecognitionRuntime.asm"
scope BRRandomResultsFix {
    p5_recent_randoms_table:
    db -1,-1,-1,-1,-1,-1,0,0
    fill 0x08, 0x00                     // helper begins at 0x805ADE10

    // a0 = candidate exact fighter ID
    // returns v0 = 1 accept / 0 reroll
    p5_history_gate_:
    addiu   sp, sp, -0x18
    sw      ra, 0x0014(sp)
    sw      a0, 0x0010(sp)

    lui     t0, (BRRandomResultsFix.p5_recent_randoms_table >> 16)
    ori     t0, t0, (BRRandomResultsFix.p5_recent_randoms_table & 0xFFFF)              // private P5 history bucket
    lbu     t1, 0x0007(t0)              // current ring index 0..5

    // R3 immediate-repeat rule: inspect the previous accepted slot first.
    addiu   t2, t1, -1
    bgez    t2, _p5_hist_prev_ready
    nop
    ori     t2, r0, 0x0005
    _p5_hist_prev_ready:
    addu    t3, t0, t2
    lbu     t4, 0x0000(t3)
    beq     t4, a0, _p5_hist_reject
    nop

    // Pending candidate occupies the current slot, matching native R3.
    addu    t3, t0, t1
    sb      a0, 0x0000(t3)

    ori     t5, r0, 0x0006
    or      t6, r0, r0                  // count matches including pending slot
    _p5_hist_count_loop:
    addiu   t5, t5, -1
    bltz    t5, _p5_hist_count_done
    nop
    addu    t7, t0, t5
    lbu     t7, 0x0000(t7)
    bne     t7, a0, _p5_hist_count_loop
    nop
    addiu   t6, t6, 0x1
    b       _p5_hist_count_loop
    nop

    _p5_hist_count_done:
    addiu   t7, t6, -1                 // older occurrences only
    blez    t7, _p5_hist_accept
    nop

    // Native R3 passes total matches including pending candidate. Therefore
    // one older occurrence -> random(2): 50% acceptance; two -> random(3), etc.
    or      a0, t6, r0
    jal     GLOBAL_RANDOM_SAFE
    nop
    bnez    v0, _p5_hist_reject
    nop

    _p5_hist_accept:
    lui     t0, (BRRandomResultsFix.p5_recent_randoms_table >> 16)
    ori     t0, t0, (BRRandomResultsFix.p5_recent_randoms_table & 0xFFFF)
    lbu     t1, 0x0007(t0)
    addiu   t1, t1, 0x1
    sltiu   t2, t1, 0x0006
    bnez    t2, _p5_hist_store_index
    nop
    or      t1, r0, r0
    _p5_hist_store_index:
    sb      t1, 0x0007(t0)
    ori     v0, r0, 0x0001
    b       _p5_hist_return
    nop

    _p5_hist_reject:
    or      v0, r0, r0

    _p5_hist_return:
    lw      ra, 0x0014(sp)
    addiu   sp, sp, 0x18
    jr      ra
    nop

}
fill 0x1C, 0 // original zero padding
scope BRRandomResultsFix {
    p5_full_roster_exact_history_:
    addiu   sp, sp, -0x20
    sw      ra, 0x001C(sp)
    sw      s0, 0x0018(sp)
    sw      s1, 0x0014(sp)

    lui     t8, (CharacterSelect._recent_randoms_lookup.placeholder_port >> 16)
    ori     t8, t8, (CharacterSelect._recent_randoms_lookup.placeholder_port & 0xFFFF)
    lw      t9, 0x0000(t8)
    sw      t9, 0x0010(sp)              // preserve caller picker-port state
    addiu   t9, r0, -1
    sw      t9, 0x0000(t8)              // P5 must not use P1 native history

    _p5_reroll:
    or      s1, r0, r0                  // owner-proven P1 picker base context
    jal     RANDOM_PICKER
    nop
    or      s0, v0, r0                  // candidate exact fighter ID

    // Owner-tested P5 exclusion source: finalized match-state P1-P4 entries.
    lui     s1, ((Global.vs.p1) >> 16)
    ori     s1, s1, (Global.vs.p1 & 0xFFFF)
    or      t0, r0, r0

    _p5_check_loop:
    lbu     t1, MATCH_TYPE_OFF(s1)
    ori     t2, r0, 0x0002
    beq     t1, t2, _p5_next
    nop
    lbu     t3, MATCH_CHAR_OFF(s1)
    beq     t3, s0, _p5_reroll
    nop

    _p5_next:
    addiu   s1, s1, GLOBAL_VS_STRIDE
    addiu   t0, t0, 0x1
    sltiu   t1, t0, 0x0004
    bnez    t1, _p5_check_loop
    nop

    // Current-match uniqueness passed; now apply P5's private R3-style history.
    jal     p5_history_gate_
    or      a0, s0, r0
    beqz    v0, _p5_reroll
    nop

    j       K76PrivateFighterHistory.p5_results_character_adapter_
    sw      s0, 0x0040(sp)              // caller sp+0x20: descriptor kind
    private_history_random_restore_picker_port:
    ori     t8, t8, (CharacterSelect._recent_randoms_lookup.placeholder_port & 0xFFFF)
    lw      t9, 0x0010(sp)
    sw      t9, 0x0000(t8)              // restore caller picker-port state

    // Preserve the successful candidate in v0 as the pre-history helper did.
    or      v0, s0, r0
    lw      s1, 0x0014(sp)
    lw      s0, 0x0018(sp)
    lw      ra, 0x001C(sp)
    addiu   sp, sp, 0x20
    jr      ra
    nop

}
fill 0x4C, 0 // original zero padding
