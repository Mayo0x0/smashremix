scope K76NativeMatchHistory {
    clear_port_record_b_:
        addiu sp, sp, -0x10
        sw t0, 0x4(sp)
        sw t1, 0x8(sp)
        lui t0, (K76RecoveredState.taunt_spawn_item >> 16)
        ori t0, t0, (K76RecoveredState.taunt_spawn_item & 0xFFFF)
        bnezl a0, clear_record_b_check_port_2
        sw r0, 0x0(t0)
    clear_record_b_check_port_2:
        ori t1, r0, 0x1
        bnel a0, t1, clear_record_b_check_port_3
        sw r0, 0x4(t0)
    clear_record_b_check_port_3:
        ori t1, r0, 0x2
        bnel a0, t1, clear_record_b_check_port_4
        sw r0, 0x8(t0)
    clear_record_b_check_port_4:
        ori t1, r0, 0x3
        bnel a0, t1, clear_record_b_check_port_5
        sw r0, 0xc(t0)
    clear_record_b_check_port_5:
        ori t1, r0, 0x4
        bnel a0, t1, clear_record_b_restore_frame
        sw r0, 0x10(t0)
    clear_record_b_restore_frame:
        lw t0, 0x4(sp)
        lw t1, 0x8(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
    if pc() - clear_port_record_b_ != 0x60 {
        error "clear_port_record_b_ recovered size changed"
    }

    // Identity equality and the original random reroll/return adapters.
    random_identity_and_retry_:
        xor v0, a0, a1
        sltiu v0, v0, 0x1
        jr ra
        nop
    br_random_retry_entry:
        j K76PrivateFighterHistory.private_history_random_pick_unique_
        nop
    native_reroll_loop:
        jal CharacterSelect.get_random_char_id_
        nop
        or a0, v0, r0
        jal K76NativeRandom.br_native_unique_character_
        or a1, s1, r0
        beqz v1, native_reroll_loop
        nop
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
        nop
        ori v0, r0, 0x1
        jr ra
    if pc() - clear_port_record_b_ != 0xAC {
        error "random_identity_and_retry_ recovered size changed"
    }

    // BR-mode guarded stockhead and HUD placement adapters.
    private_stockhead_native_bridges_:
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, stockhead_bridge_hide_series_logo
        nop
        sh r0, 0x14(v0)
        jr ra
        lui a2, 0x8013
    stockhead_bridge_hide_series_logo:
        j DragonKingHUD.hide_series_logo_
        nop
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, stockhead_bridge_resume_native_draw
        nop
        lw t2, 0x84(a0)
        sltiu at, t2, 0x4
        beqz at, stockhead_bridge_resume_native_draw
        nop
        lw t3, 0x74(a0)
        beqz t3, stockhead_bridge_resume_native_draw
        nop
        sll t2, t2, 0x2
        lui t4, ((K76BRHudTables.stockhead_x + 0x8000) >> 16)
        addiu t4, t4, (K76BRHudTables.stockhead_x & 0xFFFF)
        addu t4, t4, t2
        lw t5, 0x0(t4)
        sw t5, 0x58(t3)
        lui t5, 0x4339
        sw t5, 0x5c(t3)
    stockhead_bridge_resume_native_draw:
        j Render.TEXTURE_RENDER_
        lui t0, (((K76PrivateMatchStorage.p5_match_record + 0x2B) + 0x8000) >> 16)
        lb t1, K76PrivateMatchStorage.p5_match_record + 0x2B & 0xFFFF(t0)
        bltz t1, stockhead_bridge_hide_eliminated_p5
        nop
        lw t2, 0x74(a0)
        bnez t2, stockhead_bridge_native_active_draw
        nop
        j P5StockheadOwnershipK76.later_entry_
        nop
    stockhead_bridge_native_active_draw:
        j Render.TEXTURE_RENDER_
        nop
    stockhead_bridge_hide_eliminated_p5:
        lui t2, 0x8013
        addiu t2, t2, 0x1748
        sb r0, 0x69(t2)
        jr ra
        nop
    if pc() - clear_port_record_b_ != 0x160 {
        error "private_stockhead_native_bridges_ recovered size changed"
    }

    // Reset native picker port or reroll using the private exact-identity check.
}
