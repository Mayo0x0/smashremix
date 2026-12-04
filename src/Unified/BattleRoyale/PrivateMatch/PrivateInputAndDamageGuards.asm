    native_port_guard_return_:
        sltiu at, a0, 0x4
        beqz at, private_bridge_port_guard_return
        nop
        j Global.rumble_
        nop
    private_bridge_port_guard_return:
        jr ra
        nop
    if pc() - native_port_guard_return_ != 0x1C {
        error "native_port_guard_return_ recovered size changed"
    }

    // Existing native/private input table lookup.
    OS.align(64) // preserve verified original alignment
    private_port_input_lookup_:
        sltiu k0, t8, 0x4
        sll t7, t8, 0x4
        beqz k0, private_bridge_poison_native_damage_frames
        nop
        lui t5, (Poison.poisoned_players >> 16)
        ori t5, t5, (Poison.poisoned_players & 0xFFFF)
        addu t5, t5, t7
        j Poison.poison_hook.poison_update_duration
        nop
    private_bridge_poison_native_damage_frames:
        lui t5, (ComboPressure.last_damage_frame >> 16)
        ori t5, t5, (ComboPressure.last_damage_frame & 0xFFFF)
        j Poison.poison_hook.poison_update_duration
        nop
    if pc() - private_port_input_lookup_ != 0x34 {
        error "private_port_input_lookup_ recovered size changed"
    }

    // Existing port-index check and continuation.
    fill 0x2C, 0 // existing zero padding between recovered blocks
    private_port_command_guard_:
        lbu t1, 0xd(a3)
        sltiu at, t1, 0x4
        beqz at, private_bridge_gfx_skip_private_port
        nop
        lui at, (((CharEnvColor.gfx_port_override_storage) + 0x8000) >> 16)
        j GFXRoutine.port_override.extend_gfx_check_.gfx_lookup_native_port_override
        nop
    private_bridge_gfx_skip_private_port:
        j GFXRoutine.port_override.extend_gfx_check_._end
        nop
    if pc() - private_port_command_guard_ != 0x24 {
        error "private_port_command_guard_ recovered size changed"
    }

    // Existing private input state, timer and table continuation adapters.
    OS.align(32) // preserve verified original alignment
    private_input_state_and_command_hooks_:
        sltiu at, t9, 0x4
        beqz at, private_bridge_cloak_skip_private_port
        nop
        ori t8, t8, (Item.CloakingDevice.legacy_cloak_damage_flags & 0xFFFF)
        j Item.CloakingDevice.prevent_damage_when_cloaked_.cloak_legacy_damage_gate_tail
        nop
    private_bridge_cloak_skip_private_port:
        j Item.CloakingDevice.prevent_damage_when_cloaked_._end
        nop
        private_bridge_franklin_pickup_dispatch:
        j private_input_timer_lookup_
        nop
        bne t1, at, private_bridge_franklin_native_port_table
        nop
        lui t0, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        addiu t0, t0, ((K76PrivateFighterHistory.legacy_private_hud_record) & 0xFFFF)
    private_bridge_franklin_initialize_timer:
        addiu t3, r0, 0x5a0
        sw t3, 0x0(t0)
        lui t3, (Item.FranklinBadge.reflect_hitbox_struct >> 16)
        ori t3, t3, (Item.FranklinBadge.reflect_hitbox_struct & 0xFFFF)
        sw t3, 0x850(a0)
        lw t3, 0x18c(a0)
        lui t4, 0x400
        or t3, t3, t4
        sw t3, 0x18c(a0)
        j Item.FranklinBadge.pickup_franklin_badge._end
        nop
    private_bridge_franklin_native_port_table:
        lui t0, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori t0, t0, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.pickup_franklin_badge.franklin_pickup_read_native_badge
        nop
    private_bridge_franklin_load_reflect_hitbox:
        lw t3, 0x850(t2)
        lui t4, (Item.FranklinBadge.reflect_hitbox_struct >> 16)
        ori t4, t4, (Item.FranklinBadge.reflect_hitbox_struct & 0xFFFF)
        bne t3, t4, private_bridge_hud_restore_registers
        lw t3, 0x18c(t2)
        sw r0, 0x850(t2)
        lui t4, 0xfbff
        ori t4, t4, 0xffff
        and t3, t3, t4
        j private_bridge_hud_restore_registers
        sw t3, 0x18c(t2)
    private_bridge_command_hitbox_port_gate:
        addiu k0, t1, -0x4
        beqz k0, private_bridge_command_private_hitbox_table
        nop
        sll t1, t1, 0x2
        addu t0, t0, t1
        lw t0, 0x0(t0)
        j Command.hitbox_index_resume
        nop
    private_bridge_command_private_hitbox_table:
        lui t0, ((K76RecoveredState.legacy_command_hitbox_storage) >> 16)
        ori t0, t0, ((K76RecoveredState.legacy_command_hitbox_storage) & 0xFFFF)
        j Command.hitbox_index_resume
        nop
    private_bridge_command_pair_port_gate:
        addiu k0, t1, -0x4
        beqz k0, private_bridge_command_private_pair_table
        nop
        sll t1, t1, 0x2
        addu t0, t0, t1
        lw t0, 0x0(t0)
        j Command.texture_index_resume
        nop
    private_bridge_command_private_pair_table:
        lui t0, (K76RecoveredState.unidentified_pair_initial_values >> 16)
        ori t0, t0, (K76RecoveredState.unidentified_pair_initial_values & 0xFFFF)
        j Command.texture_index_resume
        nop
    if pc() - private_input_state_and_command_hooks_ != 0x100 {
        error "private_input_state_and_command_hooks_ recovered size changed"
    }

    // Private participant hooks and native continuation branches.
    OS.align(64) // preserve verified original alignment
    private_damage_and_input_continuations_:
        lbu t1, 0xd(a3)
        addiu k0, t1, -0x4
        beqz k0, private_bridge_damage_private_pair_table
        nop
        lui t0, (K76RecoveredState.hitbox_fgm_table >> 16)
        ori t0, t0, (K76RecoveredState.hitbox_fgm_table & 0xFFFF)
        sll t1, t1, 0x2
        addu t0, t0, t1
        lw t0, 0x0(t0)
        j Command.set_hitbox_fgm_.apply_fgm_._get_hitbox_id
        nop
    private_bridge_damage_private_pair_table:
        lui t0, (K76RecoveredState.unidentified_pair_initial_values >> 16)
        ori t0, t0, (K76RecoveredState.unidentified_pair_initial_values & 0xFFFF)
        j Command.set_hitbox_fgm_.apply_fgm_._get_hitbox_id
        nop
        nop
    private_bridge_reset_legacy_tech_state:
        lui t0, (((K76PrivateFighterHistory.legacy_tech_reset_return_word + 0xC) + 0x8000) >> 16)
        lw t1, K76PrivateFighterHistory.legacy_tech_reset_return_word + 0xC & 0xFFFF(t0)
        beqz t1, private_bridge_input_dispatch_context
        nop
        addiu sp, sp, -0x50
        sw ra, 0x4c(sp)
        sw a0, 0x48(sp)
        jal private_controller_context_wrappers_
        nop
        lw t0, 0x48(sp)
        lw t1, 0x74(t0)
        or a0, r0, r0
        addiu a1, r0, 0x33
        addiu a2, t1, 0x1c
        addiu a3, sp, 0x20
        addiu t3, r0, 0x1
        sw t3, 0x10(sp)
        sw r0, 0x0(a3)
        lui t3, 0x41f0
        sw t3, 0x4(a3)
        sw r0, 0x8(a3)
        jal Global.native.spawn_stage_item_
        nop
        lui t0, (((K76PrivateFighterHistory.legacy_tech_reset_return_word + 4) + 0x8000) >> 16)
        sw v0, K76PrivateFighterHistory.legacy_tech_reset_return_word + 4 & 0xFFFF(t0)
        sw r0, K76PrivateFighterHistory.legacy_tech_reset_return_word + 8 & 0xFFFF(t0)
        sw r0, K76PrivateFighterHistory.legacy_tech_reset_return_word + 0xC & 0xFFFF(t0)
        lw ra, 0x4c(sp)
        jr ra
        addiu sp, sp, 0x50
    private_bridge_input_dispatch_context:
        j private_controller_context_wrappers_
        nop
    private_bridge_hud_load_legacy_record:
        lui t5, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        lw t1, K76PrivateFighterHistory.legacy_private_hud_record & 0xFFFF(t5)
        beqz t1, private_bridge_hud_restore_registers
        nop
        addiu t1, t1, -0x1
        sw t1, K76PrivateFighterHistory.legacy_private_hud_record & 0xFFFF(t5)
        bnez t1, private_bridge_hud_restore_registers
        nop
        lw t2, 0x84(s0)
        beqz t2, private_bridge_hud_restore_registers
        nop
        j private_bridge_franklin_load_reflect_hitbox
        nop
    if pc() - private_damage_and_input_continuations_ != 0xF4 {
        error "private_damage_and_input_continuations_ recovered size changed"
    }

