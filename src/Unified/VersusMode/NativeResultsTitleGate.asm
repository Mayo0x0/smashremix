    mode_is_br_or_dk_:
    if {defined BR_NATIVE_ONLY} {
        lui t0, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t0, VersusModeState.br_mode_flag & 0xFFFF(t0)
        jr ra
        nop
    } else {
        // Fit the three-flag gate into the original seven instructions.
        // at is used only as scratch: BRResultsTitleFix restores native
        // at=0x41E8 before returning to the Results/No Contest code.
        // The final OR executes in JR's delay slot. MIPS load delay is safe.
        lui     t0, ((VersusModeState.draft_selected + 0x8000) >> 16)
        lw      t1, VersusModeState.draft_selected & 0xFFFF(t0)        // Draft King mode selected
        lw      at, VersusModeState.wanted_selected & 0xFFFF(t0)        // WANTED: Bounty Rush selected
        lw      t0, VersusModeState.br_mode_flag & 0xFFFF(t0)        // Battle Royale active
        or      t1, t1, at           // DK or WANTED
        jr      ra
        or      t0, t0, t1           // BR or DK or WANTED
    }
