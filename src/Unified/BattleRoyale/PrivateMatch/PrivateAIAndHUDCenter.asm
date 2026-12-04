scope K76PrivateFighterHistory {
    private_ai_context_and_hud_center_:
        lui t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) & 0xFFFF)
        addiu t1, r0, 0x36
        sw t1, 0x0(t0)
        lui t0, ((K76LegacyResidentStorage.legacy_fighter_context_state) >> 16)
        ori t0, t0, ((K76LegacyResidentStorage.legacy_fighter_context_state) & 0xFFFF)
        sw ra, 0x0(t0)
        jal Global.native_entry.fighter.main_proc_update
        nop
        lui t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) & 0xFFFF)
        addiu t1, r0, 0x37
        sw t1, 0x0(t0)
        lui t0, ((K76LegacyResidentStorage.legacy_fighter_context_state) >> 16)
        ori t0, t0, ((K76LegacyResidentStorage.legacy_fighter_context_state) & 0xFFFF)
        lw ra, 0x0(t0)
        jr ra
        nop
        nop
        nop
    private_hud_position_from_native:
        lui t0, ((Global.p_struct_head + 0x8000) >> 16)
        lw t0, Global.p_struct_head & 0xFFFF(t0)
        beqz t0, private_hud_call_native_center_and_auxiliary
        nop
        lw t1, 0x0(t0)
        beqz t1, private_hud_call_native_center_and_auxiliary
        nop
        lw t0, 0x4(t0)
        lw t1, 0x4(t1)
        beqz t0, private_hud_call_native_center_and_auxiliary
        nop
        beqz t1, private_hud_call_native_center_and_auxiliary
        nop
        lw t0, 0x74(t0)
        lw t1, 0x74(t1)
        lw t2, 0x74(v0)
        j PrivateP6HudLifecycle.p6_center_validate_source_pointers
        nop
        private_hud_average_center_coordinates:
        add.s f2, f2, f4
        lui t3, 0x3f00
        mtc1 t3, f6
        mul.s f2, f2, f6
        swc1 f2, 0x1c(t2)
    private_hud_call_native_center_and_auxiliary:
        jal K76NativeHudCamera.p5_hud_object_create_
        nop
        j create_p6_hud_auxiliary_object_
        nop
    if pc() - private_ai_context_and_hud_center_ != 0xBC {
        error "private_ai_context_and_hud_center_ recovered size changed"
    }

    // Original constructor flag setup and continuation.
}
