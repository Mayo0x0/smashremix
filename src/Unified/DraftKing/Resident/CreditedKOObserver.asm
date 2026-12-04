// Included after the WANTED observer in the shared credited-KO bridge.
    // Avoid dependency on an untrusted helper side effect: rebuild the DK
    // flag directly, irrespective of whether the observer was called.
    lui t0,((VersusModeState.draft_selected + 0x8000) >> 16)
    lw t0,VersusModeState.draft_selected & 0xFFFF(t0)
    beqz t0,_credited_exit
    nop
    if !{defined DK_NATIVE_ONLY} {
    li t0,VersusModeState.br_mode_flag
    lw t0,0(t0)
    bnez t0,_credited_exit
    nop
    }
    li t0,Global.current_screen
    lbu t0,0(t0)
    addiu t1,r0,0x16
    bne t0,t1,_credited_exit
    nop
    // Diagnostic proof of execution in the DK gameplay match.
    li t0,K76DraftDiagnostics.credited_attempts
    lw t1,0(t0)
    addiu t1,t1,1
    sw t1,0(t0)
    lw a0,0x080C(s0)
    lbu a1,0x0D(s0)
    jal DraftKingPhase1NativeAdapter.credited_native_
    nop
    beqz v0,_credited_exit
    nop
    li t0,K76DraftDiagnostics.credited_successes
    lw t1,0(t0)
    addiu t1,t1,1
    sw t1,0(t0)
