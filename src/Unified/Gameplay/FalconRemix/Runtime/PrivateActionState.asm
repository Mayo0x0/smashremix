    private_state_for_fighter_:
        beqz a0, falcon_state_state_lookup_failure
        nop
        lw t0, 0x84(a0)
        beqz t0, falcon_state_state_lookup_failure
        nop
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, falcon_state_state_lookup_failure
        sll t2, t1, 0x5
        lui v0, (K76_FALCON_PRIVATE_RECORDS >> 16)
        ori v0, v0, (K76_FALCON_PRIVATE_RECORDS & 0xFFFF)
        jr ra
        addu v0, v0, t2
    falcon_state_state_lookup_failure:
        jr ra
        or v0, r0, r0
    if pc() - private_state_for_fighter_ != 0x3C {
        error "private_state_for_fighter_ recovered size changed"
    }

    // Resolve the current private record and test its existing action-owner fields.
    read_action_owner_state_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw r0, 0x1c(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, falcon_state_owner_state_return
        nop
        sw v0, 0x1c(sp)
        or a0, v0, r0
        jal resolve_private_fighter_
        nop
        lw v0, 0x1c(sp)
        lw t0, 0x18(sp)
        lw t1, 0x84(t0)
        lbu t2, 0xd(t1)
        sltiu at, t2, 0x5
        beqz at, falcon_state_owner_state_return
        sll t3, t2, 0x5
        lui t4, ((K76FalconPrivateStorage.legacy_owner_record_base) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.legacy_owner_record_base) & 0xFFFF)
        addu t4, t4, t3
        sw t4, 0x20(sp)
        sll t3, t2, 0x7
        lui t5, ((K76FalconPrivateStorage.legacy_extended_record_base) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.legacy_extended_record_base) & 0xFFFF)
        addu t5, t5, t3
        sw t5, 0x24(sp)
        lw t6, 0x0(t4)
        addiu t6, t6, 0x1
        bnez t6, falcon_state_load_existing_owner_record
        nop
        addiu t6, r0, 0x1
    falcon_state_load_existing_owner_record:
        lw v0, 0x1c(sp)
        lw t7, 0xc(v0)
        or t8, t5, r0
        addiu t9, r0, 0x20
    falcon_state_clear_owner_state_loop:
        sw r0, 0x0(t8)
        addiu t8, t8, 0x4
        addiu t9, t9, -0x1
        bnez t9, falcon_state_clear_owner_state_loop
        nop
        lui t8, 0x4633
        ori t8, t8, 0x4231
        sw t8, 0x0(t5)
        sw t6, 0x4(t5)
        sw t2, 0x8(t5)
        sw t7, 0xc(t5)
        addiu t8, v0, 0xc
        sw t8, 0x18(t5)
        sw t6, 0x0(t4)
        sw t7, 0x4(t4)
        sw r0, 0x8(t4)
        addiu t8, r0, -0x1
        sw t8, 0xc(t4)
        sw r0, 0x10(t4)
        sw r0, 0x14(t4)
        addiu t8, r0, 0x1
        sw t8, 0x18(t4)
        sw r0, 0x1c(t4)
        sw r0, 0x0(v0)
        sw r0, 0x4(v0)
        sw r0, 0x8(v0)
        sw r0, 0xc(v0)
        sw r0, 0x10(v0)
        sw r0, 0x14(v0)
        sw r0, 0x18(v0)
        sw r0, 0x1c(v0)
        sll t3, t2, 0x2
        lui t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) & 0xFFFF)
        addu t4, t4, t3
        sw r0, 0x0(t4)
        lui t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) & 0xFFFF)
        addu t4, t4, t3
        sw r0, 0x0(t4)
        lui t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) & 0xFFFF)
        addu t4, t4, t3
        sw r0, 0x0(t4)
        lui t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_x) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_x) & 0xFFFF)
        addu t4, t4, t3
        sw r0, 0x0(t4)
        lui t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_y) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_y) & 0xFFFF)
        addu t4, t4, t3
        sw r0, 0x0(t4)
        lui t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_valid) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_valid) & 0xFFFF)
        addu t4, t4, t3
        sw r0, 0x0(t4)
        lui t4, (K76RecoveredState.env_moveset >> 16)
        ori t4, t4, (K76RecoveredState.env_moveset & 0xFFFF)
        addu t4, t4, t3
        sw r0, 0x0(t4)
    falcon_state_owner_state_return:
        lw v0, 0x1c(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - read_action_owner_state_ != 0x194 {
        error "read_action_owner_state_ recovered size changed"
    }

    // Update the existing private action record and its associated target/cleanup state.
    set_private_action_state_:
        addiu sp, sp, -0x40
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw a2, 0x20(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, falcon_state_set_state_failure
        nop
        sw v0, 0x24(sp)
        or a0, v0, r0
        jal resolve_private_fighter_
        nop
        lw v0, 0x24(sp)
        lw t0, 0x18(sp)
        lw t1, 0x84(t0)
        lbu t2, 0xd(t1)
        sltiu at, t2, 0x5
        beqz at, falcon_state_set_state_failure
        sll t3, t2, 0x5
        lui t4, ((K76FalconPrivateStorage.legacy_owner_record_base) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.legacy_owner_record_base) & 0xFFFF)
        addu t4, t4, t3
        sw t4, 0x28(sp)
        sll t3, t2, 0x7
        lui t5, ((K76FalconPrivateStorage.legacy_extended_record_base) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.legacy_extended_record_base) & 0xFFFF)
        addu t5, t5, t3
        sw t5, 0x2c(sp)
        lw t6, 0x18(t4)
        addiu at, r0, 0x1
        beq t6, at, falcon_state_check_same_action
        nop
        lw t7, 0x20(sp)
        beqz t7, falcon_state_lookup_secondary_state_group
        nop
        lw t7, 0x28(t5)
        ori t7, t7, 0x1
        sw t7, 0x28(t5)
        b falcon_state_set_state_failure
        nop
    falcon_state_check_same_action:
        lw t6, 0x0(t4)
        lw t7, 0x10(t4)
        beq t6, t7, falcon_state_mark_action_unchanged
        nop
        lw v0, 0x24(sp)
        lw t8, 0xc(v0)
        sw t8, 0x34(t5)
        lw t8, 0xc(t4)
        sw t8, 0x38(t5)
        lw t8, 0x14(v0)
        sw t8, 0x3c(t5)
        lw t8, 0x0(v0)
        sw t8, 0x40(t5)
        lw t8, 0x8(v0)
        sw t8, 0x1c(t5)
        lw t8, 0x4(v0)
        sw t8, 0x20(t5)
        lw t8, 0x18(v0)
        sw t8, 0x24(t5)
        or a0, v0, r0
        jal resolve_private_contact_
        nop
        lw v0, 0x24(sp)
        lw t4, 0x28(sp)
        lw t5, 0x2c(sp)
        lw t0, 0x18(sp)
        lw t1, 0x84(t0)
        lbu t2, 0xd(t1)
        lw t8, 0x14(v0)
        andi at, t8, 0x4
        beqz at, falcon_state_increment_action_counter
        nop
        lw a0, 0x18(sp)
        jal release_target_state_
        or a1, v0, r0
        lw v0, 0x24(sp)
        lw t4, 0x28(sp)
        lw t5, 0x2c(sp)
        lw t0, 0x18(sp)
        lw t1, 0x84(t0)
        lbu t2, 0xd(t1)
    falcon_state_increment_action_counter:
        lw t6, 0x0(t4)
        lw t8, 0x14(t4)
        addiu t8, t8, 0x1
        sw t8, 0x14(t4)
        sw t8, 0x2c(t5)
        lw t9, 0x1c(sp)
        sw t9, 0x1c(t4)
        sw t9, 0x30(t5)
        sw t6, 0x10(t4)
        sw t6, 0x64(t5)
        addiu t8, r0, 0x2
        sw t8, 0x18(t4)
        sll t3, t2, 0x2
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_x) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_x) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_y) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_y) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_valid) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_valid) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, (K76RecoveredState.env_moveset >> 16)
        ori t8, t8, (K76RecoveredState.env_moveset & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lw v0, 0x24(sp)
        sw r0, 0x0(v0)
        sw r0, 0x4(v0)
        sw r0, 0x8(v0)
        sw r0, 0xc(v0)
        sw r0, 0x10(v0)
        sw r0, 0x14(v0)
        sw r0, 0x18(v0)
        sw r0, 0x1c(v0)
        lw t8, 0x20(sp)
        beqz t8, falcon_state_store_previous_action
        lw t0, 0x18(sp)
        sw t0, 0x0(v0)
        addiu t8, r0, 0x3
        sw t8, 0x4(v0)
        sw t2, 0x1c(v0)
    falcon_state_store_previous_action:
        lw t5, 0x2c(sp)
        lw t8, 0xc(v0)
        sw t8, 0x44(t5)
        lw t8, 0x18(v0)
        sw t8, 0x48(t5)
        lw t8, 0x8(v0)
        sw t8, 0x4c(t5)
        lw t8, 0x4(v0)
        sw t8, 0x50(t5)
        addiu v0, r0, 0x1
        b falcon_state_set_state_return
        nop
    falcon_state_mark_action_unchanged:
        lw t7, 0x28(t5)
        ori t7, t7, 0x1
        sw t7, 0x28(t5)
        b falcon_state_set_state_failure
        nop
    falcon_state_lookup_secondary_state_group:
        sll t3, t2, 0x2
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_offset_then_reference) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_target_y_reference) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.K76FalconPrivateFields.contact_y_adjust_active) & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lui t8, (K76RecoveredState.env_moveset >> 16)
        ori t8, t8, (K76RecoveredState.env_moveset & 0xFFFF)
        addu t8, t8, t3
        sw r0, 0x0(t8)
        lw v0, 0x24(sp)
        sw r0, 0x0(v0)
        sw r0, 0x4(v0)
        sw r0, 0x8(v0)
        sw r0, 0xc(v0)
        sw r0, 0x10(v0)
        sw r0, 0x14(v0)
        sw r0, 0x18(v0)
        sw r0, 0x1c(v0)
    falcon_state_set_state_failure:
        or v0, r0, r0
    falcon_state_set_state_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x40
    if pc() - set_private_action_state_ != 0x2E8 {
        error "set_private_action_state_ recovered size changed"
    }

    // Set private action state to the original reset value.
    reset_private_action_state_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        addiu a1, r0, 0x10
        jal set_private_action_state_
        or a2, r0, r0
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - reset_private_action_state_ != 0x20 {
        error "reset_private_action_state_ recovered size changed"
    }

    // Select vanilla or the Remix extended action entry using the existing per-port flag.
