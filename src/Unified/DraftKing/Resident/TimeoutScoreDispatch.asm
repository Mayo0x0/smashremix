scope DKTimeoutScore {
  dispatch_:
    li t6,VersusModeState.draft_selected
    lw t6,0(t6)
    beqz t6,_normal
    nop
    if !{defined DK_NATIVE_ONLY} {
    li t6,VersusModeState.br_mode_flag  // BR match active => never DK timeout override
    lw t6,0(t6)
    bnez t6,_normal
    nop
    }
    li t6,DraftKingCore.phase
    lw t6,0(t6)
    addiu t7,r0,3
    bne t6,t7,_normal
    nop
    // Reuse *exactly* the already installed stock-first Tag Tug score code.
    // It obtains stocks from current native battle state, not the initial
    // DK bucket nor the Phase 1 KO count.
    j TimedStock.score_fix_._tug_of_war   // approved parent runtime Tug-of-War stock-first scorer
    nop
  _normal:
    j TimedStock.score_fix_   // approved parent runtime standard scorer
    nop
}
