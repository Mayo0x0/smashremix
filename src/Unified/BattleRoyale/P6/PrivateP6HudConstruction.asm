// Called by the native HUD setup bridge. Do nothing outside Battle Royale.
// Allocate the auxiliary stockhead GObj once; add a sprite only after P6 is
// ready and the source sprite chain is present. Preserve s0-s2 and ra.
p6_auxiliary_resource_setup_:
    addiu sp, sp, -0x30
    sw ra, 0x2c(sp)
    sw s0, 0x28(sp)
    sw s1, 0x24(sp)
    sw s2, 0x20(sp)
    lui s1, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
    lw t1, VersusModeState.br_mode_flag & 0xFFFF(s1)
    beqz t1, p6_phase_stockhead_restore_registers
    nop
    lw s0, K76PrivateMatchStorage.p6_stockhead_object & 0xFFFF(s1)
    bnez s0, p6_phase_check_existing_stockhead
    nop
    addiu a0, r0, 0x3f8
    daddu a1, r0, r0
    addiu a2, r0, 0xb
    lui a3, 0x8000
    jal Render.CREATE_OBJECT_
    nop
    daddu s0, r0, v0
    beqz s0, p6_phase_stockhead_restore_registers
    nop
    addiu t0, r0, -0x1
    sw t0, 0x10(sp)
    daddu a0, r0, s0
    lui a1, (K76PrivateFighterHistory.private_stockhead_display_and_index_hooks_ >> 16)
    ori a1, a1, (K76PrivateFighterHistory.private_stockhead_display_and_index_hooks_ & 0xFFFF)
    addiu a2, r0, 0x17
    lui a3, 0x8000
    jal Render.DISPLAY_INIT_
    nop
    addiu t1, r0, 0x5
    sw t1, 0x84(s0)
    sw s0, K76PrivateMatchStorage.p6_stockhead_object & 0xFFFF(s1)
p6_phase_check_existing_stockhead:
    lw t1, 0x74(s0)
    bnez t1, p6_phase_stockhead_restore_registers
    nop
    lw t1, K76PrivateP6State.fighter_ready & 0xFFFF(s1)
    beqz t1, p6_phase_stockhead_restore_registers
    nop
    lw s2, K76PrivateP6State.fighter & 0xFFFF(s1)
    beqz s2, p6_phase_stockhead_restore_registers
    nop
    lw t1, 0x9c8(s2)
    beqz t1, p6_phase_stockhead_restore_registers
    nop
    lw s1, 0x340(t1)
    beqz s1, p6_phase_stockhead_restore_registers
    nop
    lw t2, 0x0(s1)
    beqz t2, p6_phase_stockhead_restore_registers
    sw t2, 0x18(sp)
    daddu a0, r0, s0
    lw a1, 0x18(sp)
    jal Render.TEXTURE_INIT_
    nop
    beqz v0, p6_phase_stockhead_restore_registers
    lw t1, 0x4(s1)
    beqz t1, p6_phase_configure_stockhead_sprite
    nop
    j PrivateCostumePalette.palette_p6_native_
    nop
p6_stockhead_apply_indexed_palette:
    addu t1, t1, t2
    lw t1, 0x0(t1)
    sw t1, 0x30(v0)
p6_phase_configure_stockhead_sprite:
    addiu t1, r0, 0x201
    sh t1, 0x24(v0)
    lui t1, 0x4390
    ori t1, t1, 0x8000
    sw t1, 0x58(v0)
    lui t1, 0x4339
    sw t1, 0x5c(v0)
p6_phase_stockhead_restore_registers:
    lw s2, 0x20(sp)
    lw s1, 0x24(sp)
    lw s0, 0x28(sp)
    lw ra, 0x2c(sp)
    jr ra
    addiu sp, sp, 0x30
    nop
    nop
    nop
    nop
    nop
    nop
    nop
