scope K76PrivateFighterHistory {
    private_input_command_bridges_:
        lui k0, (((K76PrivateFighterHistory.legacy_hud_scratch_base + 4) + 0x8000) >> 16)
        sw ra, K76PrivateFighterHistory.legacy_hud_scratch_base + 4 & 0xFFFF(k0)
        jal Global.native_entry.fighter.main_proc_update_main
        nop
        lui k0, (((K76PrivateFighterHistory.legacy_hud_scratch_base) + 0x8000) >> 16)
        addiu k1, r0, 0x11
        sw k1, K76PrivateFighterHistory.legacy_hud_scratch_base & 0xFFFF(k0)
        lw ra, K76PrivateFighterHistory.legacy_hud_scratch_base + 4 & 0xFFFF(k0)
        jr ra
        nop
        nop
        nop
        addiu k0, t1, -0x5
        beqz k0, private_collision_store_select_p6_table
        nop
        j private_controller_command_continuations_
        nop
    private_collision_store_select_p6_table:
        sll t1, t1, 0x2
        lui t0, ((K76PrivateP6State.hud_object + 8) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 8) & 0xFFFF)
        j Command.collision_store_resume
        nop
        addiu k0, t1, -0x14
        beqz k0, private_hitbox_create_select_p6_table
        nop
        j private_bridge_fgm_table_index_gate
        nop
    private_hitbox_create_select_p6_table:
        lui t0, ((K76PrivateP6State.hud_object + 24) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 24) & 0xFFFF)
        j Command.hitbox_create_resume
        nop
        addiu k0, t1, -0x5
        beqz k0, private_hitbox_index_select_p6_table
        nop
        j private_bridge_command_hitbox_port_gate
        nop
    private_hitbox_index_select_p6_table:
        lui t0, ((K76PrivateP6State.hud_object + 8) >> 16)
        ori t0, t0, ((K76PrivateP6State.hud_object + 8) & 0xFFFF)
        j Command.hitbox_index_resume
        nop
    if pc() - private_input_command_bridges_ != 0xA0 {
        error "private_input_command_bridges_ recovered size changed"
    }

    // Guard the native four-port path.
}
