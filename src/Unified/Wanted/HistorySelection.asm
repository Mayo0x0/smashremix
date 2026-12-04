scope WantedBountyRushCore {
  choose_history_:
    addiu sp,sp,-0x20
    sw ra,0x1C(sp)
    sw s0,0x18(sp)
    sw s1,0x14(sp)
    or s0,a0,r0                 // active mask survives RNG subcalls
  _history_retry:
    addiu a0,r0,4
    jal Global.get_random_int_safe_   // uniform zero-based P1..P4
    nop
    or s1,v0,r0                 // proposed port survives RNG subcalls
    addiu t0,r0,1
    sllv t0,t0,s1
    and t0,t0,s0
    beqz t0,_history_retry     // never pick a disconnected/inactive port
    nop
    li t0,history_last
    lw t1,0(t0)
    beq s1,t1,_history_retry   // 0% if most recently chosen
    nop
    lw t1,4(t0)
    beq s1,t1,_history_25
    nop
    lw t1,8(t0)
    bne s1,t1,_history_accept  // all older cases have weight 4
    nop
    // 50% of the full weight for the 3-matches-ago bounty.
    addiu a0,r0,2
    jal Global.get_random_int_safe_
    nop
    beqz v0,_history_accept
    nop
    b _history_retry
    nop
  _history_25:
    // 25% of the full weight for the 2-matches-ago bounty.
    addiu a0,r0,4
    jal Global.get_random_int_safe_
    nop
    beqz v0,_history_accept
    nop
    b _history_retry
    nop
  _history_accept:
    // Shift only after an accepted choice, not on each proposal.
    li t0,history_last
    lw t1,4(t0)
    lw t2,0(t0)
    sw t1,8(t0)
    sw t2,4(t0)
    sw s1,0(t0)
    lw t1,12(t0)
    addiu t1,t1,1
    sw t1,12(t0)               // persistent selection serial
    or v0,s1,r0
    lw s1,0x14(sp)
    lw s0,0x18(sp)
    lw ra,0x1C(sp)
    jr ra
    addiu sp,sp,0x20
}
