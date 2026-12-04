// Included inside DKLiveStockpile.credit_after_native_; uses its saved caller frame.
    // K2 / REJECTED V3 repair (source-level only, NOT a RAM safety claim):
    // Do not execute a WANTED helper from the shared native KO path unless
    // the WANTED variant is active in gameplay and its bounty is initialized.
    // Checking inside the helper is NOT safe when the helper's executable RAM
    // has been overwritten (owner observed 00000001 at 805B3164/3168).
    // Each MIPS branch uses an explicitly safe delay slot. The common DK
    // dispatch below still runs exactly as before on non-WANTED KOs.
    lui t0,(((VersusModeState.wanted_selected) + 0x8000) >> 16)
    lw t1,VersusModeState.wanted_selected & 0xFFFF(t0)           // WANTED selected
    beqz t1,_after_wanted_observer
    lw t2,VersusModeState.br_mode_flag & 0xFFFF(t0)           // BR must be off (safe delay slot)
    bnez t2,_after_wanted_observer
    lw t1,WantedBountyRushCore.initialized & 0xFFFF(t0)           // bounty initialized (safe delay slot)
    beqz t1,_after_wanted_observer
    nop
    lui t1,((Global.current_screen + 0x8000) >> 16)
    lbu t1,Global.current_screen & 0xFFFF(t1)          // current scene, byte at Global.current_screen
    addiu t2,r0,Global.screen.VS_BATTLE           // gameplay scene only
    bne t1,t2,_after_wanted_observer
    nop
    // K3 historical safety correction: the old 805B3160 observer
    // executed in RAM that the owner observed overwritten on bounty KOs.
    // Enter the existing 805B5848 winner-gate allocation directly instead;
    // no KO instruction executes in 805B3160..31BF on this call path.
    // Contract: t0 is 0x805B0000 from the WANTED guard above; the
    // helper checks victim=bounty, hunter!=victim, active roster, first win.
    // The helper returns via jr ra; DK receives its own independent gate.
    jal WantedBountyRushOpponentKOGate4P.verify_then_latch_
    nop
