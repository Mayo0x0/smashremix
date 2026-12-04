    raptor_recovery_update_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_recovery_restore_frame
        nop
        sw v0, 0x18(sp)
        lw t0, 0x0(v0)
        lw t1, 0x10(sp)
        bne t0, t1, raptor_recovery_restore_frame
        lw t2, 0x4(v0)
        addiu at, r0, 0x5
        bne t2, at, raptor_recovery_restore_frame
        nop
        lw t7, 0x10(v0)
        lw t4, 0x10(sp)
        lw t5, 0x84(t4)
        sw t7, 0x44(t5)
        lw t3, 0x14(v0)
        andi at, t3, 0x8
        bnez at, raptor_recovery_advance_timer
        nop
        lw t4, 0x10(sp)
        lw a0, 0x84(t4)
        jal Global.native.set_aerial_state_
        nop
        lw t4, 0x10(sp)
        lw t5, 0x84(t4)
        lui t6, 0x42bc
        ori t6, t6, 0x7000
        sw r0, 0x48(t5)
        sw t6, 0x4c(t5)
        sw r0, 0x60(t5)
        lw v0, 0x18(sp)
        lw t3, 0x14(v0)
        ori t3, t3, 0x8
        sw t3, 0x14(v0)
    raptor_recovery_advance_timer:
        lw v0, 0x18(sp)
        lw t3, 0x8(v0)
        addiu t3, t3, 0x1
        sw t3, 0x8(v0)
        addiu at, r0, 0x7
        bne t3, at, raptor_recovery_read_port_state
        nop
        lw a0, 0x18(sp)
        jal resolve_private_fighter_
        nop
    raptor_recovery_read_port_state:
        lw v0, 0x18(sp)
        lw t3, 0x8(v0)
        lw t4, 0x10(sp)
        lw t5, 0x84(t4)
        lbu t6, 0xd(t5)
        sll t6, t6, 0x2
        lui t7, (K76RecoveredState.env_moveset >> 16)
        ori t7, t7, (K76RecoveredState.env_moveset & 0xFFFF)
        addu t7, t7, t6
        slti at, t3, 0x7
        beqz at, raptor_recovery_check_pending_flag
        nop
        lui t8, 0xffff
        ori t8, t8, 0xffc0
        sw t8, 0x0(t7)
        lw v0, 0x18(sp)
        lw t9, 0x14(v0)
        ori t9, t9, 0x20
        sw t9, 0x14(v0)
        b raptor_recovery_resolve_target_geometry
        nop
    raptor_recovery_check_pending_flag:
        lw v0, 0x18(sp)
        lw t9, 0x14(v0)
        andi at, t9, 0x20
        beqz at, raptor_recovery_resolve_target_geometry
        nop
        sw r0, 0x0(t7)
        addiu at, r0, -0x21
        and t9, t9, at
        sw t9, 0x14(v0)
    raptor_recovery_resolve_target_geometry:
        lw a0, 0x10(sp)
        lw a1, 0x18(sp)
        jal resolve_target_geometry_
        nop
        lw a0, 0x10(sp)
        lui a1, (extended_action_physics_helper_ >> 16)
        ori a1, a1, (extended_action_physics_helper_ & 0xFFFF)
        jal Global.native.animation_end_check_set_status_
        nop
    raptor_recovery_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - raptor_recovery_update_ != 0x168 {
        error "raptor_recovery_update_ recovered size changed"
    }

    // Physics callback from the extended recovery action row.
    raptor_recovery_physics_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_recovery_clear_velocity_and_call_physics
        nop
        lw t0, 0x14(v0)
        andi at, t0, 0x10
        beqz at, raptor_recovery_clear_velocity_and_call_physics
        nop
        lw t1, 0x10(sp)
        lw t2, 0x84(t1)
        sw r0, 0x48(t2)
        sw r0, 0x4c(t2)
        sw r0, 0x60(t2)
        lw a0, 0x10(sp)
        jal Global.native.ground_physics_
        nop
        b raptor_recovery_physics_restore_frame
        nop
    raptor_recovery_clear_velocity_and_call_physics:
        lw t1, 0x10(sp)
        lw t2, 0x84(t1)
        sw r0, 0x48(t2)
        sw r0, 0x60(t2)
        lw a0, 0x10(sp)
        jal Global.native.air_physics_with_control_
        nop
    raptor_recovery_physics_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - raptor_recovery_physics_ != 0x7C {
        error "raptor_recovery_physics_ recovered size changed"
    }

    // Map callback from the extended recovery action row.
    raptor_recovery_map_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_recovery_map_restore_frame
        nop
        lw t0, 0x0(v0)
        lw t1, 0x10(sp)
        bne t0, t1, raptor_recovery_map_restore_frame
        lw t2, 0x4(v0)
        addiu at, r0, 0x5
        bne t2, at, raptor_recovery_map_restore_frame
        nop
        lw t3, 0x14(v0)
        andi at, t3, 0x10
        bnez at, raptor_recovery_map_restore_frame
        nop
        lw t3, 0x8(v0)
        slti at, t3, 0x3
        bnez at, raptor_recovery_map_restore_frame
        nop
        lw a0, 0x10(sp)
        lui a1, (extended_action_map_helper_ >> 16)
        ori a1, a1, (extended_action_map_helper_ & 0xFFFF)
        jal Global.native.air_collision_check_no_ledge_
        nop
    raptor_recovery_map_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - raptor_recovery_map_ != 0x78 {
        error "raptor_recovery_map_ recovered size changed"
    }

    // Native map/action callback wrapper using the original owner record.
    extended_action_map_helper_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, extended_action_map_restore_frame
        nop
        lw t0, 0x0(v0)
        lw t1, 0x18(sp)
        bne t0, t1, extended_action_map_restore_frame
        nop
        lw t2, 0x14(v0)
        ori t2, t2, 0x10
        sw t2, 0x14(v0)
        lw a0, 0x84(t1)
        jal Global.native.set_grounded_state_
        nop
        lw t1, 0x18(sp)
        lw t2, 0x84(t1)
        sw r0, 0x48(t2)
        sw r0, 0x4c(t2)
        sw r0, 0x60(t2)
    extended_action_map_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - extended_action_map_helper_ != 0x64 {
        error "extended_action_map_helper_ recovered size changed"
    }

    // Existing physics callback wrapper and action transition.
    extended_action_physics_helper_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        jal private_state_for_fighter_
        nop
        sw r0, 0x20(sp)
        beqz v0, extended_action_physics_set_state_52
        nop
        lw t0, 0x14(v0)
        andi t0, t0, 0x10
        sw t0, 0x20(sp)
    extended_action_physics_set_state_52:
        lw a0, 0x18(sp)
        addiu a1, r0, 0x52
        jal set_private_action_state_
        or a2, r0, r0
        lw a0, 0x18(sp)
        lw t0, 0x20(sp)
        beqz t0, extended_action_physics_select_action_1a
        nop
        ori a1, r0, 0xa
        b extended_action_physics_apply_action
        nop
    extended_action_physics_select_action_1a:
        ori a1, r0, 0x1a
    extended_action_physics_apply_action:
        jal change_action_from_start_
        nop
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    extended_ground_physics_:
        lw t0, 0x84(a0)
        lui t1, 0x4190
        ori t1, t1, 0x0
        sw t1, 0x60(t0)
        j Global.native.ground_physics_
        nop
    if pc() - extended_ground_physics_ != 0x18 {
        error "extended_action_physics_helper_ recovered size changed"
    }

    // Physics callback referenced by the paired extended air action row.
    raptor_air_physics_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        lw t0, 0x84(a0)
        beqz t0, raptor_air_physics_restore_frame
        nop
        lw t1, 0x14c(t0)
        bnez t1, raptor_air_physics_call_native
        nop
        lbu t2, 0xd(t0)
        sltiu at, t2, 0x5
        beqz at, raptor_air_physics_set_vertical_speed
        sll t3, t2, 0x5
        lui t4, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t4, t4, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        lw t6, 0x10(sp)
        bne t5, t6, raptor_air_physics_set_vertical_speed
        nop
        lw t5, 0x18(t4)
        beqz t5, raptor_air_physics_set_vertical_speed
        nop
        sw r0, 0x48(t0)
        sw r0, 0x60(t0)
        lw a0, 0x10(sp)
        jal Global.native.ground_physics_
        nop
        b raptor_air_physics_restore_frame
        nop
    raptor_air_physics_set_vertical_speed:
        lui t1, 0x42d2
        ori t1, t1, 0x0
        sw t1, 0x60(t0)
        lw a0, 0x10(sp)
        jal Global.native.ground_physics_
        nop
        b raptor_air_physics_restore_frame
        nop
    raptor_air_physics_call_native:
        lw a0, 0x10(sp)
        jal Global.native.air_physics_without_control_
        nop
        lw t6, 0x10(sp)
        lw t0, 0x84(t6)
        beqz t0, raptor_air_physics_restore_frame
        nop
        lbu t2, 0xd(t0)
        sltiu at, t2, 0x5
        beqz at, raptor_air_physics_zero_horizontal_speed
        sll t3, t2, 0x5
        lui t4, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t4, t4, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        bne t5, t6, raptor_air_physics_zero_horizontal_speed
        nop
        lw t5, 0x18(t4)
        bnez t5, raptor_air_physics_zero_horizontal_speed
        nop
        lw t7, 0x24(t0)
        addiu at, r0, 0xf5
        bne t7, at, raptor_air_physics_zero_horizontal_speed
        nop
        lw t5, 0x10(t4)
        lui t1, 0x42d2
        ori t1, t1, 0x0
        bgez t5, raptor_air_physics_store_horizontal_speed
        nop
        lui t1, 0xc2d2
        ori t1, t1, 0x0
    raptor_air_physics_store_horizontal_speed:
        sw t1, 0x48(t0)
        sw r0, 0x4c(t0)
        b raptor_air_physics_restore_frame
        nop
    raptor_air_physics_zero_horizontal_speed:
        sw r0, 0x48(t0)
    raptor_air_physics_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    extended_landing_physics_:
        lw t0, 0x84(a0)
        beqz t0, extended_landing_physics_return
        nop
        lw t1, 0x14c(t0)
        bnez t1, extended_landing_physics_zero_vertical_speed
        nop
        lw t1, 0xec(t0)
        bltz t1, extended_landing_physics_zero_vertical_speed
        nop
        lui t1, 0x0
        ori t1, t1, 0x0
        sw t1, 0x60(t0)
        j Global.native.ground_physics_
        nop
    extended_landing_physics_zero_vertical_speed:
        sw r0, 0x60(t0)
        j Global.native.air_physics_without_control_
        nop
    extended_landing_physics_return:
        jr ra
        nop
    if pc() - extended_landing_physics_ != 0x4C {
        error "raptor_air_physics_ recovered size changed"
    }

    // Map callback referenced by the extended landing row.
    raptor_landing_map_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        lw t0, 0x84(a0)
        beqz t0, raptor_landing_map_restore_frame
        nop
        lw t1, 0x14c(t0)
        bnez t1, raptor_landing_map_call_ground_transition
        nop
        lw t1, 0xec(t0)
        bltz t1, raptor_landing_map_call_ground_transition
        nop
        lw a0, 0x10(sp)
        jal raptor_ground_map_
        nop
        b raptor_landing_map_restore_frame
        nop
    raptor_landing_map_call_ground_transition:
        lw a0, 0x10(sp)
        jal ground_map_transition_
        nop
    raptor_landing_map_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    extended_contact_physics_:
        lw t0, 0x84(a0)
        beqz t0, extended_contact_physics_return
        nop
        lw t1, 0x24(t0)
        addiu at, r0, 0xf2
        beq t1, at, extended_contact_physics_validate_port
        nop
        addiu at, r0, 0xf1
        beq t1, at, extended_landing_physics_
        nop
    extended_contact_physics_return:
        jr ra
        nop
    extended_contact_physics_validate_port:
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, extended_contact_physics_clear_velocity_and_continue
        sll t2, t1, 0x7
        lui t3, ((K76FalconPrivateStorage.legacy_action_record_base) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.legacy_action_record_base) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x4(t3)
        ori t4, t4, 0x80
        sw t4, 0x4(t3)
        lw t4, 0x3c(t3)
        addiu t4, t4, 0x1
        sw t4, 0x3c(t3)
        sll t2, t1, 0x5
        lui t3, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t3, t3, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        bne t4, a0, extended_contact_physics_clear_velocity_and_continue
        nop
        lw t4, 0x14(t3)
        andi at, t4, 0x40
        bnez at, extended_contact_physics_clear_all_velocity
        nop
    extended_contact_physics_clear_velocity_and_continue:
        sw r0, 0x48(t0)
        sw r0, 0x60(t0)
        j Global.native.ground_physics_
        nop
    extended_contact_physics_clear_all_velocity:
        sw r0, 0x48(t0)
        sw r0, 0x4c(t0)
        sw r0, 0x60(t0)
        jr ra
        nop
    if pc() - extended_contact_physics_ != 0xB4 {
        error "raptor_landing_map_ recovered size changed"
    }

    // Map callback referenced by the extended contact row.
    raptor_contact_map_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        lw t0, 0x84(a0)
        beqz t0, raptor_contact_map_restore_frame
        nop
        lw t1, 0x24(t0)
        addiu at, r0, 0xf2
        beq t1, at, raptor_contact_map_validate_port
        nop
        addiu at, r0, 0xf1
        bne t1, at, raptor_contact_map_restore_frame
        nop
        lw a0, 0x10(sp)
        jal raptor_landing_map_
        nop
        b raptor_contact_map_restore_frame
        nop
    raptor_contact_map_validate_port:
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, raptor_contact_map_call_ground_map
        sll t2, t1, 0x7
        lui t3, ((K76FalconPrivateStorage.legacy_action_record_base) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.legacy_action_record_base) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x4(t3)
        ori t4, t4, 0x100
        sw t4, 0x4(t3)
        lw t4, 0x40(t3)
        addiu t4, t4, 0x1
        sw t4, 0x40(t3)
        sll t2, t1, 0x5
        lui t3, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t3, t3, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        lw t5, 0x10(sp)
        bne t4, t5, raptor_contact_map_call_ground_map
        nop
        lw t4, 0x14(t3)
        andi at, t4, 0x40
        bnez at, raptor_contact_map_call_collision_callback
        nop
    raptor_contact_map_call_ground_map:
        lw a0, 0x10(sp)
        jal raptor_ground_map_
        nop
        lw t5, 0x10(sp)
        lw t0, 0x84(t5)
        beqz t0, raptor_contact_map_restore_frame
        nop
        lw t6, 0x24(t0)
        addiu at, r0, 0xf2
        bne t6, at, raptor_contact_map_restore_frame
        nop
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, raptor_contact_map_restore_frame
        sll t2, t1, 0x2
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        beqz t4, raptor_contact_map_restore_frame
        nop
        sll t6, t1, 0x5
        lui t7, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t7, t7, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t7, t7, t6
        lw t8, 0xc(t7)
        beqz t8, raptor_contact_map_restore_frame
        nop
        lw t9, 0x78(t8)
        beqz t9, raptor_contact_map_restore_frame
        nop
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) & 0xFFFF)
        addu t3, t3, t2
        lwc1 f0, 0x4(t9)
        lwc1 f2, 0x0(t3)
        sub.s f0, f0, f2
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) & 0xFFFF)
        addu t3, t3, t2
        lwc1 f2, 0x0(t3)
        add.s f0, f2, f0
        lw t5, 0x78(t0)
        beqz t5, raptor_contact_map_restore_frame
        nop
        swc1 f0, 0x4(t5)
        b raptor_contact_map_restore_frame
        nop
    raptor_contact_map_call_collision_callback:
        lw a0, 0x10(sp)
        lui a1, (extended_action_collision_ >> 16)
        ori a1, a1, (extended_action_collision_ & 0xFFFF)
        jal Global.native.air_collision_check_no_ledge_
        nop
    raptor_contact_map_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - raptor_contact_map_ != 0x18C {
        error "raptor_contact_map_ recovered size changed"
    }

    // Existing collision wrapper for the extended action.
    extended_action_collision_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        lw t0, 0x84(a0)
        beqz t0, extended_action_collision_restore_frame
        sw t0, 0x1c(sp)
        or a0, t0, r0
        jal Global.native.set_grounded_state_
        nop
        lw t0, 0x1c(sp)
        sw r0, 0x48(t0)
        sw r0, 0x4c(t0)
        sw r0, 0x60(t0)
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, extended_action_collision_restore_frame
        sll t2, t1, 0x5
        lui t3, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t3, t3, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        lw t5, 0x18(sp)
        bne t4, t5, extended_action_collision_restore_frame
        nop
        lw t4, 0x14(t3)
        andi t4, t4, 0xffbf
        sw t4, 0x14(t3)
    extended_action_collision_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - extended_action_collision_ != 0x78 {
        error "extended_action_collision_ recovered size changed"
    }

    // Map callback referenced by the extended air action row.
    raptor_air_map_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        lw t0, 0x84(a0)
        beqz t0, raptor_air_map_restore_frame
        nop
        lw t1, 0x14c(t0)
        bnez t1, raptor_air_map_validate_private_record
        nop
        lui a1, (extended_action_ground_transition_ >> 16)
        ori a1, a1, (extended_action_ground_transition_ & 0xFFFF)
        jal Global.native.ground_collision_check_
        lw a0, 0x10(sp)
        b raptor_air_map_restore_frame
        nop
    raptor_air_map_validate_private_record:
        lbu t2, 0xd(t0)
        sltiu at, t2, 0x5
        beqz at, raptor_air_map_call_native_transition
        sll t3, t2, 0x5
        lui t4, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t4, t4, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        lw t6, 0x10(sp)
        bne t5, t6, raptor_air_map_call_native_transition
        lw t5, 0x4(t4)
        addiu at, r0, 0x2
        bne t5, at, raptor_air_map_call_native_transition
        lw t5, 0x18(t4)
        sltiu at, t5, 0x4
        bnez at, raptor_air_map_call_native_transition
        nop
        jal raptor_air_update_
        lw a0, 0x10(sp)
        lw t0, 0x10(sp)
        lw t0, 0x84(t0)
        beqz t0, raptor_air_map_restore_frame
        nop
        lw t1, 0x24(t0)
        ori at, r0, 0xf0
        beq t1, at, raptor_air_map_call_native_transition
        addiu at, r0, 0xf5
        bne t1, at, raptor_air_map_restore_frame
        nop
    raptor_air_map_call_native_transition:
        lui a1, (extended_action_map_transition_ >> 16)
        ori a1, a1, (extended_action_map_transition_ & 0xFFFF)
        jal Global.native.air_collision_check_no_ledge_
        lw a0, 0x10(sp)
    raptor_air_map_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - raptor_air_map_ != 0xCC {
        error "raptor_air_map_ recovered size changed"
    }

    // Ground/air collision transition through existing action callbacks.
    extended_action_ground_transition_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        lw t0, 0x84(a0)
        beqz t0, extended_ground_transition_restore_frame
        sw t0, 0x1c(sp)
        lw t1, 0x24(t0)
        ori at, r0, 0xf0
        beq t1, at, extended_ground_transition_validate_port
        addiu at, r0, 0xf5
        bne t1, at, extended_ground_transition_restore_frame
        nop
    extended_ground_transition_validate_port:
        lbu t2, 0xd(t0)
        sltiu at, t2, 0x5
        beqz at, extended_ground_transition_restore_frame
        sll t3, t2, 0x5
        lui t4, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t4, t4, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        lw t6, 0x18(sp)
        bne t5, t6, extended_ground_transition_restore_frame
        lw t5, 0x4(t4)
        addiu at, r0, 0x2
        bne t5, at, extended_ground_transition_restore_frame
        nop
        lw t6, 0x14(t4)
        andi at, t6, 0x200
        bnez at, extended_ground_transition_store_flags
        ori t6, t6, 0x40
        ori t6, t6, 0x200
        sw t6, 0x14(t4)
        lw t6, 0x8(t4)
        slti at, t6, 0xe
        bnez at, extended_ground_transition_call_native
        nop
        addiu t6, r0, 0xe
        sw t6, 0x8(t4)
        b extended_ground_transition_call_native
        nop
    extended_ground_transition_store_flags:
        sw t6, 0x14(t4)
    extended_ground_transition_call_native:
        lw a0, 0x1c(sp)
        jal Global.native.set_aerial_state_
        nop
        lw a0, 0x1c(sp)
        jal Global.native_entry.falcon.ground_transition_native_call
        nop
        lw a0, 0x18(sp)
        addiu a1, r0, 0xf5
        jal change_air_action_
        nop
        lw a0, 0x18(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, extended_ground_transition_restore_frame
        sw v0, 0x20(sp)
        or a0, v0, r0
        jal validate_private_owner_
        nop
        lw t0, 0x1c(sp)
        lw t4, 0x18(sp)
        lw t5, 0x20(sp)
        lw t6, 0x0(t5)
        bne t6, t4, extended_ground_transition_restore_frame
        lw t6, 0x18(t5)
        bnez t6, extended_ground_transition_zero_horizontal_speed
        nop
        lw t6, 0x10(t5)
        lui t7, 0x42d2
        ori t7, t7, 0x0
        bgez t6, extended_ground_transition_store_horizontal_speed
        nop
        lui t7, 0xc2d2
        ori t7, t7, 0x0
    extended_ground_transition_store_horizontal_speed:
        sw t7, 0x48(t0)
        sw r0, 0x4c(t0)
        b extended_ground_transition_restore_frame
        nop
    extended_ground_transition_zero_horizontal_speed:
        sw r0, 0x48(t0)
    extended_ground_transition_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - extended_action_ground_transition_ != 0x148 {
        error "extended_action_ground_transition_ recovered size changed"
    }

    // Existing map wrapper and transition conditions.
    extended_action_map_transition_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        lw t0, 0x84(a0)
        beqz t0, extended_map_transition_restore_frame
        sw t0, 0x1c(sp)
        or a0, t0, r0
        jal Global.native.set_grounded_state_
        nop
        lw t0, 0x1c(sp)
        sw r0, 0x48(t0)
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, extended_map_transition_zero_vertical_speed
        sll t2, t1, 0x5
        lui t3, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t3, t3, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        lw t5, 0x18(sp)
        bne t4, t5, extended_map_transition_zero_vertical_speed
        nop
        lw t4, 0x14(t3)
        andi t4, t4, 0xffbf
        sw t4, 0x14(t3)
        lw t4, 0x18(t3)
        bnez t4, extended_map_transition_zero_vertical_speed
        nop
        lui t1, 0x42d2
        ori t1, t1, 0x0
        sw t1, 0x60(t0)
        b extended_map_transition_restore_frame
        nop
    extended_map_transition_zero_vertical_speed:
        sw r0, 0x60(t0)
    extended_map_transition_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
    if pc() - extended_action_map_transition_ != 0xD4 {
        error "extended_action_map_transition_ recovered size changed"
    }

    // Ground map callback from the extended action table.
    raptor_ground_map_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        lui a1, (ground_map_transition_ >> 16)
        ori a1, a1, (ground_map_transition_ & 0xFFFF)
        jal Global.native.ground_collision_check_
        nop
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    if pc() - raptor_ground_map_ != 0x24 {
        error "raptor_ground_map_ recovered size changed"
    }

    // Callback passed to the native collision-map routine by the ground map handler.
    ground_map_transition_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        jal reset_private_action_state_
        nop
        lw t0, 0x18(sp)
        lw a0, 0x84(t0)
        jal Global.native.set_aerial_state_
        nop
        lw a0, 0x18(sp)
        ori a1, r0, 0x1a
        or a2, r0, r0
        lui a3, 0x3f80
        jal Global.native.change_action_
        sw r0, 0x10(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - ground_map_transition_ != 0x48 {
        error "ground_map_transition_ recovered size changed"
    }

    // Scan candidate fighters and select the existing contact/capture target.
