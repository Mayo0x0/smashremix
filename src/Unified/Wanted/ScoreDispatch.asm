scope WantedResultsM5E {
  score_dispatch_:
    // t6/t7 are the documented TimedStock scorer scratch registers.
    lui t6,(((VersusModeState.wanted_selected) + 0x8000) >> 16)
    lw t7,VersusModeState.wanted_selected & 0xFFFF(t6)          // WANTED mode selected
    beqz t7,_original_score
    nop
    lw t7,VersusModeState.br_mode_flag & 0xFFFF(t6)          // BR active -> exact inherited path
    bnez t7,_original_score
    nop
    lw t7,WantedBountyRushCore.first_winner_latched & 0xFFFF(t6)          // at least one credited bounty KO
    beqz t7,_original_score
    nop
    lw t7,WantedBountyRushCore.first_winner_port & 0xFFFF(t6)          // winning hunter zero-based port
    sltiu t6,t7,4             // only four native WANTED winner ports
    beqz t6,_original_score
    nop
    andi t7,t7,3             // native winner port 0..3; no surrogate mapping
    xor v0,a0,t7             // score winner proxy; native P1-P4 only
    sltiu v0,v0,1
    sll v0,v0,24             // sole winner 0x01000000, others 0
    jr ra
    nop
  _original_score:
    j DKTimeoutScore.dispatch_
    nop
}
