scope K76PrivateFighterHistory {
    p5_random_picker_legacy_:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        sw s1, 0x14(sp)
        lui t8, (RANDOM_PICKER_PORT >> 16)
        ori t8, t8, (RANDOM_PICKER_PORT & 0xFFFF)
        lw t9, 0x0(t8)
        sw t9, 0x10(sp)
        addiu t9, r0, -0x1
        sw t9, 0x0(t8)
    private_history_random_retry_character:
        ori s1, r0, 0x1
        jal CharacterSelect.get_random_char_id_
        nop
        or s0, v0, r0
        lui s1, (NATIVE_MATCH_PORTS >> 16)
        ori s1, s1, (NATIVE_MATCH_PORTS & 0xFFFF)
        or t0, r0, r0
    private_history_random_check_native_slot:
        lbu t1, 0x2(s1)
        ori t2, r0, 0x2
        beq t1, t2, private_history_random_advance_native_slot
        nop
        lbu t3, 0x3(s1)
        beq t3, s0, private_history_random_retry_character
        nop
    private_history_random_advance_native_slot:
        addiu s1, s1, 0x74
        addiu t0, t0, 0x1
        sltiu t1, t0, 0x4
        bnez t1, private_history_random_check_native_slot
        nop
        jal p5_results_character_lookup_
        or a0, s0, r0
        beqz v0, private_history_random_retry_character
        nop
        sw s0, 0x40(sp)
        lui t8, (RANDOM_PICKER_PORT >> 16)
        ori t8, t8, (RANDOM_PICKER_PORT & 0xFFFF)
        lw t9, 0x10(sp)
        sw t9, 0x0(t8)
        or v0, s0, r0
        lw s1, 0x14(sp)
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        jr ra
        nop
    if pc() - p5_random_picker_legacy_ != 0xB4 {
        error "p5_random_picker_legacy_ recovered size changed"
    }

    // Private port conditional dispatch and native table fallback for command paths.
    OS.align(128) // preserve verified original alignment
    private_port_command_adapters_:
        lbu k0, 0xd(s1)
        addiu k0, k0, -0x4
        beqz k0, private_history_command_private_hitbox_storage
        nop
        lw at, 0x0(at)
        j Command.hitbox_compute_record_index
        nop
    private_history_command_private_hitbox_storage:
        lui at, ((K76RecoveredState.legacy_command_hitbox_storage) >> 16)
        ori at, at, ((K76RecoveredState.legacy_command_hitbox_storage) & 0xFFFF)
        j Command.hitbox_compute_record_index
        nop
    private_history_command_direction_port_gate:
        lbu k0, 0xd(s2)
        addiu k0, k0, -0x4
        beqz k0, private_history_command_direction_private_storage
        nop
        lui t0, (CommandCollisionState.port_record_table >> 16)
        ori t0, t0, (CommandCollisionState.port_record_table & 0xFFFF)
        lbu t1, 0xd(s2)
        sll t1, t1, 0x2
        addu t0, t0, t1
        lw t0, 0x0(t0)
        j Command.hitbox_direction_resume
        nop
    private_history_command_direction_private_storage:
        lui t0, ((K76RecoveredState.legacy_command_hitbox_storage) >> 16)
        ori t0, t0, ((K76RecoveredState.legacy_command_hitbox_storage) & 0xFFFF)
        j Command.hitbox_direction_resume
        nop
    if pc() - private_port_command_adapters_ != 0x6C {
        error "private_port_command_adapters_ recovered size changed"
    }

    // Existing private damage HUD calculation and drawing callback; original register and float operations.
    OS.align(256) // preserve verified original alignment
    private_damage_hud_render_:
        addiu sp, sp, -0x30
        sw t0, 0x0(sp)
        sw t1, 0x4(sp)
        sw t3, 0x8(sp)
        sw t4, 0xc(sp)
        sw t5, 0x10(sp)
        sw t6, 0x14(sp)
        sw t7, 0x18(sp)
        sw t8, 0x1c(sp)
        sw t9, 0x20(sp)
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, private_history_placement_restore_fallback
        nop
        lui t0, 0x800a
        lbu t1, 0x4d19(t0)
        addiu t3, r0, 0x1
        bne t1, t3, private_history_placement_restore_fallback
        nop
        lui t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) & 0xFFFF)
        lw t1, 0x0(t0)
        andi t1, t1, 0x3f
        bnez t1, private_history_placement_validate_single_bit
        nop
        lw t5, 0x4(t0)
        or t4, r0, r0
        or t7, t5, r0
    private_history_placement_scan_nibbles:
        andi t6, t7, 0xf
        beqz t6, private_history_placement_load_packed_slots
        nop
        srl t7, t7, 0x4
        addiu t4, t4, 0x1
        lbu t3, 0x8(t0)
        sltu t3, t4, t3
        beqz t3, private_history_placement_restore_fallback
        nop
        b private_history_placement_scan_nibbles
    private_history_placement_validate_single_bit:
        addiu t3, t1, -0x1
        and t3, t3, t1
        bnez t3, private_history_placement_restore_fallback
        nop
        or t4, r0, r0
        or t5, t1, r0
    private_history_placement_scan_active_bit:
        andi t6, t5, 0x1
        bnez t6, private_history_placement_load_packed_slots
        nop
        srl t5, t5, 0x1
        addiu t4, t4, 0x1
        b private_history_placement_scan_active_bit
        nop
    private_history_placement_load_packed_slots:
        lw t5, 0x4(t0)
        lui t6, 0x800a
        ori t6, t6, 0x4d35
        sltiu t7, t4, 0x4
        beqz t7, private_history_placement_clear_first_slot
        nop
        srl t7, t5, 0x10
        andi t7, t7, 0xf
        or t8, r0, r0
    private_history_placement_compare_native_slot:
        andi t9, t5, 0xf
        beq t8, t4, private_history_placement_clear_current_slot
        nop
        sltu t3, t7, t9
        beqz t3, private_history_placement_write_native_slot
        nop
        addiu t9, t9, -0x1
        b private_history_placement_write_native_slot
        nop
    private_history_placement_clear_current_slot:
        or t9, r0, r0
    private_history_placement_write_native_slot:
        sb t9, 0x0(t6)
        srl t5, t5, 0x4
        addiu t6, t6, 0x74
        addiu t8, t8, 0x1
        sltiu t3, t8, 0x4
        bnez t3, private_history_placement_compare_native_slot
        nop
        b private_history_placement_restore_success
        nop
    private_history_placement_clear_first_slot:
        andi t7, t5, 0xf
        sb r0, 0x0(t6)
        srl t5, t5, 0x4
        addiu t6, t6, 0x74
        addiu t8, r0, 0x1
    private_history_placement_compare_remaining_slot:
        andi t9, t5, 0xf
        sltu t3, t7, t9
        beqz t3, private_history_placement_write_remaining_slot
        nop
        addiu t9, t9, -0x1
    private_history_placement_write_remaining_slot:
        sb t9, 0x0(t6)
        srl t5, t5, 0x4
        addiu t6, t6, 0x74
        addiu t8, t8, 0x1
        sltiu t3, t8, 0x4
        bnez t3, private_history_placement_compare_remaining_slot
        nop
    private_history_placement_restore_success:
        lw t0, 0x0(sp)
        lw t1, 0x4(sp)
        lw t3, 0x8(sp)
        lw t4, 0xc(sp)
        lw t5, 0x10(sp)
        lw t6, 0x14(sp)
        lw t7, 0x18(sp)
        lw t8, 0x1c(sp)
        lw t9, 0x20(sp)
        addiu sp, sp, 0x30
        lui t9, 0x8011
        ori t9, t9, 0x4c80
        j Global.native.trigger_match_end_
        nop
    private_history_placement_restore_fallback:
        lw t0, 0x0(sp)
        lw t1, 0x4(sp)
        lw t3, 0x8(sp)
        lw t4, 0xc(sp)
        lw t5, 0x10(sp)
        lw t6, 0x14(sp)
        lw t7, 0x18(sp)
        lw t8, 0x1c(sp)
        lw t9, 0x20(sp)
        addiu sp, sp, 0x30
        j K76VsMode.match_start_state_bridge_
        nop
    if pc() - private_damage_hud_render_ != 0x1E8 {
        error "private_damage_hud_render_ recovered size changed"
    }

    // Existing native/private HUD indexing, results scale and continuation hooks.
    OS.align(32) // preserve verified original alignment
    private_hud_and_results_dispatch_:
        sltiu at, t2, 0x10
        beqz at, private_history_item_skip_private_match_index
        addu t1, t1, t2
        lw a1, 0x0(t1)
        j Item.match_begin_with_item_.starting_item_check_selection
        nop
    private_history_item_skip_private_match_index:
        j Item.match_begin_with_item_._next
        nop
        private_collision_reset_gate:
        addiu k0, t1, -0x5
        beqz k0, private_history_collision_reset_p6_storage
        nop
        j private_controller_command_continuations_
        nop
    private_history_collision_reset_p6_storage:
        sll t1, t1, 0x2
        lui t0, ((K76PrivateP6State.hud_object + 8) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 8) & 0xFFFF)
        j Command.collision_store_resume
        nop
        private_hitbox_create_gate:
        addiu k0, t1, -0x14
        beqz k0, private_history_hitbox_create_p6_storage
        nop
        j private_bridge_fgm_table_index_gate
        nop
    private_history_hitbox_create_p6_storage:
        lui t0, ((K76PrivateP6State.hud_object + 24) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 24) & 0xFFFF)
        j Command.hitbox_create_resume
        nop
        private_hitbox_index_gate:
        addiu k0, t1, -0x5
        beqz k0, private_history_hitbox_index_p6_storage
        nop
        j private_bridge_command_hitbox_port_gate
        nop
    private_history_hitbox_index_p6_storage:
        lui t0, ((K76PrivateP6State.hud_object + 8) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 8) & 0xFFFF)
        j Command.hitbox_index_resume
        nop
        private_texture_index_gate:
        addiu k0, t1, -0x5
        beqz k0, private_history_texture_index_p6_storage
        nop
        j private_bridge_command_pair_port_gate
        nop
    private_history_texture_index_p6_storage:
        lui t0, ((K76PrivateP6State.hud_object + 24) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 24) & 0xFFFF)
        j Command.texture_index_resume
        nop
        private_hitbox_direction_gate:
        lbu t1, 0xd(a3)
        addiu k0, t1, -0x5
        beqz k0, private_history_hitbox_direction_p6_storage
        nop
        j private_damage_and_input_continuations_
        nop
    private_history_hitbox_direction_p6_storage:
        lui t0, ((K76PrivateP6State.hud_object + 24) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 24) & 0xFFFF)
        j Command.set_hitbox_fgm_.apply_fgm_._get_hitbox_id
        nop
        private_hitbox_callback_gate:
        lbu k0, 0xd(s2)
        addiu k0, k0, -0x5
        beqz k0, private_history_hitbox_callback_p6_storage
        nop
        j private_history_command_direction_port_gate
        nop
    private_history_hitbox_callback_p6_storage:
        lui t0, ((K76PrivateP6State.hud_object + 8) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 8) & 0xFFFF)
        j Command.hitbox_direction_resume
        nop
        private_hitbox_application_gate:
        lbu k0, 0xd(s1)
        addiu k0, k0, -0x5
        beqz k0, private_history_hitbox_application_p6_storage
        nop
        j private_port_command_adapters_
        nop
    private_history_hitbox_application_p6_storage:
        lui at, ((K76PrivateP6State.hud_object + 8) >> 16)
        ori at, at, ((K76PrivateP6State.hud_object + 8) & 0xFFFF)
        j Command.hitbox_compute_record_index
        nop
    if pc() - private_hud_and_results_dispatch_ != 0x12C {
        error "private_hud_and_results_dispatch_ recovered size changed"
    }

    // Existing native or private HUD record address selection.
    OS.align(32) // preserve verified original alignment
    private_hud_player_record_lookup_:
        addiu t8, a0, -0x4
        beqz t8, private_history_hud_lookup_p5_record
        nop
        addiu t8, a0, -0x5
        beqz t8, private_history_hud_lookup_p6_record
        nop
        lui t8, 0x8013
        ori t8, t8, 0x19f0
        addu s1, t7, t8
        j Global.native_entry.hud.record_lookup_resume
        nop
    private_history_hud_lookup_p5_record:
        lui s1, ((K76PrivateFighterHistory.legacy_pointer_record_prefix) >> 16)
        ori s1, s1, ((K76PrivateFighterHistory.legacy_pointer_record_prefix) & 0xFFFF)
        j Global.native_entry.hud.record_lookup_resume
        nop
    private_history_hud_lookup_p6_record:
        lui s1, ((K76PrivateP6State.hud_object + 32) >> 16)
        ori s1, s1, ((K76PrivateP6State.hud_object + 32) & 0xFFFF)
        j Global.native_entry.hud.record_lookup_resume
        nop
    if pc() - private_hud_player_record_lookup_ != 0x4C {
        error "private_hud_player_record_lookup_ recovered size changed"
    }

    // Preserve native port checks, private adapter and original continuation.
    OS.align(128) // preserve verified original alignment
    private_input_and_native_slot_guards_:
        sltiu at, t3, 0x4
        beqz at, private_history_input_native_continuation
        nop
        sw r0, 0x70(t5)
        j Global.native_entry.input.private_clear_input_resume
        nop
    private_history_input_native_continuation:
        j Global.native_entry.input.private_input_resume
        nop
        lb t8, 0xd(s5)
        ori at, r0, 0x4
        beq t8, at, private_history_shield_native_mask
        sll t8, t8, 0x2
        addu t3, t3, t8
        lw t8, 0x0(t3)
        j CharacterSelectDebugMenu.DpadControl.set_shield_mask_.dpad_check_enabled
        nop
    private_history_shield_native_mask:
        j CharacterSelectDebugMenu.DpadControl.set_shield_mask_._end
        ori t3, r0, 0x2000
        private_tech_search_resume:
        j PrivateP6HudLifecycle.p6_tech_check_mode_and_roll
        nop
        lui t3, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t3, VersusModeState.br_mode_flag & 0xFFFF(t3)
        beqz t3, private_history_tech_native_search
        nop
        lw t3, 0x18(sp)
        lbu t3, 0xd(t3)
        ori t2, r0, 0x4
        bne t3, t2, private_history_tech_native_search
        nop
        lw t3, 0x18(sp)
        lbu t3, 0x13(t3)
        beqz t3, private_history_tech_native_search
        ori t2, r0, 0x1
        j AI.random_teching_._cpu_check
        nop
        j AI.random_teching_.tech_resume_native_port_scan
        nop
    private_history_tech_native_search:
        j AI.random_teching_._original
        nop
        nop
    private_history_tech_initialize_private_slot:
        addu k0, ra, r0
        jal private_history_initialize_legacy_fighter_record
        nop
        addu ra, k0, r0
        j private_history_constructor_restore_registers
        nop
    virtual_zl_owner_dispatch_:
        j PrivateP6HudLifecycle.p6_shield_check_mode_and_owner
        nop
    if pc() - private_input_and_native_slot_guards_ != 0xC0 {
        error "private_input_and_native_slot_guards_ recovered size changed"
    }

    // Private command/AI entry gates and native lookup continuation.
}
fill 0x40, 0 // original zero padding
