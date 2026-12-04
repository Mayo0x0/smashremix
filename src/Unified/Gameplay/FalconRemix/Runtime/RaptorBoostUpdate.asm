    raptor_ground_update_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_ground_restore_frame
        nop
        lw t0, 0x0(v0)
        lw t1, 0x10(sp)
        bne t0, t1, raptor_ground_restore_frame
        nop
        lw t2, 0x8(v0)
        addiu t2, t2, 0x1
        sw t2, 0x8(v0)
        slti at, t2, 0x5
        bnez at, raptor_ground_restore_frame
        nop
        ori t3, r0, 0x2
        sw t3, 0x4(v0)
        sw r0, 0x8(v0)
        lw t4, 0x10(sp)
        lw t5, 0x84(t4)
        beqz t5, raptor_ground_change_to_action_f0
        nop
        lw t6, 0x24(t5)
        ori at, r0, 0xf4
        bne t6, at, raptor_ground_change_to_action_f0
        nop
        or a0, t4, r0
        ori a1, r0, 0xf0
        jal change_air_action_
        nop
        b raptor_ground_resolve_private_state
        nop
    raptor_ground_change_to_action_f0:
        lw a0, 0x10(sp)
        ori a1, r0, 0xf0
        jal change_ground_action_
        nop
    raptor_ground_resolve_private_state:
        lw a0, 0x10(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_ground_restore_frame
        sw v0, 0x18(sp)
        or a0, v0, r0
        jal validate_private_owner_
        nop
        lw a1, 0x18(sp)
        jal select_contact_target_
        lw a0, 0x10(sp)
    raptor_ground_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - raptor_ground_update_ != 0xD0 {
        error "raptor_ground_update_ recovered size changed"
    }

    // Update callback for the paired airborne extended action; retain target search and transition conditions.
    raptor_air_update_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        sw r0, 0xc(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_air_restore_frame
        nop
        lw t0, 0x0(v0)
        lw t1, 0x10(sp)
        bne t0, t1, raptor_air_restore_frame
        nop
        lw t3, 0x84(t1)
        lw t4, 0x294(t3)
        lw t5, 0x1c(v0)
        sll t6, t5, 0x7
        lui t7, ((K76FalconPrivateStorage.K76FalconPrivateFields.raptor_contact_trace) >> 16)
        ori t7, t7, ((K76FalconPrivateStorage.K76FalconPrivateFields.raptor_contact_trace) & 0xFFFF)
        addu t7, t7, t6
        lw t8, 0x20(t7)
        addiu t8, t8, 0x1
        sw t8, 0x20(t7)
        sw t4, 0x3c(t7)
        beqz t4, raptor_air_save_fighter_field_and_context
        nop
        lw t8, 0x8(v0)
        addiu t9, r0, 0x1
        sllv t9, t9, t8
        lw t8, 0x68(t7)
        or t8, t8, t9
        sw t8, 0x68(t7)
    raptor_air_save_fighter_field_and_context:
        lw t8, 0x24(t3)
        sw t8, 0x1c(t7)
        sw v0, 0x18(sp)
        sw t7, 0x1c(sp)
        lw a0, 0x10(sp)
        jal select_contact_target_
        or a1, v0, r0
        bnez v0, raptor_air_restore_frame
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        lw t2, 0x18(v0)
        beqz t2, raptor_air_advance_action_timer
        sw v0, 0x18(sp)
        sw t7, 0x1c(sp)
        or a0, v0, r0
        jal validate_private_owner_
        nop
        or t6, v0, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        beqz t6, raptor_air_clear_velocity_and_set_recovery
        lw t2, 0x18(v0)
        sw v0, 0x18(sp)
        sw t7, 0x1c(sp)
        lw a0, 0x10(sp)
        jal scan_live_fighter_objects_
        lw a1, 0xc(v0)
        or t6, v0, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        lw t2, 0x18(v0)
        addiu t8, r0, 0x2
        beqz t6, raptor_air_advance_contact_wait
        nop
        addiu t8, r0, 0x4
    raptor_air_advance_contact_wait:
        sltu at, t2, t8
        beqz at, raptor_air_validate_saved_target
        nop
        addiu t2, t2, 0x1
        sw t2, 0x18(v0)
        lw t1, 0x10(sp)
        lw t3, 0x84(t1)
        sw r0, 0x48(t3)
        sw r0, 0x60(t3)
        b raptor_air_restore_frame
        nop
    raptor_air_validate_saved_target:
        lw a0, 0xc(v0)
        beqz a0, raptor_air_clear_velocity_and_set_recovery
        sw v0, 0x18(sp)
        jal validate_fighter_object_
        sw t7, 0x1c(sp)
        or t0, v0, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        beqz t0, raptor_air_clear_velocity_and_set_recovery
        nop
        lw a0, 0xc(v0)
        sw v0, 0x18(sp)
        jal check_contact_action_
        sw t7, 0x1c(sp)
        or t0, v0, r0
        or t9, v1, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        beqz t0, raptor_air_save_target_field_before_recovery
        sw t9, 0xc(sp)
        lw t1, 0x10(sp)
        lw a0, 0x84(t1)
        lw a1, 0xc(v0)
        or a2, v0, r0
        sw v0, 0x18(sp)
        jal check_target_contact_geometry_
        sw t7, 0x1c(sp)
        or t0, v0, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        beqz t0, raptor_air_clear_velocity_and_set_recovery
        nop
        sw v0, 0x18(sp)
        sw t7, 0x1c(sp)
        lw a0, 0x10(sp)
        jal find_target_for_contact_
        or a1, v0, r0
        or t0, v0, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        bnez t0, raptor_air_clear_velocity_and_set_recovery
        nop
        lw a0, 0xc(v0)
        lw t0, 0x40(a0)
        bnez t0, raptor_air_clear_velocity_and_set_recovery
        nop
        sw v0, 0x18(sp)
        sw t7, 0x1c(sp)
        or a0, v0, r0
        jal resolve_private_target_
        nop
        or t0, v0, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        beqz t0, raptor_air_clear_velocity_and_set_recovery
        nop
        lw t8, 0x14(v0)
        andi at, t8, 0x80
        bnez at, raptor_air_call_recovery_interrupt
        nop
        lw t1, 0x10(sp)
        lw a0, 0x84(t1)
        lw a1, 0xc(v0)
        or a2, v0, r0
        sw v0, 0x18(sp)
        jal check_target_eligibility_
        sw t7, 0x1c(sp)
        or t0, v0, r0
        or t9, v1, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        beqz t0, raptor_air_save_target_field_before_recovery
        sw t9, 0xc(sp)
    raptor_air_call_recovery_interrupt:
        lw a0, 0x10(sp)
        jal raptor_recovery_interrupt_
        or a1, v0, r0
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        lw t1, 0x10(sp)
        lw t3, 0x84(t1)
        lw t5, 0x1c(v0)
        sw r0, 0x48(t3)
        sw r0, 0x60(t3)
        sll t6, t5, 0x7
        lui t7, ((K76FalconPrivateStorage.legacy_action_record_base) >> 16)
        ori t7, t7, ((K76FalconPrivateStorage.legacy_action_record_base) & 0xFFFF)
        addu t7, t7, t6
        or t8, t7, r0
        addiu t9, r0, 0x20
    raptor_air_clear_private_record_loop:
        sw r0, 0x0(t8)
        addiu t8, t8, 0x4
        addiu t9, t9, -0x1
        bnez t9, raptor_air_clear_private_record_loop
        nop
        lui t8, 0x4633
        ori t8, t8, 0x4145
        sw t8, 0x0(t7)
        addiu t8, r0, 0x3
        sw t8, 0x4(t7)
        sw t1, 0x8(t7)
        sw t5, 0xc(t7)
        lw t8, 0xc(v0)
        sw t8, 0x10(t7)
        lbu t9, 0xd(t8)
        sw t9, 0x14(t7)
        addiu t9, v0, 0xc
        sw t9, 0x18(t7)
        sw t8, 0x1c(t7)
        addiu t9, v0, 0x8
        sw t9, 0x20(t7)
        lw t9, 0x24(t3)
        sw t9, 0x24(t7)
        addiu t9, r0, 0xf2
        sw t9, 0x28(t7)
        lui t9, (resolve_raptor_contact_ >> 16)
        ori t9, t9, (resolve_raptor_contact_ & 0xFFFF)
        sw t9, 0x54(t7)
        lui t9, (raptor_contact_update_ >> 16)
        ori t9, t9, (raptor_contact_update_ & 0xFFFF)
        sw t9, 0x58(t7)
        lui t9, (extended_contact_interrupt_ >> 16)
        ori t9, t9, (extended_contact_interrupt_ & 0xFFFF)
        sw t9, 0x5c(t7)
        lui t9, (extended_contact_physics_ >> 16)
        ori t9, t9, (extended_contact_physics_ & 0xFFFF)
        sw t9, 0x60(t7)
        lui t9, (raptor_contact_map_ >> 16)
        ori t9, t9, (raptor_contact_map_ & 0xFFFF)
        sw t9, 0x64(t7)
        sw v0, 0x18(sp)
        sw t7, 0x1c(sp)
        addiu t8, r0, 0x4
        sw t8, 0x4(v0)
        sw r0, 0x8(v0)
        lw t8, 0x14(v0)
        ori t8, t8, 0x1
        sw t8, 0x14(v0)
        sw r0, 0x18(v0)
        lw a0, 0x10(sp)
        ori a1, r0, 0xf2
        jal change_action_from_start_
        nop
        lw t1, 0x10(sp)
        lw t3, 0x84(t1)
        lbu t5, 0xd(t3)
        sll t6, t5, 0x7
        lui t7, ((K76FalconPrivateStorage.legacy_action_record_base) >> 16)
        ori t7, t7, ((K76FalconPrivateStorage.legacy_action_record_base) & 0xFFFF)
        addu t7, t7, t6
        lw t8, 0x4(t7)
        ori t8, t8, 0x4
        lw t9, 0x24(t3)
        sw t9, 0x2c(t7)
        ori at, r0, 0xf2
        bne t9, at, raptor_air_store_contact_result
        nop
        ori t8, t8, 0x8
        sw t8, 0x4(t7)
        lw v0, 0x18(sp)
        lw t0, 0xc(v0)
        beqz t0, raptor_air_mark_contact_rejected
        nop
        lw t9, 0x40(t0)
        bnez t9, raptor_air_mark_contact_rejected
        nop
        lw v0, 0x18(sp)
        lw t7, 0x1c(sp)
        lw a0, 0x10(sp)
        or a1, v0, r0
        jal resolve_raptor_contact_
        or a2, t7, r0
        beqz v0, raptor_air_mark_contact_rejected
        nop
        b raptor_air_restore_frame
        nop
    raptor_air_store_contact_result:
        sw t8, 0x4(t7)
        addiu t8, r0, 0x1
        sw t8, 0x4c(t7)
        sw t9, 0x50(t7)
        addiu t9, r0, 0x21
        b raptor_air_prepare_private_action_update
        nop
    raptor_air_mark_contact_rejected:
        lw t7, 0x1c(sp)
        addiu t8, r0, 0x4
        sw t8, 0x4c(t7)
        addiu t9, r0, 0x22
        b raptor_air_prepare_private_action_update
        nop
    raptor_air_clear_velocity_and_set_recovery:
        lw t1, 0x10(sp)
        lw t3, 0x84(t1)
        sw r0, 0x48(t3)
        sw r0, 0x60(t3)
        addiu t8, r0, 0x3
        sw t8, 0x60(t7)
        ori t8, r0, 0x201
        sw t8, 0x38(t7)
        addiu t9, r0, 0x3
        b raptor_air_prepare_private_action_update
        nop
    raptor_air_save_target_field_before_recovery:
        lw t8, 0xc(sp)
        sw t8, 0x38(t7)
        b raptor_air_clear_velocity_and_set_recovery
        nop
    raptor_air_advance_action_timer:
        lw t2, 0x8(v0)
        addiu t2, t2, 0x1
        sw t2, 0x8(v0)
        slti at, t2, 0x15
        bnez at, raptor_air_restore_frame
        nop
        addiu t8, r0, 0x2
        sw t8, 0x60(t7)
        lw t8, 0x14(v0)
        andi at, t8, 0x40
        bnez at, raptor_air_select_recovery_action
        lw t0, 0x10(sp)
        lw t1, 0x84(t0)
        lw t2, 0x14c(t1)
        bnez t2, raptor_air_select_recovery_action
        lb t2, 0x1c2(t1)
        bgez t2, raptor_air_check_absolute_horizontal_delta
        or t4, t2, r0
        subu t4, r0, t2
    raptor_air_check_absolute_horizontal_delta:
        slti at, t4, 0xb
        bnez at, raptor_air_select_recovery_action
        nop
        jal contact_action_gate_
        nop
    raptor_air_select_recovery_action:
        addiu t9, r0, 0x2
    raptor_air_prepare_private_action_update:
        lw t3, 0xc(sp)
        lw a0, 0x10(sp)
        or a1, t9, r0
        beqz t3, raptor_air_set_private_action
        addiu a2, r0, 0x1
        or a2, r0, r0
    raptor_air_set_private_action:
        jal set_private_action_state_
        nop
        lw a0, 0x10(sp)
        lw t0, 0x84(a0)
        beqz t0, raptor_air_restore_frame
        lw t3, 0xc(sp)
        beqz t3, raptor_air_select_ground_or_air_action
        or a1, t3, r0
        addiu at, r0, 0x10
        bne t3, at, raptor_air_apply_action_change
        nop
        jal change_action_keep_frame_
        nop
        b raptor_air_restore_frame
        nop
    raptor_air_select_ground_or_air_action:
        lw t1, 0x14c(t0)
        addiu a1, r0, 0xf1
        bnezl t1, raptor_air_apply_action_change
        addiu a1, r0, 0x1a
    raptor_air_apply_action_change:
        jal change_action_from_start_
        nop
        b raptor_air_restore_frame
        nop
    raptor_air_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - raptor_air_update_ != 0x544 {
        error "raptor_air_update_ recovered size changed"
    }

    // Update callback for the existing landing/ending action row.
    raptor_landing_update_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_landing_restore_frame
        nop
        lw t0, 0x0(v0)
        lw t1, 0x10(sp)
        bne t0, t1, raptor_landing_restore_frame
        nop
        lw t2, 0x8(v0)
        addiu t2, t2, 0x1
        sw t2, 0x8(v0)
        slti at, t2, 0xc
        bnez at, raptor_landing_restore_frame
        nop
        lw a0, 0x10(sp)
        jal reset_private_action_state_
        nop
        lw a0, 0x10(sp)
        ori a1, r0, 0xa
        jal change_action_from_start_
        nop
    raptor_landing_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - raptor_landing_update_ != 0x6C {
        error "raptor_landing_update_ recovered size changed"
    }

    // Update callback for the extended contact action row; retain existing hit and recovery transitions.
    raptor_contact_update_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_contact_restore_frame
        nop
        sw v0, 0x1c(sp)
        lw t0, 0x0(v0)
        lw t1, 0x18(sp)
        bne t0, t1, raptor_contact_restore_frame
        lw t0, 0x4(v0)
        addiu t2, r0, 0x4
        bne t0, t2, raptor_contact_restore_frame
        nop
        or a0, v0, r0
        jal validate_private_owner_
        nop
        beqz v0, raptor_contact_set_result_7f
        nop
        lw v0, 0x1c(sp)
        lw t1, 0x18(sp)
        lw t2, 0x84(t1)
        lbu t3, 0xd(t2)
        sltiu at, t3, 0x5
        beqz at, raptor_contact_set_result_7f
        sll t4, t3, 0x7
        lui t5, ((K76FalconPrivateStorage.legacy_action_record_base) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.legacy_action_record_base) & 0xFFFF)
        addu t5, t5, t4
        sw t5, 0x20(sp)
        sll t4, t3, 0x5
        lui t6, ((K76FalconPrivateStorage.legacy_owner_record_base) >> 16)
        ori t6, t6, ((K76FalconPrivateStorage.legacy_owner_record_base) & 0xFFFF)
        addu t6, t6, t4
        sw t6, 0x24(sp)
        sll t4, t3, 0x7
        lui t7, ((K76FalconPrivateStorage.legacy_extended_record_base) >> 16)
        ori t7, t7, ((K76FalconPrivateStorage.legacy_extended_record_base) & 0xFFFF)
        addu t7, t7, t4
        sw t7, 0x28(sp)
        lw t8, 0x18(t6)
        addiu at, r0, 0x1
        bne t8, at, raptor_contact_rejection_code_6
        nop
        lw t8, 0x0(t6)
        lw t9, 0x4(t7)
        bne t8, t9, raptor_contact_rejection_code_6
        nop
        lw t8, 0x1c(v0)
        bne t8, t3, raptor_contact_rejection_code_6
        nop
        lw t8, 0xc(v0)
        sw t8, 0x54(t7)
        beqz t8, raptor_contact_rejection_code_1
        sw t8, 0x2c(sp)
        lw t9, 0x8(t6)
        bne t8, t9, raptor_contact_rejection_code_2
        nop
        or a0, t8, r0
        jal validate_fighter_object_
        nop
        or t0, v0, r0
        lw v0, 0x1c(sp)
        lw t7, 0x28(sp)
        beqz t0, raptor_contact_rejection_code_3
        nop
        lw t8, 0x2c(sp)
        lbu t9, 0xd(t8)
        sw t9, 0x58(t7)
        sltiu at, t9, 0x6
        beqz at, raptor_contact_rejection_code_4
        nop
        lw t6, 0x24(sp)
        lw t0, 0xc(t6)
        bne t9, t0, raptor_contact_rejection_code_4
        nop
        or a0, t9, r0
        jal Character.port_to_struct_
        nop
        lw t8, 0x2c(sp)
        bne v0, t8, raptor_contact_rejection_code_5
        nop
        lw v0, 0x1c(sp)
        lw t7, 0x28(sp)
        lw t9, 0x5c(t7)
        addiu t9, t9, 0x1
        sw t9, 0x5c(t7)
        lw t5, 0x20(sp)
        lw t6, 0x4(t5)
        ori t6, t6, 0x40
        sw t6, 0x4(t5)
        lw t7, 0x38(t5)
        addiu t7, t7, 0x1
        sw t7, 0x38(t5)
        lw t1, 0x18(sp)
        lw t2, 0x84(t1)
        lw t7, 0x24(t2)
        sw t7, 0x30(t5)
        ori t8, r0, 0xf2
        bne t7, t8, raptor_contact_store_pending_result
        nop
        ori t6, t6, 0x10
        sw t6, 0x4(t5)
        lw v0, 0x1c(sp)
        lw t7, 0x14(v0)
        andi at, t7, 0x2
        bnez at, raptor_contact_reload_validated_context
        nop
        lw a0, 0x18(sp)
        or a1, v0, r0
        jal resolve_raptor_contact_
        or a2, t5, r0
        beqz v0, raptor_contact_set_result_41
        nop
    raptor_contact_reload_validated_context:
        lw v0, 0x1c(sp)
        lw t5, 0x20(sp)
        lw t1, 0x18(sp)
        lw t2, 0x84(t1)
        lw t8, 0xc(v0)
        lw t9, 0x4(t8)
        lw t0, 0x840(t2)
        bne t0, t9, raptor_contact_store_result_42
        lw t0, 0x844(t8)
        bne t0, t1, raptor_contact_store_result_42
        lw t0, 0x24(t8)
        addiu at, r0, 0xb3
        bne t0, at, raptor_contact_store_result_43
        nop
        lw a0, 0x1c(sp)
        jal resolve_private_target_
        nop
        beqz v0, raptor_contact_set_result_45
        nop
        lw v0, 0x1c(sp)
        lw t1, 0x18(sp)
        lw t2, 0x84(t1)
        lw t5, 0x20(sp)
        lbu t3, 0xd(t2)
        sll t4, t3, 0x7
        lui t6, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t6, t6, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t6, t6, t4
        lw t9, 0x28(t6)
        addiu t9, t9, 0x1
        sw t9, 0x28(t6)
        sw r0, 0x48(t2)
        sw r0, 0x60(t2)
        lw t7, 0x8(v0)
        addiu t7, t7, 0x1
        sw t7, 0x8(v0)
        sw t7, 0x48(t5)
        slti at, t7, 0x6
        bnez at, raptor_contact_restore_frame
        nop
        lw t6, 0x4(t5)
        ori t6, t6, 0x400
        sw t6, 0x4(t5)
        addiu t6, r0, 0x2
        sw t6, 0x4c(t5)
        addiu t6, r0, 0xf3
        sw t6, 0x50(t5)
        lw t7, 0x28(sp)
        lw t8, 0x28(t7)
        ori t8, t8, 0x2
        sw t8, 0x28(t7)
        lw a0, 0x1c(sp)
        jal resolve_private_contact_
        nop
        lw v0, 0x1c(sp)
        addiu t6, r0, 0x5
        sw t6, 0x4(v0)
        sw r0, 0x8(v0)
        sw r0, 0x18(v0)
        lw t7, 0x10(v0)
        lw t8, 0x18(sp)
        lw t9, 0x84(t8)
        sw t7, 0x44(t9)
        lw a0, 0x18(sp)
        lw a1, 0x1c(sp)
        jal finish_contact_action_
        nop
        beqz v0, raptor_contact_set_result_44
        nop
        lw a0, 0x1c(sp)
        jal validate_private_owner_
        nop
        beqz v0, raptor_contact_set_result_44
        nop
        lw v0, 0x1c(sp)
        lw t6, 0x14(v0)
        andi t6, t6, 0x400
        sw t6, 0x14(v0)
        lw a0, 0x18(sp)
        or a1, v0, r0
        jal resolve_target_geometry_
        nop
        lw v0, 0x1c(sp)
        lw t7, 0x10(v0)
        lw t8, 0x18(sp)
        lw t9, 0x84(t8)
        sw t7, 0x44(t9)
        b raptor_contact_restore_frame
        nop
    raptor_contact_set_result_44:
        addiu t9, r0, 0x44
        b raptor_contact_apply_private_and_native_action
        nop
    raptor_contact_set_result_41:
        addiu t9, r0, 0x41
        b raptor_contact_apply_private_and_native_action
        nop
    raptor_contact_store_result_42:
        lbu t3, 0xd(t2)
        sll t4, t3, 0x7
        lui t6, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t6, t6, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t6, t6, t4
        addiu t9, r0, 0x5
        sw t9, 0x34(t6)
        b raptor_contact_apply_private_and_native_action
        addiu t9, r0, 0x42
    raptor_contact_store_result_43:
        lbu t3, 0xd(t2)
        sll t4, t3, 0x7
        lui t6, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t6, t6, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t6, t6, t4
        addiu t9, r0, 0x6
        sw t9, 0x34(t6)
        b raptor_contact_apply_private_and_native_action
        addiu t9, r0, 0x43
    raptor_contact_set_result_45:
        addiu t9, r0, 0x45
        b raptor_contact_apply_private_and_native_action
        nop
        addiu t9, r0, 0x46
        b raptor_contact_apply_private_and_native_action
        nop
    raptor_contact_rejection_code_6:
        addiu t6, r0, 0x6
        b raptor_contact_store_rejection_code
        nop
    raptor_contact_rejection_code_1:
        addiu t6, r0, 0x1
        b raptor_contact_store_rejection_code
        nop
    raptor_contact_rejection_code_2:
        addiu t6, r0, 0x2
        b raptor_contact_store_rejection_code
        nop
    raptor_contact_rejection_code_3:
        addiu t6, r0, 0x3
        b raptor_contact_store_rejection_code
        nop
    raptor_contact_rejection_code_4:
        addiu t6, r0, 0x4
        b raptor_contact_store_rejection_code
        nop
    raptor_contact_rejection_code_5:
        addiu t6, r0, 0x5
        nop
    raptor_contact_store_rejection_code:
        lw t7, 0x28(sp)
        sw t6, 0x60(t7)
        lw t5, 0x20(sp)
        addiu t8, r0, 0x3
        sw t8, 0x4c(t5)
        b raptor_contact_apply_private_and_native_action
        or t9, t6, r0
    raptor_contact_store_pending_result:
        addiu t6, r0, 0x4
        sw t6, 0x4c(t5)
        sw t7, 0x50(t5)
        addiu t9, r0, 0x20
        b raptor_contact_apply_private_and_native_action
        nop
    raptor_contact_set_result_7f:
        addiu t9, r0, 0x7f
    raptor_contact_apply_private_and_native_action:
        lw a0, 0x18(sp)
        or a1, t9, r0
        jal set_private_action_state_
        addiu a2, r0, 0x1
        lw a0, 0x18(sp)
        ori a1, r0, 0xf1
        jal change_action_from_start_
        nop
    raptor_contact_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - raptor_contact_update_ != 0x450 {
        error "raptor_contact_update_ recovered size changed"
    }

    // Contact helper: invoke native capture/damage path and update private target state.
    resolve_raptor_contact_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw a2, 0x20(sp)
        lw t1, 0x4(a2)
        ori t1, t1, 0x20
        sw t1, 0x4(a2)
        lw t2, 0x34(a2)
        addiu t2, t2, 0x1
        sw t2, 0x34(a2)
        lw t0, 0xc(a1)
        beqz t0, resolve_raptor_contact_return_false
        nop
        lw t1, 0x40(t0)
        bnez t1, resolve_raptor_contact_return_false
        nop
        jal resolve_target_contact_
        nop
        beqz v0, resolve_raptor_contact_return_false
        nop
        lw a0, 0x1c(sp)
        jal resolve_private_target_
        nop
        beqz v0, resolve_raptor_contact_return_false
        nop
        lw a0, 0x1c(sp)
        jal validate_private_owner_
        nop
        beqz v0, resolve_raptor_contact_return_false
        nop
        lw t0, 0x1c(sp)
        lw t1, 0x14(t0)
        ori t1, t1, 0x2
        sw t1, 0x14(t0)
        lw t2, 0x18(sp)
        lw t3, 0x84(t2)
        sw r0, 0x48(t3)
        sw r0, 0x60(t3)
        addiu v0, r0, 0x1
        b resolve_raptor_contact_restore_frame
        nop
    resolve_raptor_contact_return_false:
        or v0, r0, r0
    resolve_raptor_contact_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    extended_contact_interrupt_:
        lw t0, 0x84(a0)
        beqz t0, extended_contact_interrupt_return_false
        nop
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, extended_contact_interrupt_return_false
        sll t2, t1, 0x7
        lui t3, ((K76FalconPrivateStorage.legacy_action_record_base) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.legacy_action_record_base) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x4(t3)
        ori t4, t4, 0x200
        sw t4, 0x4(t3)
        lw t4, 0x44(t3)
        addiu t4, t4, 0x1
        sw t4, 0x44(t3)
    extended_contact_interrupt_return_false:
        jr ra
        or v0, r0, r0
    if pc() - extended_contact_interrupt_ != 0x48 {
        error "resolve_raptor_contact_ recovered size changed"
    }

    // Update callback for the final extended recovery action row.
