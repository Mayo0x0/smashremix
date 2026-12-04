    // @ Arguments: a0 = fighter struct; a1-a3 forwarded unchanged.
    // Validate aligned RDRAM pointer, Falcon ID and extended action before calling
    // the contact search. The native return path is unchanged for other fighters.
    contact_search_hook_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw a2, 0x20(sp)
        sw a3, 0x24(sp)
        lui t0, 0x8000
        sltu at, a0, t0
        bnez at, falcon_search_hook_return
        lui t0, 0x8080
        sltu at, a0, t0
        beqz at, falcon_search_hook_return
        andi t0, a0, 0x3
        bnez t0, falcon_search_hook_return
        nop
        lw t0, 0x8(a0)
        ori t1, r0, Character.id.FALCON
        bne t0, t1, falcon_search_hook_return
        lw t0, 0x24(a0)
        ori t1, r0, 0xf0
        beq t0, t1, falcon_search_call_native_search
        addiu t1, r0, 0xf5
        bne t0, t1, falcon_search_hook_return
        nop
    falcon_search_call_native_search:
        lw a0, 0x18(sp)
        lw a1, 0x1c(sp)
        lw a2, 0x20(sp)
        jal contact_search_
        lw a3, 0x24(sp)
    falcon_search_hook_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - contact_search_hook_ != 0x80 {
        error "contact_search_hook_ recovered size changed"
    }

    // Existing contact target scan and selection logic.
    find_contact_target_:
        addiu sp, sp, -0x50
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        beqz a0, falcon_search_target_search_return
        nop
        lw t0, 0x84(a0)
        beqz t0, falcon_search_target_search_return
        sw t0, 0x1c(sp)
        lw t1, 0x8(t0)
        ori t2, r0, Character.id.FALCON
        bne t1, t2, falcon_search_target_search_return
        lw t1, 0x24(t0)
        ori t2, r0, 0xf0
        beq t1, t2, falcon_search_validate_attacker_port
        addiu t2, r0, 0xf5
        bne t1, t2, falcon_search_target_search_return
        nop
    falcon_search_validate_attacker_port:
        lbu t3, 0xd(t0)
        sltiu at, t3, 0x5
        beqz at, falcon_search_target_search_return
        sw t3, 0x20(sp)
        sll t4, t3, 0x5
        lui t5, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t5, t5, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t5, t5, t4
        sw t5, 0x24(sp)
        lw t6, 0x0(t5)
        lw t7, 0x18(sp)
        bne t6, t7, falcon_search_target_search_return
        lw t6, 0x4(t5)
        addiu at, r0, 0x2
        bne t6, at, falcon_search_target_search_return
        lw t6, 0x18(t5)
        bnez t6, falcon_search_target_search_return
        lw t6, 0xc(t5)
        bnez t6, falcon_search_target_search_return
        nop
        lw t8, 0x830(t0)
        beqz t8, falcon_search_target_search_return
        nop
        lw t9, 0x18(sp)
        beq t8, t9, falcon_search_target_search_return
        sw t8, 0x28(sp)
        lw t9, 0x84(t8)
        beqz t9, falcon_search_target_search_return
        sw t9, 0x2c(sp)
        or a0, t9, r0
        jal validate_fighter_object_
        nop
        beqz v0, falcon_search_target_search_return
        lw t8, 0x28(sp)
        bne v1, t8, falcon_search_target_search_return
        nop
        lw a0, 0x2c(sp)
        jal check_contact_action_
        nop
        beqz v0, falcon_search_target_search_return
        nop
        lw a0, 0x1c(sp)
        lw a1, 0x2c(sp)
        lw a2, 0x24(sp)
        jal check_target_eligibility_
        nop
        beqz v0, falcon_search_target_search_return
        nop
        lw t0, 0x1c(sp)
        lw t3, 0x20(sp)
        lw t5, 0x24(sp)
        lw t8, 0x28(sp)
        lw t9, 0x2c(sp)
        or a0, t0, r0
        or a1, t9, r0
        jal check_target_distance_
        or a2, t5, r0
        beqz v0, falcon_search_target_search_return
        nop
        lw t0, 0x1c(sp)
        lw t3, 0x20(sp)
        lw t5, 0x24(sp)
        lw t8, 0x28(sp)
        lw t9, 0x2c(sp)
        lw t6, 0x18(t5)
        bnez t6, falcon_search_target_search_return
        lw t6, 0xc(t5)
        bnez t6, falcon_search_target_search_return
        nop
        sw t9, 0xc(t5)
        addiu t6, r0, 0x1
        sw t6, 0x18(t5)
        lw t6, 0x14(t5)
        ori t6, t6, 0x80
        sw t6, 0x14(t5)
        lbu t7, 0xd(t9)
        sll t4, t3, 0x5
        lui t6, ((K76FalconPrivateStorage.legacy_owner_record_base) >> 16)
        ori t6, t6, ((K76FalconPrivateStorage.legacy_owner_record_base) & 0xFFFF)
        addu t6, t6, t4
        sw t9, 0x8(t6)
        sw t7, 0xc(t6)
        sll t4, t3, 0x7
        lui t6, ((K76FalconPrivateStorage.legacy_extended_record_base) >> 16)
        ori t6, t6, ((K76FalconPrivateStorage.legacy_extended_record_base) & 0xFFFF)
        addu t6, t6, t4
        sw t9, 0x10(t6)
        sw t7, 0x14(t6)
        addiu at, t5, 0xc
        sw at, 0x18(t6)
        lui t6, ((K76FalconPrivateStorage.K76FalconPrivateFields.raptor_contact_trace) >> 16)
        ori t6, t6, ((K76FalconPrivateStorage.K76FalconPrivateFields.raptor_contact_trace) & 0xFFFF)
        addu t6, t6, t4
        sw t8, 0x40(t6)
        sw t9, 0x74(t6)
        sw t7, 0x6c(t6)
        addiu at, t5, 0xc
        sw at, 0x70(t6)
        addiu at, t5, 0x18
        sw at, 0x48(t6)
        addiu at, r0, 0x3c
        sw at, 0x4c(t6)
        sw at, 0x50(t6)
        addiu at, t0, 0x294
        sw at, 0x7c(t6)
        addiu at, r0, 0x180
        sw at, 0x38(t6)
        lw at, 0x8(t6)
        ori at, at, 0x10
        sw at, 0x8(t6)
        lw a0, 0x18(sp)
        or a1, t5, r0
        jal apply_target_action_
        nop
        beqz v0, falcon_search_target_search_return
        nop
        lw t0, 0x1c(sp)
        sw r0, 0x294(t0)
        sw r0, 0x48(t0)
        sw r0, 0x60(t0)
    falcon_search_target_search_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x50
    if pc() - find_contact_target_ != 0x230 {
        error "find_contact_target_ recovered size changed"
    }

    // Existing native contact application wrapper.
    apply_native_contact_:
        addiu sp, sp, -0x40
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        beqz a0, falcon_search_native_contact_return
        nop
        beqz a1, falcon_search_native_contact_return
        nop
        lw t0, 0x84(a1)
        beqz t0, falcon_search_native_contact_return
        sw t0, 0x20(sp)
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, falcon_search_native_contact_return
        sw t1, 0x24(sp)
        sll t2, t1, 0x5
        lui t3, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t3, t3, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t3, t3, t2
        sw t3, 0x28(sp)
        lw t4, 0x0(t3)
        bne t4, a1, falcon_search_native_contact_return
        lw t4, 0x4(t3)
        addiu at, r0, 0x4
        bne t4, at, falcon_search_native_contact_return
        lw t4, 0x14(t3)
        andi at, t4, 0x4
        beqz at, falcon_search_native_contact_return
        nop
        lw t5, 0x84(a0)
        beqz t5, falcon_search_native_contact_return
        sw t5, 0x2c(sp)
        lw t6, 0xc(t3)
        bne t6, t5, falcon_search_native_contact_return
        nop
        lw a0, 0x18(sp)
        jal Global.native_entry.falcon.resolve_native_contact
        lw a1, 0x1c(sp)
        lw t0, 0x20(sp)
        lw t5, 0x2c(sp)
        lw t7, 0x840(t0)
        lw t8, 0x844(t5)
        lw t9, 0x24(t5)
        lw t1, 0x24(sp)
        sll t2, t1, 0x7
        lui t3, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t3, t3, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t3, t3, t2
        sw t7, 0x1c(t3)
        sw t8, 0x20(t3)
        sw t9, 0x24(t3)
        lw t4, 0x1c(sp)
        bne t8, t4, falcon_search_native_contact_failure
        nop
        lw t4, 0x18(sp)
        bne t7, t4, falcon_search_native_contact_failure
        nop
        addiu at, r0, 0xb3
        bne t9, at, falcon_search_native_contact_failure
        nop
        nop
        lw t4, 0x3c(t3)
        ori t4, t4, 0x6
        sw t4, 0x3c(t3)
        addiu t4, r0, 0x1
        sw t4, 0x8(t3)
        b falcon_search_native_contact_return
        nop
    falcon_search_native_contact_failure:
        addiu t4, r0, 0x3
        sw t4, 0x34(t3)
        addiu t4, r0, -0x1
        sw t4, 0x8(t3)
    falcon_search_native_contact_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x40
    if pc() - apply_native_contact_ != 0x12C {
        error "apply_native_contact_ recovered size changed"
    }

    // Existing target selection scan and geometry tests.
    contact_search_:
        addiu sp, sp, -0x40
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw a2, 0x20(sp)
        sw a3, 0x24(sp)
        lui t0, ((K76FalconPrivateStorage.legacy_attribute_scratch_base) >> 16)
        ori t0, t0, ((K76FalconPrivateStorage.legacy_attribute_scratch_base) & 0xFFFF)
        lui t1, 0x4632
        ori t1, t1, 0x4135
        sw t1, 0x0(t0)
        lw t1, 0x4(t0)
        addiu t1, t1, 0x1
        sw t1, 0x4(t0)
        sw a0, 0x8(t0)
        sw a1, 0xc(t0)
        sw a2, 0x10(t0)
        sw a3, 0x14(t0)
        addiu t1, r0, 0x1
        sw t1, 0x18(t0)
        lui t0, 0x8000
        sltu at, a0, t0
        bnez at, falcon_search_search_return
        lui t0, 0x8080
        sltu at, a0, t0
        beqz at, falcon_search_search_return
        andi t0, a0, 0x3
        bnez t0, falcon_search_search_return
        nop
        lui t0, ((K76FalconPrivateStorage.legacy_attribute_scratch_base) >> 16)
        ori t0, t0, ((K76FalconPrivateStorage.legacy_attribute_scratch_base) & 0xFFFF)
        addiu t1, r0, 0x2
        sw t1, 0x18(t0)
        lw t2, 0x8(a0)
        ori t3, r0, Character.id.FALCON
        bne t2, t3, falcon_search_search_return
        nop
        addiu t1, r0, 0x3
        sw t1, 0x18(t0)
        lw t2, 0x24(a0)
        ori t3, r0, 0xf0
        beq t2, t3, falcon_search_contact_store_search_state
        addiu t3, r0, 0xf5
        bne t2, t3, falcon_search_search_return
        nop
    falcon_search_contact_store_search_state:
        addiu t1, r0, 0x4
        sw t1, 0x18(t0)
        lbu t4, 0xd(a0)
        sltiu at, t4, 0x5
        beqz at, falcon_search_search_return
        nop
        sll t5, t4, 0x7
        lui s0, ((K76FalconPrivateStorage.K76FalconPrivateFields.raptor_contact_trace) >> 16)
        ori s0, s0, ((K76FalconPrivateStorage.K76FalconPrivateFields.raptor_contact_trace) & 0xFFFF)
        addu s0, s0, t5
        lw t5, 0x8(s0)
        ori t5, t5, 0x4
        sw t5, 0x8(s0)
        lw t5, 0x24(s0)
        addiu t5, t5, 0x1
        sw t5, 0x24(s0)
        sw a0, 0x28(s0)
        sw a1, 0x2c(s0)
        sw a2, 0x30(s0)
        sw a3, 0x34(s0)
        sw t2, 0x1c(s0)
        lui t0, 0x8000
        sltu at, a1, t0
        bnez at, falcon_search_reject_invalid_target_pointer
        lui t0, 0x8080
        sltu at, a1, t0
        beqz at, falcon_search_reject_invalid_target_pointer
        andi t0, a1, 0x3
        bnez t0, falcon_search_reject_invalid_target_pointer
        nop
        beq a0, a1, falcon_search_reject_same_fighter
        nop
        lw t6, 0x4(a0)
        beqz t6, falcon_search_reject_missing_attacker_object
        nop
        lw t7, 0x4(a1)
        beqz t7, falcon_search_reject_missing_target_object
        nop
        beq t6, t7, falcon_search_reject_same_fighter
        sw t7, 0x40(s0)
        sw t6, 0x28(sp)
        sw t7, 0x2c(sp)
        lw a0, 0x18(sp)
        jal validate_fighter_object_
        nop
        lw t6, 0x28(sp)
        beqz v0, falcon_search_reject_attacker_object_mismatch
        nop
        bne v1, t6, falcon_search_reject_attacker_object_mismatch
        nop
        lw a0, 0x1c(sp)
        jal validate_fighter_object_
        nop
        lw t7, 0x2c(sp)
        beqz v0, falcon_search_reject_target_object_mismatch
        nop
        bne v1, t7, falcon_search_reject_target_object_mismatch
        nop
        lw a0, 0x18(sp)
        lw a1, 0x1c(sp)
        lw a2, 0x20(sp)
        lw a3, 0x24(sp)
        lbu t4, 0xd(a0)
        sltiu at, t4, 0x5
        beqz at, falcon_search_reject_attacker_port_mismatch
        nop
        lbu t1, 0xd(a1)
        sltiu at, t1, 0x6
        beqz at, falcon_search_reject_target_port_out_of_range
        nop
        beq t4, t1, falcon_search_reject_same_port
        nop
        or a0, t4, r0
        jal Character.port_to_struct_
        nop
        lw t6, 0x18(sp)
        bne v0, t6, falcon_search_reject_attacker_port_mismatch
        nop
        lw t7, 0x1c(sp)
        lbu a0, 0xd(t7)
        jal Character.port_to_struct_
        nop
        lw t7, 0x1c(sp)
        bne v0, t7, falcon_search_reject_target_port_mismatch
        nop
        lui t0, ((Global.match_info) >> 16)
        ori t0, t0, (Global.match_info & 0xFFFF)
        lw t0, 0x0(t0)
        beqz t0, falcon_search_reject_invalid_match_pointer
        nop
        lui t2, 0x8000
        sltu at, t0, t2
        bnez at, falcon_search_reject_invalid_match_pointer
        lui t2, 0x8080
        sltu at, t0, t2
        beqz at, falcon_search_reject_invalid_match_pointer
        andi t2, t0, 0x3
        bnez t2, falcon_search_reject_invalid_match_pointer
        nop
        lbu t2, 0x2(t0)
        beqz t2, falcon_search_prepare_contact_validation
        lbu t2, 0x9(t0)
        bnez t2, falcon_search_prepare_contact_validation
        nop
        lw t6, 0x18(sp)
        lw t7, 0x1c(sp)
        lbu t2, 0xc(t6)
        lbu t3, 0xc(t7)
        beq t2, t3, falcon_search_reject_same_team
        nop
    falcon_search_prepare_contact_validation:
        lw a0, 0x18(sp)
        lw a1, 0x1c(sp)
        lw a2, 0x20(sp)
        lw a3, 0x24(sp)
        lw t6, 0x28(sp)
        lw t7, 0x2c(sp)
        lbu t4, 0xd(a0)
        lbu t1, 0xd(a1)
        lw a0, 0x1c(sp)
        jal check_contact_action_
        nop
        beqz v0, falcon_search_store_rejection_reason
        or t0, v1, r0
        lw a0, 0x18(sp)
        lw a1, 0x1c(sp)
        lw a2, 0x20(sp)
        lw a3, 0x24(sp)
        lw t6, 0x28(sp)
        lw t7, 0x2c(sp)
        lbu t4, 0xd(a0)
        lbu t1, 0xd(a1)
        lui t0, 0x8000
        sltu at, a2, t0
        bnez at, falcon_search_reject_invalid_hitbox_pointer
        lui t0, 0x8080
        sltu at, a2, t0
        beqz at, falcon_search_reject_invalid_hitbox_pointer
        andi t0, a2, 0x3
        bnez t0, falcon_search_reject_invalid_hitbox_pointer
        nop
        addiu t8, a0, 0x294
        subu t9, a2, t8
        sw t9, 0x44(s0)
        bne a2, t8, falcon_search_reject_wrong_hitbox_offset
        nop
        lw t9, 0x0(a2)
        sw t9, 0x3c(s0)
        lw t9, 0x8(s0)
        ori t9, t9, 0x8
        sw t9, 0x8(s0)
        sll t5, t4, 0x5
        lui t8, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t8, t8, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t8, t8, t5
        lw t9, 0x0(t8)
        bne t9, t6, falcon_search_reject_owner_record_mismatch
        nop
        or a2, t8, r0
        jal check_target_eligibility_
        nop
        beqz v0, falcon_search_record_eligibility_failure
        or t0, v1, r0
        lw a0, 0x18(sp)
        lw a1, 0x1c(sp)
        lw a2, 0x20(sp)
        lw a3, 0x24(sp)
        lbu t4, 0xd(a0)
        lbu t1, 0xd(a1)
        lw t6, 0x28(sp)
        sll t5, t4, 0x5
        lui t8, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t8, t8, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t8, t8, t5
        lw t9, 0xc(t8)
        sw t9, 0x74(s0)
        sw a2, 0x7c(s0)
        beqz t9, falcon_search_select_action_181
        nop
        beq t9, a1, falcon_search_select_action_182
        nop
        addiu t0, r0, 0x183
        b falcon_search_store_selected_action
        nop
    falcon_search_select_action_182:
        addiu t0, r0, 0x182
        b falcon_search_store_selected_action
        nop
    falcon_search_select_action_181:
        addiu t0, r0, 0x181
    falcon_search_store_selected_action:
        sw t0, 0x38(s0)
        lui t1, ((K76FalconPrivateStorage.legacy_attribute_scratch_base) >> 16)
        ori t1, t1, ((K76FalconPrivateStorage.legacy_attribute_scratch_base) & 0xFFFF)
        sw t0, 0x18(t1)
        sw r0, 0x78(s0)
        b falcon_search_search_return
        nop
    falcon_search_reject_invalid_target_pointer:
        addiu t0, r0, 0x5
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_same_fighter:
        addiu t0, r0, 0x6
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_missing_attacker_object:
        addiu t0, r0, 0x7
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_missing_target_object:
        addiu t0, r0, 0x8
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_invalid_hitbox_pointer:
        addiu t0, r0, 0x9
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_wrong_hitbox_offset:
        addiu t0, r0, 0xa
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_owner_record_mismatch:
        addiu t0, r0, 0xb
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_target_port_out_of_range:
        addiu t0, r0, 0xc
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_attacker_object_mismatch:
        addiu t0, r0, 0xd
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_target_object_mismatch:
        addiu t0, r0, 0xe
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_attacker_port_mismatch:
        addiu t0, r0, 0xf
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_target_port_mismatch:
        addiu t0, r0, 0x10
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_same_port:
        addiu t0, r0, 0x11
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_same_team:
        addiu t0, r0, 0x12
        b falcon_search_store_rejection_reason
        nop
    falcon_search_reject_invalid_match_pointer:
        addiu t0, r0, 0x13
        b falcon_search_store_rejection_reason
        nop
    falcon_search_record_eligibility_failure:
        bnez t0, falcon_search_store_rejection_reason
        nop
        addiu t0, r0, 0x19
        b falcon_search_store_rejection_reason
        nop
    falcon_search_store_rejection_reason:
        sw t0, 0x38(s0)
        or t1, t0, r0
        lui t0, ((K76FalconPrivateStorage.legacy_attribute_scratch_base) >> 16)
        ori t0, t0, ((K76FalconPrivateStorage.legacy_attribute_scratch_base) & 0xFFFF)
        sw t1, 0x18(t0)
    falcon_search_search_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x40
    if pc() - contact_search_ != 0x4A4 {
        error "contact_search_ recovered size changed"
    }

    // Existing command hook: route private action/contact state.
    command_contact_hook_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        beqz a0, falcon_search_command_hook_return
        nop
        lw t1, 0x84(a0)
        beqz t1, falcon_search_command_hook_return
        nop
        lbu t0, 0xd(t1)
        sltiu at, t0, 0x5
        beqz at, falcon_search_command_hook_return
        sll t2, t0, 0x5
        lui t0, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori t0, t0, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        addu t0, t0, t2
        lw t2, 0x0(t0)
        bne t2, a0, falcon_search_command_hook_return
        nop
        ori at, r0, 0xef
        beq a1, at, falcon_search_command_hook_return
        ori at, r0, 0xf4
        beq a1, at, falcon_search_command_hook_return
        ori at, r0, 0xf0
        beq a1, at, falcon_search_command_hook_return
        addiu at, r0, 0xf5
        beq a1, at, falcon_search_command_hook_return
        ori at, r0, 0xf1
        beq a1, at, falcon_search_command_hook_return
        ori at, r0, 0xf2
        beq a1, at, falcon_search_command_hook_return
        ori at, r0, 0xf3
        beq a1, at, falcon_search_command_hook_return
        nop
        lw a0, 0x18(sp)
        addiu a1, r0, 0x11
        jal set_private_action_state_
        or a2, r0, r0
    falcon_search_command_hook_return:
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
    contact_state_0:
        nop
        nop
        nop
        nop
    contact_state_1:
        nop
        nop
        nop
        nop
    contact_state_2:
        nop
        nop
        nop
        nop
    contact_state_3:
        nop
        nop
        nop
        nop
    contact_state_4:
        nop
        nop
        nop
        nop
    announcement_state:
        nop
        nop
        nop
    if pc() - command_contact_hook_ != 0x130 {
        error "command_contact_hook_ recovered size changed"
    }

    // Existing Charge Falcon Punch action update; preserve its charge, input and effect handling.
