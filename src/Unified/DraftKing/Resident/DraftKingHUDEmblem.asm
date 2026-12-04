scope DraftKingStockpileHUD {
    native_emblem_epilogue_:
        // Same caller-owned frame as the original native epilogue.
        // Create a local frame to protect return state for subsequent native
        // cleanup and preserve the original native P6 builder effects.
        addiu sp, sp, -0x20
        sw ra, 0x1C(sp)
        sw a0, 0x18(sp)
        sw a1, 0x14(sp)
        sw a2, 0x10(sp)

        li t0, Global.current_screen
        lbu t1, 0(t0)
        addiu t2, r0, 0x16
        bne t1, t2, _native_end
        nop
        li t0, VersusModeState.draft_selected
        lw t1, 0(t0)
        beqz t1, _native_end
        nop
    if !{defined DK_NATIVE_ONLY} {
        li t0, VersusModeState.br_mode_flag // BR-active flag
        lw t1, 0(t0)
        bnez t1, _native_end
        nop
    }
        li t0, DraftKingCore.phase
        lw t1, 0(t0)
        addiu t2, r0, 1
        bne t1, t2, _native_end
        nop
        jal setup_hud_
        nop
    _native_end:
        lw a2, 0x10(sp)
        lw a1, 0x14(sp)
        lw a0, 0x18(sp)
        lw ra, 0x1C(sp)
        addiu sp, sp, 0x20
        // Preserve the preexisting P6 epilogue, including its RA and
        // native constructor cleanup destination.
        lw ra, 0x0054(sp)
    if {defined DK_NATIVE_ONLY} {
        j 0x8010F73C // native epilogue after RA load and FPU restore
        nop
    } else {
        j Global.native_entry.hud.setup_native_resume
        nop
    }
}