p6_setup_auxiliary_and_resume_native:
    jal p6_auxiliary_resource_setup_
    nop
    lui t0, 0x8013
    addiu t0, t0, 0x1598
    lui t6, 0x800a
    j Global.native_entry.hud.p6_stockhead_setup_resume
    nop
    nop
p6_constructor_copy_source_field:
    beqz t4, K76PrivateFighterHistory.private_bridge_constructor_default_state
    nop
    lw t3, 0x1c(t4)
    sw t3, 0x24(sp)
    j K76PrivateFighterHistory.private_bridge_constructor_copy_source_fields
    nop
p6_constructor_store_object:
    beqz v0, K76PrivateFighterHistory.private_bridge_constructor_default_state
    nop
    sw v0, 0xc(s7)
    j K76PrivateFighterHistory.private_hud_position_from_native
    nop
    nop
p6_constructor_store_fighter_and_read_flags:
    beqz t0, K76PrivateFighterHistory.private_bridge_constructor_default_state
    nop
    sw t0, 0x10(s7)
    lbu t2, 0x191(t0)
    j K76PrivateFighterHistory.private_bridge_constructor_merge_flags
    nop
    nop
    nop
p6_center_validate_source_pointers:
    beqz t0, K76PrivateFighterHistory.private_hud_call_native_center_and_auxiliary
    nop
    beqz t1, K76PrivateFighterHistory.private_hud_call_native_center_and_auxiliary
    nop
    beqz t2, K76PrivateFighterHistory.private_hud_call_native_center_and_auxiliary
    nop
    lwc1 f2, 0x1c(t0)
    lwc1 f4, 0x1c(t1)
    j K76PrivateFighterHistory.private_hud_average_center_coordinates
    nop
p6_stockhead_check_object_sprite:
    lw t0, 0x74(t0)
    beqz t0, R25NativeStockheadLifecycle._done
    nop
    lui t1, (K76PrivateP6State.fighter >> 16)
    j R25NativeStockheadLifecycle._fighter_pointer_resume
    nop
p6_stockhead_check_fighter_resources:
    lw t2, 0x9c8(t1)
    beqz t2, R25NativeStockheadLifecycle._done
    nop
    lw t2, 0x340(t2)
    beqz t2, R25NativeStockheadLifecycle._done
    nop
    lw t3, 0x0(t2)
    beqz t3, R25NativeStockheadLifecycle._done
    nop
    j R25NativeStockheadLifecycle._sprite_copy_setup
    nop
    nop
    addiu sp, sp, -0x28
    sw t0, 0x0(sp)
    sw t1, 0x4(sp)
    sw t2, 0x8(sp)
    sw t3, 0xc(sp)
    sw t4, 0x10(sp)
    sw t5, 0x14(sp)
    sw t6, 0x18(sp)
    sw t7, 0x1c(sp)
    lui t0, (VersusModeState.br_mode_flag >> 16)
    ori t0, t0, (VersusModeState.br_mode_flag & 0xFFFF)
    lw t0, 0x0(t0)
    beqz t0, p6_phase_restore_snapshot_registers
    nop
    lui t1, (K76PrivateP6State.fighter >> 16)
    ori t1, t1, (K76PrivateP6State.fighter & 0xFFFF)
    lw t1, 0x0(t1)
    beqz t1, p6_phase_restore_snapshot_registers
    nop
    lbu t2, 0xd(t1)
    addiu t3, r0, 0x5
    bne t2, t3, p6_phase_restore_snapshot_registers
    nop
    lw t4, 0x9c8(t1)
    beqz t4, p6_phase_restore_snapshot_registers
    nop
    lw t4, 0x340(t4)
    beqz t4, p6_phase_restore_snapshot_registers
    nop
    lw t5, 0x0(t4)
    beqz t5, p6_phase_restore_snapshot_registers
    nop
    lw t6, 0x4(t4)
    beqz t6, p6_phase_restore_snapshot_registers
    nop
    j PrivateCostumePalette.palette_p6_legacy_snapshot_
    nop
