scope TagSwapCountdownK76 {
    tick_:
        lui t0,(((TagSwapCountdownK76.countdown_) + 0x8000) >> 16)
        lbu t1,TagSwapCountdownK76.countdown_ & 0xFFFF(t0)
        beqz t1,_tick_done
        addiu t1,t1,-1
        sb t1,TagSwapCountdownK76.countdown_ & 0xFFFF(t0)
    _tick_done:
        j K76TagTeamSwap.track_port_stock_transitions_
        lui t0,0x8050 // original dead delay-slot value; callee overwrites t0 before use
    gate_:
        lui v0,((TagSwapCountdownK76.countdown_ + 0x8000) >> 16)
        lbu v0,TagSwapCountdownK76.countdown_ & 0xFFFF(v0)
        beqz v0,K76TagCPUState.tag_cpu_check_pending_stack_flag
        nop
        jr ra
        or v0,r0,r0
    arm_:
        ori t0,r0,20
        sb t0,TagSwapCountdownK76.countdown_ & 0xFFFF(t5)
        lui t5,(((VsRemixMenu.tag_tug_flag) + 0x8000) >> 16)
        j K76TagTeamSwap.swap_countdown_resume
        lw t5,VsRemixMenu.tag_tug_flag & 0xFFFF(t5)
    countdown_:
        dw 0
    if pc() - tick_ != 0x4C {
        error "TagSwapCountdownK76: DK tail length changed"
    }
}
