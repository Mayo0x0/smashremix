scope WantedBountyRushCPUSafe {
  native_target_if_bounty_eliminated_:
    lui t5,(((WantedBountyRushCore.first_winner_port) + 0x8000) >> 16)
    lw t3,WantedBountyRushCore.first_winner_port & 0xFFFF(t5)
    addiu t5,r0,-2
    beq t3,t5,_dead_bounty
    nop
    j WantedHunterCompetition.filter_candidate_
    nop
    j _reject
    nop
  _dead_bounty:
    // Original bounty must never be reacquired once its KO is latched.
    bne t4,t1,_allow
    nop
    j _reject
    nop

  hunter_refresh_after_bounty_sd_:
    lui t3,(((WantedBountyRushCore.first_winner_port) + 0x8000) >> 16)
    lw t4,WantedBountyRushCore.first_winner_port & 0xFFFF(t3)
    addiu t5,r0,-2
    bne t4,t5,_choose_target_far
    nop
    // Clear only an incumbent pointer to the eliminated bounty. Retain
    // live hunter targets and leave native Smash Remix behavior untouched.
    lui t3,0x800A
    addiu t3,t3,0x4D80
    sll t4,t2,7
    sll t5,t2,3
    subu t4,t4,t5
    sll t5,t2,2
    subu t4,t4,t5
    addu t3,t3,t4
    lw t3,0(t3)
    lw t4,0x01FC(s0)
    bne t3,t4,_exit
    nop
    sw r0,0x01FC(s0)
    j _exit
    nop

  // Executed from the common native credited/uncredited stock-loss bridge.
  // Native t6 is the pre-KO 0-based stock count (0 for the one-life case),
  // s0 the victim fighter. Preserve native t0,t1,t2; return native t9 set
  // by the bridge to t6-1. No new KO, stock, or Results behavior.
  latch_bounty_eliminated_on_native_ko_:
    addiu sp,sp,-0x10
    sw t0,0x00(sp)
    sw t1,0x04(sp)
    sw t2,0x08(sp)
    lui t0,(((VersusModeState.wanted_selected) + 0x8000) >> 16)
    lw t1,VersusModeState.wanted_selected & 0xFFFF(t0)
    beqz t1,_latch_return
    lw t1,VersusModeState.br_mode_flag & 0xFFFF(t0)
    bnez t1,_latch_return
    lw t1,WantedBountyRushCore.first_winner_latched & 0xFFFF(t0)
    bnez t1,_latch_return
    lw t1,WantedBountyRushCore.wanted_port & 0xFFFF(t0)
    lbu t2,0x000D(s0)
    bne t1,t2,_latch_return
    nop
    bnez t6,_latch_return
    addiu t1,r0,-2
    sw t1,WantedBountyRushCore.first_winner_port & 0xFFFF(t0)
  _latch_return:
    lw t0,0x00(sp)
    lw t1,0x04(sp)
    lw t2,0x08(sp)
    addiu sp,sp,0x10
    jr ra
    nop
}
