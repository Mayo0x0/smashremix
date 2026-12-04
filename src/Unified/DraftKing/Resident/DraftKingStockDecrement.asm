scope DKStockSafeBridge {
  keep_or_decrement_:
    // t6=input, t9=output. Called with JAL from both native KO sites;
    // branch delay of native JAL computes original sll t3 unchanged.
    // BR and WANTED both use normal native stock logic (even if flags overlap).
    if {defined DK_NATIVE_ONLY} {
    lui t9,((VersusModeState.draft_selected + 0x8000) >> 16)
    } else {
    lui t9,((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t9,VersusModeState.br_mode_flag & 0xFFFF(t9)
    bnez t9,_normal
    lui t9,((VersusModeState.wanted_selected + 0x8000) >> 16)              // branch delay: reset base before WANTED
    lw t9,VersusModeState.wanted_selected & 0xFFFF(t9)           // WANTED: one life, native decrement
    bnez t9,_normal
    lui t9,((VersusModeState.draft_selected + 0x8000) >> 16)              // branch delay: reset base before DK
    }
    lw t9,VersusModeState.draft_selected & 0xFFFF(t9)           // Draft King enabled
    beqz t9,_normal
    lui t9,((DraftKingCore.phase + 0x8000) >> 16)              // branch delay: reset base before phase
    lw t9,DraftKingCore.phase & 0xFFFF(t9)           // Draft King phase
    addiu t9,t9,-1
    sltiu t9,t9,2              // only phases 1,2
    beqz t9,_normal
    nop
  _keep:
    or t9,t6,r0
    jr ra
    nop
  _normal:
    // K21: native KO event (credited or SD/uncredited) owns the transition.
    // This remains the same t9=t6-1 stock result; the helper only latches
    // an independent bounty-eliminated marker for post-SD CPU targeting.
    if {defined DK_NATIVE_ONLY} {
    jr ra
    addiu t9,t6,-1
    } else {
    j WantedBountyRushCPUSafe.latch_bounty_eliminated_on_native_ko_
    addiu t9,t6,-1
    }
}
