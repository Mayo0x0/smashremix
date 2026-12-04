scope K76NativeMatchHistory {
    p5_damage_hud_position_and_visibility_:
        lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
        beqz t8, p5_damage_hud_native_position_store
        nop
        lui t8, 0x3f1a
        sw t8, 0xc(t1)
        j Stamina.stamina_dark_
        nop
    p5_damage_hud_native_position_store:
        swc1 f14, 0xc(t1)
        j Stamina.stamina_dark_
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, p5_damage_hud_resume_native_draw
        nop
        lw t2, 0x84(a0)
        sltiu at, t2, 0x4
        beqz at, p5_damage_hud_resume_native_draw
        nop
        or t6, a0, r0
        or t7, ra, r0
        or a0, t2, r0
        jal native_port_stock_lookup_
        nop
        or ra, t7, r0
        or a0, t6, r0
        bltz v0, p5_damage_hud_resolve_eliminated_record
        nop
        lw t2, 0x84(a0)
        lw t3, 0x74(a0)
        beqz t3, p5_damage_hud_resume_native_draw
        nop
        sll t2, t2, 0x2
        lui t4, ((K76BRHudTables.stockhead_x + 0x8000) >> 16)
        addiu t4, t4, (K76BRHudTables.stockhead_x & 0xFFFF)
        addu t4, t4, t2
        lw t5, 0x0(t4)
        sw t5, 0x58(t3)
        lui t5, 0x4339
        sw t5, 0x5c(t3)
    p5_damage_hud_resume_native_draw:
        j Render.TEXTURE_RENDER_
        nop
        jr ra
        nop
    p5_damage_hud_resolve_eliminated_record:
        addiu t3, r0, 0x6c
        multu t2, t3
        mflo t3
        lui t4, 0x8013
        addiu t4, t4, 0x1598
        addu t4, t4, t3
        sb r0, 0x69(t4)
        jr ra
        nop
    if pc() - p5_damage_hud_position_and_visibility_ != 0xD0 {
        error "p5_damage_hud_position_and_visibility_ recovered size changed"
    }

    // Existing match setup, P5 native stockhead construction, per-port visibility and scale updates.
}
