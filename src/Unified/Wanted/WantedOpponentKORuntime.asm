scope WantedBountyRushOpponentKOGate4P {
  verify_then_latch_:
    lbu t1,0x000D(s0)         // native zero-based victim port
    lw t2,WantedBountyRushCore.wanted_port & 0xFFFF(t0)         // selected bounty (load-delay filled below)
    lw t3,0x080C(s0)         // credited killer (validated by K2 caller)
    bne t1,t2,_return       // only victim == bounty can win
    lw t2,WantedBountyRushCore.roster_mask & 0xFFFF(t0)         // delay: saved active native roster mask
    beq t3,t1,_return       // ignore self-credit
    addiu t1,r0,1           // delay: begin one-hot killer mask
    sllv t1,t1,t3           // killer 0..3 guaranteed by calling bridge
    and t2,t2,t1            // filter inactive/absent killers
    beqz t2,_return
    lw t2,WantedBountyRushCore.first_winner_latched & 0xFFFF(t0)        // delay: current winner latch
    nop                     // MIPS load-use separation
    bnez t2,_return         // first qualifying bounty KO wins only
    addiu t2,r0,1           // delay: value to commit on first win
    sw t2,WantedBountyRushCore.first_winner_latched & 0xFFFF(t0)        // set winner latched
    sw t3,WantedBountyRushCore.first_winner_port & 0xFFFF(t0)        // winner = credited active hunter port
  _return:
    jr ra                   // NO jump back into rejected 805B31xx code
    nop
}
