    // Original bounds and private participant dispatch hooks.
    private_port_native_index_adapters_:
        sltiu k0, a1, 0x4
        bnez k0, private_bridge_index_native_continuation
        nop
        lui k0, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw k0, VersusModeState.br_mode_flag & 0xFFFF(k0)
        beqz k0, private_bridge_index_native_continuation
        nop
        jr ra
        nop
    private_bridge_index_native_continuation:
        j Global.native.make_death_explosion_effect_
        sltiu at, t2, 0x4
        bnez at, private_bridge_projectile_immunity_native_grant
        nop
        beqz t6, private_bridge_projectile_immunity_native_return
        or s1, s7, r0
        j Global.native_entry.fighter.projectile_index_resume
        lw t2, 0x5bc(s1)
    private_bridge_projectile_immunity_native_return:
        j Global.native_entry.fighter.skip_projectile_collision_immune
        lw v0, 0x50(t1)
    private_bridge_projectile_immunity_native_grant:
        j Item.FranklinBadge.grant_projectile_immunity_
        nop
        sltiu at, t7, 0x4
        bnez at, private_bridge_item_immunity_native_grant
        nop
        beqz t9, private_bridge_item_immunity_native_return
        or s1, s7, r0
        j Global.native_entry.fighter.item_index_resume
        lw t7, 0x5bc(s1)
    private_bridge_item_immunity_native_return:
        j Global.native_entry.fighter.skip_item_collision_immune
        lw v0, 0x54(t8)
    private_bridge_item_immunity_native_grant:
        j Item.FranklinBadge.grant_item_immunity_
        private_bridge_franklin_projectile_dispatch:
        j private_history_franklin_first_port_gate
        nop
        nop
        lui at, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        lw t2, K76PrivateFighterHistory.legacy_private_hud_record & 0xFFFF(at)
        j Item.FranklinBadge.grant_projectile_immunity_.franklin_projectile_check_badge
        nop
        lui at, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori at, at, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.grant_projectile_immunity_.franklin_projectile_read_native_badge
        nop
        private_bridge_franklin_item_dispatch:
        j private_history_franklin_second_port_gate
        nop
        nop
        lui at, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        lw t7, K76PrivateFighterHistory.legacy_private_hud_record & 0xFFFF(at)
        j Item.FranklinBadge.grant_item_immunity_.franklin_item_check_badge
        nop
        lui at, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori at, at, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.grant_item_immunity_.franklin_item_read_native_badge
        nop
    if pc() - private_results_state_record != 0xDC {
        error "private_port_native_index_adapters_ recovered size changed"
    }

    // Original private input table and AI Z/L mask branches, including timer setup and native fallback.
    OS.align(64) // preserve verified original alignment
    private_controller_command_continuations_:
        addiu t3, t1, -0x4
        beqz t3, private_bridge_controller_private_hitbox_table
        nop
        j Command.collision_index_resume
        sll t1, t1, 0x2
    private_bridge_controller_private_hitbox_table:
        sll t1, t1, 0x2
        lui t0, ((K76RecoveredState.legacy_command_hitbox_storage) >> 16)
        ori t0, t0, ((K76RecoveredState.legacy_command_hitbox_storage) & 0xFFFF)
        j Command.collision_store_resume
        nop
    private_bridge_fgm_table_index_gate:
        addiu t0, t1, -0x10
        beqz t0, private_bridge_fgm_private_pair_table
        nop
        lui t0, (K76RecoveredState.hitbox_fgm_table >> 16)
        ori t0, t0, (K76RecoveredState.hitbox_fgm_table & 0xFFFF)
        j Command.create_hitbox_
        nop
    private_bridge_fgm_private_pair_table:
        lui t0, (K76RecoveredState.unidentified_pair_initial_values >> 16)
        ori t0, t0, (K76RecoveredState.unidentified_pair_initial_values & 0xFFFF)
        j Command.hitbox_create_resume
        private_bridge_franklin_controller_check:
        addiu at, r0, 0x4
        bne t7, at, private_bridge_franklin_native_controller_table
        nop
        lui at, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        lw at, K76PrivateFighterHistory.legacy_private_hud_record & 0xFFFF(at)
        beqz at, private_bridge_controller_clear_input_bits
        nop
        lw at, 0x850(s1)
        lui t7, (Item.FranklinBadge.reflect_hitbox_struct >> 16)
        ori t7, t7, (Item.FranklinBadge.reflect_hitbox_struct & 0xFFFF)
        bne at, t7, private_bridge_controller_clear_input_bits
        nop
        andi t5, t4, 0xffff
        b private_bridge_controller_resume_native
        andi t7, t6, 0xff7f
    private_bridge_controller_clear_input_bits:
        andi t5, t4, 0xfffb
        andi t7, t6, 0xff7f
    private_bridge_controller_resume_native:
        j Item.FranklinBadge.keep_on_action_change_._return
        nop
    private_bridge_franklin_native_controller_table:
        lui t5, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori t5, t5, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.keep_on_action_change_.franklin_controller_read_native_badge
        nop
        j private_input_state_change
        nop
    private_ai_tech_setup:
        bne t1, at, private_bridge_franklin_second_native_table
        nop
        lui t0, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        addiu t0, t0, ((K76PrivateFighterHistory.legacy_private_hud_record) & 0xFFFF)
    private_bridge_franklin_second_timer_init:
        addiu t3, r0, 0x5a0
        sw t3, 0x0(t0)
        lui t3, (Item.FranklinBadge.reflect_hitbox_struct >> 16)
        ori t3, t3, (Item.FranklinBadge.reflect_hitbox_struct & 0xFFFF)
        sw t3, 0x850(a0)
        lw t3, 0x18c(a0)
        ori t3, t3, 0x400
        sw t3, 0x18c(a0)
        j Item.FranklinBadge.pickup_franklin_badge._end
        nop
    private_bridge_franklin_second_native_table:
        lui t0, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori t0, t0, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.pickup_franklin_badge.franklin_pickup_read_native_badge
        nop
    if pc() - private_controller_command_continuations_ != 0xFC {
        error "private_controller_command_continuations_ recovered size changed"
    }

    // Preserved historical private pointer record. The record schema and
    // interior references are not yet identified; labels retain exact addresses.
    nop // original zero word between recovered routines
    legacy_pointer_record_prefix: // original emitted word; overlapping legacy references preserved
    nop // original zero word between recovered routines
    private_pointer_record_p5:
    dw p5_pointer_entries, 0, 0
    p5_pointer_entries:
    dw private_ai_tech_lookup_and_reset_ + 0xC, p5_pointer_entry_3, p5_pointer_entry_6
    p5_pointer_entry_3:
    dw private_ai_tech_lookup_and_reset_ + 0x20, p5_pointer_entry_6, p5_pointer_entries
    p5_pointer_entry_6:
    dw private_ai_tech_lookup_and_reset_ + 0x34, 0, p5_pointer_entry_3

    // Existing native/private AI table selection and timer reset.
    private_ai_tech_lookup_and_reset_:
        sltiu at, t1, 0x4
        beqz at, private_bridge_franklin_destroy_skip_private
        nop
        lui at, ((CharEnvColor.gfx_port_override_storage) >> 16)
        ori at, at, ((CharEnvColor.gfx_port_override_storage) & 0xFFFF)
        j Item.FranklinBadge.handle_active_franklin_badge_.franklin_destroy_read_native_gfx_entry
        nop
    private_bridge_franklin_destroy_skip_private:
        j Item.FranklinBadge.handle_active_franklin_badge_._destroy_branch_2
        nop
    private_ai_tech_reset:
        lui at, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        sw r0, K76PrivateFighterHistory.legacy_private_hud_record & 0xFFFF(at)
        sw r0, K76PrivateFighterHistory.legacy_private_hud_record + 4 & 0xFFFF(at)
        legacy_tech_reset_return_word: // original emitted word; overlapping legacy references preserved
        jr ra
        nop
    if pc() - private_pointer_record_p5 != 0x68 {
        error "private_ai_tech_lookup_and_reset_ recovered size changed"
    }

    // Original HUD private record address selection.
    fill 0x8, 0
    legacy_private_hud_record: // existing K76 zero-filled storage
    fill 0xC, 0
    OS.align(32) // preserve verified original alignment
    private_hud_record_adapter_:
        j private_hud_player_record_lookup_
        nop
        nop
        lui t8, 0x8013
        ori t8, t8, 0x19f0
        addu s1, t7, t8
        j Global.native_entry.hud.record_lookup_resume
        nop
        lui s1, ((K76PrivateFighterHistory.legacy_pointer_record_prefix) >> 16)
        ori s1, s1, ((K76PrivateFighterHistory.legacy_pointer_record_prefix) & 0xFFFF)
        j Global.native_entry.hud.record_lookup_resume
        nop
    if pc() - private_hud_record_adapter_ != 0x30 {
        error "private_hud_record_adapter_ recovered size changed"
    }

