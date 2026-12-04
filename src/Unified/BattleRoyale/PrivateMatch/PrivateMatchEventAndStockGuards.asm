    // Existing match-event callbacks and native fallbacks; retain original register handling.
    OS.align(64) // preserve verified original alignment
    private_match_event_wrappers_:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, private_bridge_match_reset_native_callback
        nop
        addiu a1, r0, 0x6
        lui t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) & 0xFFFF)
        lbu t1, 0x9(t0)
        sw t1, 0x0(t0)
    private_bridge_match_reset_native_callback:
        jal PrivateMatchResults.private_match_reset_
        sw r0, 0x284(t0)
        lw ra, 0x1c(sp)
        jr ra
        addiu sp, sp, 0x20
    private_status_flag_write_guard_:
        sb t5, 0x18d(s8)
        lbu t6, 0x0(v1)
        beqz t6, private_bridge_status_native_continuation
        nop
        addiu sp, sp, -0x8
        sw t0, 0x0(sp)
        sw t1, 0x4(sp)
        lbu t0, 0xd(s8)
        addiu t1, r0, 0x4
        bne t0, t1, private_bridge_status_restore_saved_registers
        nop
        lui t0, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t0, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t0, private_bridge_status_restore_saved_registers
        nop
        nop
    private_bridge_status_restore_saved_registers:
        lw t0, 0x0(sp)
        lw t1, 0x4(sp)
        addiu sp, sp, 0x8
    private_bridge_status_native_continuation:
        j Global.native_entry.fighter.private_status_resume
        private_bridge_shield_check_native_port:
        sltiu at, t1, 0x4
        beqz at, private_bridge_shield_use_default_color
        nop
        sll t2, t1, 0x2
        lui t3, (K76RecoveredState.shield_css_state >> 16)
        ori t3, t3, (K76RecoveredState.shield_css_state & 0xFFFF)
        addu t2, t2, t3
        lw t2, 0x0(t2)
        j Shield.color_fix_.shield_apply_color_setting
        nop
    private_bridge_shield_use_default_color:
        or t2, r0, r0
        j Shield.color_fix_.shield_apply_color_setting
        nop
        sltiu at, t1, 0x4
        beqz at, private_bridge_parry_native_bubble_check
        nop
        j Parry.direct_hit_parry_bubble_check.parry_increment_attacker_counter
        nop
    private_bridge_parry_native_bubble_check:
        j Parry.direct_hit_parry_bubble_check.parry_restore_hit_counter_registers
        nop
        sltiu at, t1, 0x4
        beqz at, private_bridge_parry_skip_private_hitlag
        nop
        j Parry.apply_attacker_extra_hitlag.parry_read_attacker_hit_counter
        nop
    private_bridge_parry_skip_private_hitlag:
        j Parry.apply_attacker_extra_hitlag._end
        nop
        nop
        legacy_hud_context_entry: // original emitted word; overlapping legacy references preserved
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        jal private_bridge_reset_legacy_tech_state
        daddu s0, r0, a0
        jal private_hud_update_callback_
        or a0, s0, r0
        beqz t0, private_bridge_hud_dispatch_legacy_record
        nop
        nop
        lbu t1, 0x191(t0)
        andi t1, t1, 0xf0
        ori t1, t1, 0x1
        nop
    private_bridge_hud_dispatch_legacy_record:
        j private_bridge_hud_load_legacy_record
        nop
        jr ra
        addiu sp, sp, 0x20
        nop
        nop
    private_bridge_hud_restore_registers:
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        jr ra
        addiu sp, sp, 0x20
        addiu sp, sp, -0x10
        sw t0, 0x0(sp)
        sw t1, 0x4(sp)
        sw t3, 0x8(sp)
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, private_bridge_hud_restore_context_registers
        nop
        lui t0, 0x800a
        lbu t1, 0x4d19(t0)
        addiu t3, r0, 0x1
        bne t1, t3, private_bridge_hud_restore_context_registers
        nop
        lui t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) & 0xFFFF)
        lw t1, 0x0(t0)
        andi t1, t1, 0x3f
        beqz t1, private_bridge_hud_restore_context_registers
        nop
        addiu t3, t1, -0x1
        and t3, t3, t1
        bnez t3, private_bridge_hud_restore_context_registers
        nop
        lw t0, 0x0(sp)
        lw t1, 0x4(sp)
        lw t3, 0x8(sp)
        addiu sp, sp, 0x10
        lui t9, 0x8011
        ori t9, t9, 0x4c80
        j Global.native.trigger_match_end_
        nop
    private_bridge_hud_restore_context_registers:
        lw t0, 0x0(sp)
        lw t1, 0x4(sp)
        lw t3, 0x8(sp)
        addiu sp, sp, 0x10
        j K76VsMode.match_start_state_bridge_
        nop
    if pc() - private_match_event_wrappers_ != 0x1F4 {
        error "private_match_event_wrappers_ recovered size changed"
    }

    include "NativeStockWriteGuards.asm"
    // Existing unit scalar table (ten entries), preserved in the historical gap.
    private_unit_scalars:
    float32 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0

    // Temporarily set private AI dispatch context; calculate private HUD position from native anchors.
