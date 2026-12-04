scope WantedBountyRushCPUSafe {
  after_native_:
    // CPU-update epilogue: native calling convention makes T0..T9 and
    // F0/F2/F4/F6 caller-saved. No new stack frame or RAM allocation is
    // needed: this tail never calls another routine and returns to the
    // original S0 restore / SP restore instructions.
    lui t0,(((VersusModeState.wanted_selected) + 0x8000) >> 16)
    lw t1,VersusModeState.wanted_selected & 0xFFFF(t0)
    beqz t1,_exit
    lw t1,VersusModeState.br_mode_flag & 0xFFFF(t0)
    bnez t1,_exit
    lw t1,WantedBountyRushCore.initialized & 0xFFFF(t0)
    beqz t1,_exit
    lw t1,WantedBountyRushCore.first_winner_latched & 0xFFFF(t0)
    bnez t1,_exit
    lui t1,((Global.current_screen + 0x8000) >> 16)
    lbu t1,Global.current_screen & 0xFFFF(t1)
    addiu t2,r0,Global.screen.VS_BATTLE
    bne t1,t2,_exit
    lbu t1,0x000D(s0)
    sltiu t2,t1,4
    beqz t2,_exit
    lw t2,WantedBountyRushCore.roster_mask & 0xFFFF(t0)
    addiu t3,r0,1
    sllv t3,t3,t1
    and t3,t3,t2
    beqz t3,_exit
    lw t2,WantedBountyRushCore.wanted_port & 0xFFFF(t0)
    sltiu t3,t2,4
    beqz t3,_exit
    nop
    // K20: for surviving CPU hunters, clear any stale target after bounty
    // elimination so native find-target can reacquire other live hunters.
    bne t1,t2,WantedBountyRushCPUSafe.hunter_refresh_after_bounty_sd_
    nop
    j WantedBountyRushK26Planner.plan_
    nop

  filter_find_target_:
    // Source: 801329F8, S1=current CPU FT, S0=candidate FT,
    // S2=native candidate-list node. Leave native T0 and S-registers alone.
    // Unlike the wait routine, find-target may reuse T1..T5 in its loop.
    // Save them ONLY on this path, preserving native candidate-list state.
    addiu sp,sp,-0x20
    sw t1,0x00(sp)
    sw t2,0x04(sp)
    sw t3,0x08(sp)
    sw t4,0x0C(sp)
    sw t5,0x10(sp)
    lbu t2,0x000D(s1)
    lbu t4,0x000D(s0)
    addiu v0,r0,1       // 1 = find-target (wait uses 0)
    b _common_gate
    nop

  filter_wait_target_:
    // Source: 80132D58. Native LW T9,0x24(V1) in delay slot.
    // T0 is native result/selection state and is never modified.
    lbu t2,0x000D(a2)
    lbu t4,0x000D(v1)
    or v0,r0,r0
  _common_gate:
    lui t5,(((VersusModeState.wanted_selected) + 0x8000) >> 16)
    lw t1,VersusModeState.wanted_selected & 0xFFFF(t5)   // WANTED flag
    beqz t1,_allow
    lw t3,VersusModeState.br_mode_flag & 0xFFFF(t5)   // BR mode disjoint
    bnez t3,_allow
    lw t1,WantedBountyRushCore.initialized & 0xFFFF(t5)   // bounty initialized
    beqz t1,_allow
    lw t1,WantedBountyRushCore.wanted_port & 0xFFFF(t5)   // selected bounty zero-based port
    or t3,t1,t2        // both CPU and bounty ports must be 0..3
    sltiu t3,t3,4
    beqz t3,_allow
    nop
    beq t2,t1,_allow   // CPU bounty retains native combat policy
    nop
    // K19: hunter AI normally pursues only the bounty. At the instant
    // the bounty loses their only stock, restore native target selection
    // for every surviving CPU hunter (including hunter-vs-hunter fights).
    // Delegate to a separate, source-bounded B9 gap; the 6Fxx code
    // region has no space to grow without overlapping the B7 page.
    j WantedBountyRushCPUSafe.native_target_if_bounty_eliminated_
    nop
  _allow:
    beqz v0,_wait_allow
    nop
  _find_allow:
    lw t1,0x00(sp)
    lw t2,0x04(sp)
    lw t3,0x08(sp)
    lw t4,0x0C(sp)
    lw t5,0x10(sp)
    addiu sp,sp,0x20
    // J at 801329F8 displaces BOTH native loads. The hook delay executes
    // original LW T9,0x24(S0); restore the second native LW V0,0x8E8(S0)
    // in our return jump delay and resume at the following 80132A00.
    j Global.native_entry.ai.find_target_accept_resume
    lw v0,0x08E8(s0)
  _wait_allow:
    addiu v0,a2,0x01CC
    j Global.native_entry.ai.wait_target_accept_resume
    nop
  _reject:
    beqz v0,_wait_reject
    nop
  _find_reject:
    lw t1,0x00(sp)
    lw t2,0x04(sp)
    lw t3,0x08(sp)
    lw t4,0x0C(sp)
    lw t5,0x10(sp)
    addiu sp,sp,0x20
    lw s2,0x0004(s2)    // REQUIRED find-target list advance
    j Global.native_entry.ai.advance_find_target_list        // native loop continuation
    nop
  _wait_reject:
    j Global.native_entry.ai.advance_wait_target_list        // REQUIRED wait-target list advance
    nop
  _exit:
    lw s0,0x0018(sp)   // displaced native epilogue restore
    j Global.native_entry.ai.restore_target_search_frame       // original native SP restore and return
    nop
}

