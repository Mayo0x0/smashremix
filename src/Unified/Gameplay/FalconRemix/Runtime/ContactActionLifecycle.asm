    apply_target_action_:
        addiu sp, sp, -0x60
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        beqz a0, falcon_contact_apply_rejected
        nop
        beqz a1, falcon_contact_apply_rejected
        nop
        lw t0, 0x84(a0)
        beqz t0, falcon_contact_apply_rejected
        sw t0, 0x20(sp)
        lw t1, 0x830(t0)
        beqz t1, falcon_contact_apply_rejected
        sw t1, 0x24(sp)
        lw t2, 0x84(t1)
        beqz t2, falcon_contact_apply_rejected
        sw t2, 0x28(sp)
        lw t3, 0xc(a1)
        bne t3, t2, falcon_contact_apply_rejected
        nop
        jal raptor_recovery_interrupt_
        nop
        lw t0, 0x20(sp)
        lbu t3, 0xd(t0)
        sltiu at, t3, 0x5
        beqz at, falcon_contact_apply_rejected
        sw t3, 0x2c(sp)
        sll t4, t3, 0x7
        lui t5, ((K76FalconPrivateStorage.legacy_action_record_base) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.legacy_action_record_base) & 0xFFFF)
        addu t5, t5, t4
        sw t5, 0x30(sp)
        or t6, t5, r0
        addiu t7, r0, 0x20
    falcon_contact_clear_target_words_loop:
        sw r0, 0x0(t6)
        addiu t6, t6, 0x4
        addiu t7, t7, -0x1
        bnez t7, falcon_contact_clear_target_words_loop
        nop
        lui t6, 0x4633
        ori t6, t6, 0x4145
        sw t6, 0x0(t5)
        addiu t6, r0, 0x3
        sw t6, 0x4(t5)
        lw t6, 0x18(sp)
        sw t6, 0x8(t5)
        lw t6, 0x2c(sp)
        sw t6, 0xc(t5)
        lw t6, 0x28(sp)
        sw t6, 0x10(t5)
        lbu t7, 0xd(t6)
        sw t7, 0x14(t5)
        lw t8, 0x1c(sp)
        addiu t7, t8, 0xc
        sw t7, 0x18(t5)
        sw t6, 0x1c(t5)
        addiu t7, t8, 0x8
        sw t7, 0x20(t5)
        lw t9, 0x20(sp)
        lw t7, 0x24(t9)
        sw t7, 0x24(t5)
        addiu t7, r0, 0xf2
        sw t7, 0x28(t5)
        lui t7, (apply_target_action_ >> 16)
        ori t7, t7, (apply_target_action_ & 0xFFFF)
        sw t7, 0x54(t5)
        lui t7, (raptor_contact_update_ >> 16)
        ori t7, t7, (raptor_contact_update_ & 0xFFFF)
        sw t7, 0x58(t5)
        lui t7, (extended_contact_interrupt_ >> 16)
        ori t7, t7, (extended_contact_interrupt_ & 0xFFFF)
        sw t7, 0x5c(t5)
        lui t7, (extended_contact_physics_ >> 16)
        ori t7, t7, (extended_contact_physics_ & 0xFFFF)
        sw t7, 0x60(t5)
        lui t7, (raptor_contact_map_ >> 16)
        ori t7, t7, (raptor_contact_map_ & 0xFFFF)
        sw t7, 0x64(t5)
        lw t3, 0x2c(sp)
        sll t4, t3, 0x7
        lui t6, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t6, t6, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t6, t6, t4
        sw t6, 0x34(sp)
        or t7, t6, r0
        addiu t8, r0, 0x20
    falcon_contact_clear_contact_words_loop:
        sw r0, 0x0(t7)
        addiu t7, t7, 0x4
        addiu t8, t8, -0x1
        bnez t8, falcon_contact_clear_contact_words_loop
        nop
        lui t7, 0x4633
        ori t7, t7, 0x4434
        sw t7, 0x0(t6)
        addiu t7, r0, 0x1
        sw t7, 0x4(t6)
        addiu t7, r0, 0x1
        sw t7, 0x3c(t6)
        lw t7, 0x18(sp)
        sw t7, 0xc(t6)
        lw t7, 0x20(sp)
        sw t7, 0x10(t6)
        lw t7, 0x28(sp)
        sw t7, 0x14(t6)
        lw t7, 0x24(sp)
        sw t7, 0x18(t6)
        lw t8, 0x1c(sp)
        addiu t9, r0, 0x4
        sw t9, 0x4(t8)
        sw r0, 0x8(t8)
        sw r0, 0x18(t8)
        lw t9, 0x14(t8)
        ori t9, t9, 0x87
        sw t9, 0x14(t8)
        lw a0, 0x18(sp)
        ori a1, r0, 0xf2
        jal change_action_from_start_
        nop
        lw t0, 0x20(sp)
        lw t5, 0x30(sp)
        lw t7, 0x4(t5)
        ori t7, t7, 0x2c
        sw t7, 0x4(t5)
        addiu t7, r0, 0x1
        sw t7, 0x34(t5)
        lw t7, 0x24(t0)
        sw t7, 0x2c(t5)
        or a0, t0, r0
        jal Global.native.set_fighter_control_byte_
        addiu a1, r0, 0x3f
        lw a0, 0x18(sp)
        jal Global.native_entry.falcon.contact_action_native_setup
        nop
        lw t0, 0x20(sp)
        lw t1, 0x24(sp)
        lw t2, 0x28(sp)
        sw t1, 0x840(t0)
        lw t3, 0x14c(t2)
        addiu at, r0, 0x1
        bne t3, at, falcon_contact_set_target_status_flag
        nop
        lhu t4, 0xb18(t0)
        lbu t5, 0x192(t0)
        ori t4, t4, 0x4
        andi t5, t5, 0xffef
        sh t4, 0xb18(t0)
        b falcon_contact_commit_target_action
        sb t5, 0x192(t0)
    falcon_contact_set_target_status_flag:
        lbu t5, 0x192(t0)
        ori t5, t5, 0x10
        sb t5, 0x192(t0)
    falcon_contact_commit_target_action:
        lw t6, 0x34(sp)
        sw t1, 0x1c(t6)
        lw a0, 0x1c(sp)
        jal validate_private_owner_
        nop
        lw t0, 0x20(sp)
        sw r0, 0x48(t0)
        sw r0, 0x60(t0)
        addiu v0, r0, 0x1
        b falcon_contact_apply_return
        nop
    falcon_contact_apply_rejected:
        or v0, r0, r0
    falcon_contact_apply_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x60
    if pc() - apply_target_action_ != 0x298 {
        error "apply_target_action_ recovered size changed"
    }

    // Resolve the existing target contact and native capture/damage action sequence.
    resolve_target_contact_:
        addiu sp, sp, -0x50
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw r0, 0x24(sp)
        sw r0, 0x28(sp)
        sw r0, 0x2c(sp)
        sw r0, 0x30(sp)
        sw r0, 0x34(sp)
        beqz a0, falcon_contact_resolve_invalid_input
        nop
        beqz a1, falcon_contact_resolve_invalid_input
        nop
        lw t0, 0x84(a0)
        beqz t0, falcon_contact_resolve_invalid_input
        sw t0, 0x20(sp)
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, falcon_contact_resolve_invalid_input
        sll t2, t1, 0x7
        lui t3, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t3, t3, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t3, t3, t2
        sw t3, 0x24(sp)
        lui t4, 0x4633
        ori t4, t4, 0x4434
        sw t4, 0x0(t3)
        lw t4, 0x4(t3)
        addiu t4, t4, 0x1
        sw t4, 0x4(t3)
        sw r0, 0x8(t3)
        sw r0, 0x30(t3)
        sw r0, 0x34(t3)
        sw r0, 0x28(t3)
        sw r0, 0x40(t3)
        sw r0, 0x44(t3)
        sw r0, 0x48(t3)
        sw r0, 0x4c(t3)
        addiu t4, r0, 0x1
        sw t4, 0x3c(t3)
        lw t4, 0x18(sp)
        sw t4, 0xc(t3)
        lw t4, 0x20(sp)
        sw t4, 0x10(t3)
        lw t5, 0xc(a1)
        beqz t5, falcon_contact_resolve_invalid_input
        sw t5, 0x28(sp)
        sw t5, 0x14(t3)
        lw t6, 0x4(t5)
        beqz t6, falcon_contact_resolve_invalid_input
        sw t6, 0x2c(sp)
        sw t6, 0x18(t3)
        lw t7, 0x840(t0)
        bnez t7, falcon_contact_resolve_already_active
        lw t7, 0x844(t5)
        bnez t7, falcon_contact_resolve_already_active
        nop
        lbu t7, 0xd(t0)
        sll t8, t7, 0x2
        lui t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) >> 16)
        ori t9, t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) & 0xFFFF)
        addu t9, t9, t8
        sw r0, 0x0(t9)
        lui t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) >> 16)
        ori t9, t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) & 0xFFFF)
        addu t9, t9, t8
        sw r0, 0x0(t9)
        lui t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) >> 16)
        ori t9, t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) & 0xFFFF)
        addu t9, t9, t8
        sw r0, 0x0(t9)
        lw t6, 0x14c(t5)
        sw t6, 0x34(sp)
        bnez t6, falcon_contact_resolve_change_target_action
        nop
        lui t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) >> 16)
        ori t9, t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) & 0xFFFF)
        addu t9, t9, t8
        addiu t6, r0, 0x1
        sw t6, 0x0(t9)
        lui t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) >> 16)
        ori t9, t9, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) & 0xFFFF)
        addu t9, t9, t8
        lw t7, 0x78(t0)
        lw t6, 0x78(t5)
        lwc1 f0, 0x4(t7)
        lwc1 f2, 0x4(t6)
        sub.s f2, f2, f0
        swc1 f2, 0x0(t9)
    falcon_contact_resolve_change_target_action:
        or a0, t0, r0
        jal Global.native.set_fighter_control_byte_
        addiu a1, r0, 0x3f
        lw a0, 0x18(sp)
        jal Global.native_entry.falcon.contact_action_native_setup
        nop
        lw t0, 0x20(sp)
        lw t5, 0x28(sp)
        lw t6, 0x2c(sp)
        sw t6, 0x840(t0)
        lw t7, 0x14c(t5)
        addiu at, r0, 0x1
        bne t7, at, falcon_contact_resolve_set_target_status_flag
        nop
        lhu t8, 0xb18(t0)
        lbu t9, 0x192(t0)
        ori t8, t8, 0x4
        andi t9, t9, 0xffef
        sh t8, 0xb18(t0)
        b falcon_contact_resolve_call_native_contact
        sb t9, 0x192(t0)
    falcon_contact_resolve_set_target_status_flag:
        lbu t9, 0x192(t0)
        ori t9, t9, 0x10
        sb t9, 0x192(t0)
    falcon_contact_resolve_call_native_contact:
        lw a0, 0x2c(sp)
        jal Global.native_entry.falcon.resolve_native_contact
        lw a1, 0x18(sp)
        lw t0, 0x20(sp)
        lw t5, 0x28(sp)
        lw t6, 0x2c(sp)
        lw t7, 0x840(t0)
        bne t7, t6, falcon_contact_resolve_owner_mismatch
        lw t8, 0x844(t5)
        lw at, 0x18(sp)
        bne t8, at, falcon_contact_resolve_owner_mismatch
        lw t9, 0x24(t5)
        addiu at, r0, 0xb3
        bne t9, at, falcon_contact_resolve_action_mismatch
        nop
        lw t0, 0x34(sp)
        bnez t0, falcon_contact_continue_target_state_checks
        nop
        lw a0, 0x18(sp)
        lw a1, 0x2c(sp)
        jal Global.native_entry.falcon.contact_query_native_call
        addiu a2, sp, 0x38
        lwc1 f0, 0x38(sp)
        abs.s f2, f0
        lui t0, 0x43d2
        ori t0, t0, 0x0
        mtc1 t0, f4
        c.le.s f2, f4
        nop
        bc1t falcon_contact_use_positive_180_degrees
        nop
        b falcon_contact_clear_contact_angle
        nop
    falcon_contact_use_positive_180_degrees:
        lui t4, 0x4334
        ori t4, t4, 0x0
        mtc1 t4, f16
        c.le.s f2, f16
        nop
        bc1t falcon_contact_check_attacker_position
        nop
        mfc1 t5, f0
        bgez t5, falcon_contact_use_positive_angle
        nop
        lui t5, 0xc334
        b falcon_contact_store_contact_angle
        nop
    falcon_contact_use_positive_angle:
        lui t5, 0x4334
    falcon_contact_store_contact_angle:
        mtc1 t5, f0
        swc1 f0, 0x38(sp)
    falcon_contact_check_attacker_position:
        lw t0, 0x20(sp)
        lw t1, 0x78(t0)
        beqz t1, falcon_contact_clear_contact_angle
        nop
        lw t2, 0x28(sp)
        lw t3, 0x78(t2)
        beqz t3, falcon_contact_clear_contact_angle
        nop
        lwc1 f6, 0x0(t1)
        lwc1 f8, 0x0(t3)
        sub.s f10, f8, f6
        add.s f12, f10, f0
        abs.s f14, f12
        lui t4, 0x4334
        ori t4, t4, 0x0
        mtc1 t4, f16
        c.le.s f14, f16
        nop
        bc1t falcon_contact_calculate_signed_direction
        nop
        b falcon_contact_clear_contact_angle
        nop
    falcon_contact_calculate_signed_direction:
        mul.s f18, f10, f12
        mtc1 r0, f16
        c.lt.s f18, f16
        nop
        bc1f falcon_contact_check_target_sprite
        nop
        lui t4, 0x42c0
        ori t4, t4, 0x0
        mtc1 t4, f16
        c.le.s f14, f16
        nop
        bc1t falcon_contact_check_target_sprite
        nop
    falcon_contact_clear_contact_angle:
        sw r0, 0x38(sp)
    falcon_contact_check_target_sprite:
        lw t0, 0x2c(sp)
        lw t1, 0x74(t0)
        beqz t1, falcon_contact_resolve_missing_target_sprite
        nop
        addiu a0, t1, 0x1c
        jal Global.native_entry.falcon.contact_position_native_call
        addiu a1, sp, 0x38
        lw t0, 0x20(sp)
        lbu t1, 0xd(t0)
        sll t2, t1, 0x2
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        beqz t4, falcon_contact_continue_target_state_checks
        nop
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x78(t0)
        lwc1 f0, 0x4(t4)
        lwc1 f2, 0x0(t3)
        add.s f0, f0, f2
        swc1 f0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) & 0xFFFF)
        addu t3, t3, t2
        lw t5, 0x28(sp)
        lw t4, 0x78(t5)
        lwc1 f0, 0x4(t4)
        swc1 f0, 0x0(t3)
    falcon_contact_continue_target_state_checks:
        lw t0, 0x20(sp)
        lw t5, 0x28(sp)
        lw t6, 0x2c(sp)
        lw t7, 0x840(t0)
        lw t8, 0x844(t5)
        lw t9, 0x24(t5)
        lw t3, 0x24(sp)
        sw t7, 0x1c(t3)
        sw t8, 0x20(t3)
        sw t9, 0x24(t3)
        bne t7, t6, falcon_contact_resolve_owner_mismatch
        lw at, 0x18(sp)
        bne t8, at, falcon_contact_resolve_owner_mismatch
        addiu at, r0, 0xb3
        bne t9, at, falcon_contact_resolve_action_mismatch
        nop
        lw t4, 0x3c(t3)
        ori t4, t4, 0x6
        sw t4, 0x3c(t3)
        addiu t4, r0, 0x1
        sw t4, 0x8(t3)
        lw t4, 0x1c(sp)
        lw t5, 0x14(t4)
        ori t5, t5, 0x4
        sw t5, 0x14(t4)
        addiu v0, r0, 0x1
        b falcon_contact_resolve_return
        nop
    falcon_contact_resolve_invalid_input:
        addiu t9, r0, 0x1
        b falcon_contact_resolve_clear_target_contact
        sw t9, 0x30(sp)
    falcon_contact_resolve_already_active:
        addiu t9, r0, 0x2
        b falcon_contact_resolve_clear_target_contact
        sw t9, 0x30(sp)
    falcon_contact_resolve_owner_mismatch:
        addiu t9, r0, 0x3
        b falcon_contact_resolve_cleanup_owner_links
        sw t9, 0x30(sp)
    falcon_contact_resolve_action_mismatch:
        addiu t9, r0, 0x4
        sw t9, 0x30(sp)
        b falcon_contact_resolve_cleanup_owner_links
        nop
    falcon_contact_resolve_missing_target_sprite:
        addiu t9, r0, 0x9
        sw t9, 0x30(sp)
    falcon_contact_resolve_cleanup_owner_links:
        lw t0, 0x20(sp)
        lw t5, 0x28(sp)
        lw t6, 0x2c(sp)
        lw t7, 0x840(t0)
        bne t7, t6, falcon_contact_resolve_check_attacker_link
        lw t7, 0x844(t5)
        lw t8, 0x18(sp)
        bne t7, t8, falcon_contact_resolve_check_attacker_link
        nop
        lw a0, 0x20(sp)
        jal Global.native.set_fighter_control_byte_
        or a1, r0, r0
        lw a0, 0x18(sp)
        jal Global.native_entry.falcon.contact_owner_cleanup_call
        lw a1, 0x2c(sp)
        b falcon_contact_resolve_clear_target_contact
        nop
    falcon_contact_resolve_check_attacker_link:
        lw t0, 0x20(sp)
        lw t6, 0x2c(sp)
        lw t7, 0x840(t0)
        bne t7, t6, falcon_contact_resolve_check_target_link
        nop
        sw r0, 0x840(t0)
        lw a0, 0x20(sp)
        jal Global.native.set_fighter_control_byte_
        or a1, r0, r0
    falcon_contact_resolve_check_target_link:
        lw t5, 0x28(sp)
        lw t7, 0x844(t5)
        lw t8, 0x18(sp)
        bne t7, t8, falcon_contact_resolve_clear_target_contact
        nop
        sw r0, 0x844(t5)
    falcon_contact_resolve_clear_target_contact:
        lw a0, 0x2c(sp)
        beqz a0, falcon_contact_resolve_check_result_record
        lw a1, 0x24(sp)
        jal restore_target_action_
        nop
    falcon_contact_resolve_check_result_record:
        lw t9, 0x30(sp)
        lw t3, 0x24(sp)
        beqz t3, falcon_contact_resolve_failure
        nop
        sw t9, 0x34(t3)
        addiu t4, r0, -0x1
        sw t4, 0x8(t3)
    falcon_contact_resolve_failure:
        or v0, r0, r0
    falcon_contact_resolve_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x50
    if pc() - resolve_target_contact_ != 0x500 {
        error "resolve_target_contact_ recovered size changed"
    }

    // Finish the existing contact state and transition the fighter action.
    finish_contact_action_:
        addiu sp, sp, -0x50
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        beqz a0, falcon_contact_finish_failure
        nop
        beqz a1, falcon_contact_finish_failure
        nop
        lw t0, 0x84(a0)
        beqz t0, falcon_contact_finish_failure
        sw t0, 0x20(sp)
        lw t1, 0xc(a1)
        beqz t1, falcon_contact_finish_failure
        sw t1, 0x24(sp)
        lw t2, 0x4(t1)
        beqz t2, falcon_contact_finish_failure
        sw t2, 0x28(sp)
        lw t3, 0x840(t0)
        bne t3, t2, falcon_contact_finish_failure
        lw t3, 0x844(t1)
        lw t4, 0x18(sp)
        bne t3, t4, falcon_contact_finish_failure
        lw t3, 0x24(t1)
        addiu at, r0, 0xb3
        bne t3, at, falcon_contact_finish_failure
        nop
        lw a0, 0x18(sp)
        jal release_target_state_
        lw a1, 0x1c(sp)
        beqz v0, falcon_contact_finish_failure
        nop
        lw t0, 0x20(sp)
        lw t1, 0x24(sp)
        lw t2, 0x840(t0)
        bnez t2, falcon_contact_finish_failure
        lw t2, 0x844(t1)
        bnez t2, falcon_contact_finish_failure
        nop
        lw a0, 0x18(sp)
        ori a1, r0, 0xf3
        jal change_action_from_start_
        nop
        lw t0, 0x20(sp)
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, falcon_contact_finish_success
        sll t2, t1, 0x7
        lui t3, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t3, t3, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t3, t3, t2
        addiu t4, r0, 0x5
        sw t4, 0x30(t3)
    falcon_contact_finish_success:
        addiu v0, r0, 0x1
        b falcon_contact_finish_return
        nop
    if pc() - finish_contact_action_ != 0xDC {
        error "finish_contact_action_ recovered size changed"
    }

    // Original action threshold gate for the native contact routine.
    contact_action_gate_:
        sw ra, 0x8(sp)
        slti at, t4, 0x28
        beqz at, falcon_contact_gate_store_status
        or a0, t4, r0
        jal Global.native.get_stick_jump_action_
        nop
        sw v0, 0xc(sp)
        b falcon_contact_gate_return
        nop
    falcon_contact_gate_store_status:
        addiu t3, r0, 0x10
        sw t3, 0xc(sp)
    falcon_contact_gate_return:
        lw ra, 0x8(sp)
        jr ra
        nop
        nop
    falcon_contact_finish_failure:
        or v0, r0, r0
    falcon_contact_finish_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x50
    if pc() - contact_action_gate_ != 0x4C {
        error "contact_action_gate_ recovered size changed"
    }

    // Existing target state release and native collision/action cleanup.
    release_target_state_:
        addiu sp, sp, -0x40
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw r0, 0x28(sp)
        sw r0, 0x2c(sp)
        beqz a0, falcon_contact_release_failure
        nop
        beqz a1, falcon_contact_release_failure
        nop
        lw t0, 0x84(a0)
        beqz t0, falcon_contact_release_failure
        sw t0, 0x20(sp)
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, falcon_contact_release_failure
        sll t2, t1, 0x7
        lui t3, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t3, t3, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t3, t3, t2
        sw t3, 0x24(sp)
        lw t4, 0x2c(t3)
        addiu t4, t4, 0x1
        sw t4, 0x2c(t3)
        lw t4, 0x14(a1)
        andi at, t4, 0x4
        beqz at, falcon_contact_release_set_state_two
        nop
        lw a0, 0xc(a1)
        beqz a0, falcon_contact_release_check_owner_link
        nop
        jal validate_fighter_object_
        nop
        beqz v0, falcon_contact_release_check_owner_link
        sw v1, 0x28(sp)
        lw t0, 0x20(sp)
        lw t5, 0x1c(sp)
        lw t6, 0xc(t5)
        lw t7, 0x28(sp)
        lw t8, 0x840(t0)
        lw t9, 0x844(t6)
        lw at, 0x18(sp)
        sw r0, 0x2c(sp)
        beq t8, t7, falcon_contact_release_check_contact_status
        nop
        bnez t8, falcon_contact_release_check_owner_link
        nop
        bne t9, at, falcon_contact_release_check_owner_link
        nop
        b falcon_contact_release_set_success
        nop
    falcon_contact_release_check_contact_status:
        beq t9, at, falcon_contact_release_change_action
        nop
        bnez t9, falcon_contact_release_check_owner_link
        nop
    falcon_contact_release_set_success:
        addiu t4, r0, 0x1
        sw t4, 0x2c(sp)
    falcon_contact_release_change_action:
        lw a0, 0x20(sp)
        jal Global.native.set_fighter_control_byte_
        or a1, r0, r0
        lw a0, 0x18(sp)
        jal Global.native_entry.falcon.contact_owner_cleanup_call
        lw a1, 0x28(sp)
        lw t0, 0x20(sp)
        lw t5, 0x1c(sp)
        lw t6, 0xc(t5)
        lw t7, 0x840(t0)
        bnez t7, falcon_contact_release_check_owner_link
        lw t7, 0x844(t6)
        bnez t7, falcon_contact_release_check_owner_link
        nop
        lw a0, 0x28(sp)
        jal restore_target_action_
        lw a1, 0x24(sp)
        beqz v0, falcon_contact_release_set_status_eight
        nop
        lw t3, 0x24(sp)
        lw t4, 0x2c(sp)
        beqz t4, falcon_contact_release_set_state_one
        nop
        addiu t5, r0, 0x3
        sw t5, 0x30(t3)
        lw t5, 0x3c(t3)
        ori t5, t5, 0x10
        b falcon_contact_release_mark_status_flag
        sw t5, 0x3c(t3)
    falcon_contact_release_set_state_one:
        addiu t5, r0, 0x1
        sw t5, 0x30(t3)
    falcon_contact_release_mark_status_flag:
        lw t4, 0x3c(t3)
        ori t4, t4, 0x8
        sw t4, 0x3c(t3)
        b falcon_contact_release_clear_contact_flag
        addiu v0, r0, 0x1
    falcon_contact_release_set_status_eight:
        lw t3, 0x24(sp)
        addiu t4, r0, 0x8
        sw t4, 0x34(t3)
        addiu t4, r0, -0x2
        sw t4, 0x30(t3)
        or v0, r0, r0
        b falcon_contact_release_clear_contact_flag
        nop
    falcon_contact_release_check_owner_link:
        lw t0, 0x20(sp)
        lw t7, 0x28(sp)
        lw t8, 0x840(t0)
        bne t8, t7, falcon_contact_release_set_status_seven
        nop
        sw r0, 0x840(t0)
        lw a0, 0x20(sp)
        jal Global.native.set_fighter_control_byte_
        or a1, r0, r0
    falcon_contact_release_set_status_seven:
        lw t3, 0x24(sp)
        addiu t4, r0, 0x7
        sw t4, 0x34(t3)
        addiu t4, r0, -0x1
        sw t4, 0x30(t3)
        or v0, r0, r0
        b falcon_contact_release_clear_contact_flag
        nop
    falcon_contact_release_set_state_two:
        lw t3, 0x24(sp)
        addiu t4, r0, 0x2
        sw t4, 0x30(t3)
        addiu v0, r0, 0x1
    falcon_contact_release_clear_contact_flag:
        lw t5, 0x1c(sp)
        lw t4, 0x14(t5)
        andi t4, t4, 0xfffb
        sw t4, 0x14(t5)
        b falcon_contact_release_return
        nop
    falcon_contact_release_failure:
        or v0, r0, r0
    falcon_contact_release_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x40
    if pc() - release_target_state_ != 0x210 {
        error "release_target_state_ recovered size changed"
    }

    // Restore the affected fighter through the original native action path.
    restore_target_action_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw r0, 0x20(sp)
        beqz a0, falcon_contact_restore_mark_failed
        nop
        lw t0, 0x84(a0)
        beqz t0, falcon_contact_restore_mark_failed
        sw t0, 0x24(sp)
        lw t1, 0x24(t0)
        addiu at, r0, 0xb3
        bne t1, at, falcon_contact_restore_save_observed_action
        nop
        lw t2, 0x844(t0)
        bnez t2, falcon_contact_restore_mark_failed
        nop
        lw t3, 0x14c(t0)
        lw t4, 0x1c(sp)
        sw t3, 0x40(t4)
        beqz t3, falcon_contact_restore_default_action
        addiu t5, r0, 0x1a
        b falcon_contact_restore_save_action
        nop
    falcon_contact_restore_default_action:
        addiu t5, r0, 0xa
    falcon_contact_restore_save_action:
        sw t5, 0x20(sp)
        sw t5, 0x44(t4)
        lw a0, 0x24(sp)
        jal Global.native.set_fighter_control_byte_
        or a1, r0, r0
        lw t0, 0x24(sp)
        sw r0, 0x48(t0)
        sw r0, 0x4c(t0)
        sw r0, 0x50(t0)
        sw r0, 0x54(t0)
        sw r0, 0x58(t0)
        sw r0, 0x5c(t0)
        sw r0, 0x60(t0)
        lw a0, 0x18(sp)
        jal change_action_from_start_
        lw a1, 0x20(sp)
        lw t0, 0x24(sp)
        sw r0, 0x48(t0)
        sw r0, 0x4c(t0)
        sw r0, 0x50(t0)
        sw r0, 0x54(t0)
        sw r0, 0x58(t0)
        sw r0, 0x5c(t0)
        sw r0, 0x60(t0)
        lw t1, 0x24(t0)
        lw t2, 0x1c(sp)
        sw t1, 0x4c(t2)
        lw t3, 0x20(sp)
        bne t1, t3, falcon_contact_restore_mark_failed
        nop
        addiu t4, r0, 0x1
        sw t4, 0x48(t2)
        lw t5, 0x3c(t2)
        ori t5, t5, 0x20
        sw t5, 0x3c(t2)
        addiu v0, r0, 0x1
        b falcon_contact_restore_return
        nop
    falcon_contact_restore_save_observed_action:
        lw t2, 0x1c(sp)
        sw t1, 0x4c(t2)
        addiu t3, r0, 0x2
        sw t3, 0x48(t2)
        addiu v0, r0, 0x1
        b falcon_contact_restore_return
        nop
    falcon_contact_restore_mark_failed:
        lw t2, 0x1c(sp)
        beqz t2, falcon_contact_restore_failure
        nop
        addiu t3, r0, -0x1
        sw t3, 0x48(t2)
    falcon_contact_restore_failure:
        or v0, r0, r0
    falcon_contact_restore_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - restore_target_action_ != 0x13C {
        error "restore_target_action_ recovered size changed"
    }

    // Update callback for original extended action row EF ground entry; preserve private owner and action changes.
