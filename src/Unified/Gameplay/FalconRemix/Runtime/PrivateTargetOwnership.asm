    // @ Arguments: a0 = private action record. @ Returns: v0 = 1 if accepted.
    // Validate GObj, fighter and port; save fighter+0x7E8 once, then install the
    // historical marker 0x44790000. The 0x400 record flag tracks the saved value.
    validate_private_owner_:
        beqz a0, falcon_owner_owner_validation_failed
        nop
        lw t1, 0x0(a0)
        beqz t1, falcon_owner_owner_validation_failed
        nop
        lw t2, 0x84(t1)
        beqz t2, falcon_owner_owner_validation_failed
        nop
        lw t3, 0x1c(a0)
        sltiu at, t3, 0x5
        beqz at, falcon_owner_owner_validation_failed
        sll t3, t3, 0x2
        lw t0, 0x14(a0)
        andi at, t0, 0x400
        bnez at, falcon_owner_lookup_private_owner_table
        nop
        lui t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.saved_fighter_field_7e8) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.K76FalconPrivateFields.saved_fighter_field_7e8) & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x7e8(t2)
        sw t5, 0x0(t4)
        ori t0, t0, 0x400
        sw t0, 0x14(a0)
    falcon_owner_lookup_private_owner_table:
        lui t6, ((K76FalconPrivateStorage.K76FalconPrivateFields.saved_field_owner) >> 16)
        ori t6, t6, ((K76FalconPrivateStorage.K76FalconPrivateFields.saved_field_owner) & 0xFFFF)
        addu t6, t6, t3
        sw t2, 0x0(t6)
        lui t6, 0x4479
        ori t6, t6, 0x0
        sw t6, 0x7e8(t2)
        addiu v0, r0, 0x1
        jr ra
        nop
    falcon_owner_owner_validation_failed:
        or v0, r0, r0
        jr ra
        nop
    if pc() - validate_private_owner_ != 0x90 {
        error "validate_private_owner_ recovered size changed"
    }

    // Validate the fighter referenced by the existing private state.
    resolve_private_fighter_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        beqz a0, falcon_owner_fighter_unresolved
        nop
        lw t0, 0x14(a0)
        andi at, t0, 0x400
        beqz at, falcon_owner_fighter_resolved
        nop
        lw t1, 0x1c(a0)
        sltiu at, t1, 0x5
        beqz at, falcon_owner_clear_fighter_flag
        sll t1, t1, 0x2
        lui t2, ((K76FalconPrivateStorage.K76FalconPrivateFields.saved_fighter_field_7e8) >> 16)
        ori t2, t2, ((K76FalconPrivateStorage.K76FalconPrivateFields.saved_fighter_field_7e8) & 0xFFFF)
        addu t2, t2, t1
        sw t2, 0x1c(sp)
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.saved_field_owner) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.saved_field_owner) & 0xFFFF)
        addu t3, t3, t1
        sw t3, 0x20(sp)
        lw a0, 0x0(t3)
        beqz a0, falcon_owner_clear_missing_fighter_record
        nop
        jal validate_fighter_object_
        nop
        beqz v0, falcon_owner_clear_missing_fighter_record
        nop
        lw t2, 0x1c(sp)
        lw t3, 0x20(sp)
        lw t4, 0x0(t2)
        lw t5, 0x0(t3)
        sw t4, 0x7e8(t5)
    falcon_owner_clear_missing_fighter_record:
        lw t2, 0x1c(sp)
        lw t3, 0x20(sp)
        sw r0, 0x0(t2)
        sw r0, 0x0(t3)
    falcon_owner_clear_fighter_flag:
        lw t6, 0x18(sp)
        lw t0, 0x14(t6)
        addiu at, r0, -0x401
        and t0, t0, at
        sw t0, 0x14(t6)
    falcon_owner_fighter_resolved:
        addiu v0, r0, 0x1
        b falcon_owner_fighter_return
        nop
    falcon_owner_fighter_unresolved:
        or v0, r0, r0
    falcon_owner_fighter_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - resolve_private_fighter_ != 0xC4 {
        error "resolve_private_fighter_ recovered size changed"
    }

    // Resolve and validate the existing private target object.
    resolve_private_target_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        beqz a0, falcon_owner_target_unresolved
        nop
        lw a0, 0xc(a0)
        beqz a0, falcon_owner_target_unresolved
        sw a0, 0x1c(sp)
        jal validate_fighter_object_
        nop
        beqz v0, falcon_owner_target_unresolved
        nop
        lw t0, 0x1c(sp)
        addiu t1, r0, 0x3
        sb t1, 0x5af(t0)
        sb t1, 0x5b7(t0)
        sb t1, 0x5bb(t0)
        lw t2, 0x18(sp)
        lw t3, 0x14(t2)
        ori t3, t3, 0x100
        sw t3, 0x14(t2)
        addiu v0, r0, 0x1
        b falcon_owner_target_return
        nop
    falcon_owner_target_unresolved:
        or v0, r0, r0
    falcon_owner_target_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - resolve_private_target_ != 0x70 {
        error "resolve_private_target_ recovered size changed"
    }

    // Resolve and validate the existing private contact object.
    resolve_private_contact_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        beqz a0, falcon_owner_contact_unresolved
        nop
        lw t0, 0x14(a0)
        andi at, t0, 0x100
        beqz at, falcon_owner_contact_resolved
        nop
        lw a0, 0xc(a0)
        beqz a0, falcon_owner_clear_contact_flag
        sw a0, 0x1c(sp)
        jal validate_fighter_object_
        nop
        beqz v0, falcon_owner_clear_contact_flag
        nop
        lw t0, 0x1c(sp)
        addiu t1, r0, 0x1
        sb t1, 0x5af(t0)
        sb t1, 0x5b7(t0)
        sb t1, 0x5bb(t0)
    falcon_owner_clear_contact_flag:
        lw t2, 0x18(sp)
        lw t3, 0x14(t2)
        addiu t4, r0, -0x101
        and t3, t3, t4
        sw t3, 0x14(t2)
        addiu v0, r0, 0x1
        b falcon_owner_contact_return
        nop
    falcon_owner_contact_resolved:
        addiu v0, r0, 0x1
        b falcon_owner_contact_return
        nop
    falcon_owner_contact_unresolved:
        or v0, r0, r0
    falcon_owner_contact_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - resolve_private_contact_ != 0x90 {
        error "resolve_private_contact_ recovered size changed"
    }

    // Existing action eligibility test for contact targets.
    check_contact_action_:
        lw t0, 0x24(a0)
        sltiu at, t0, 0xa
        bnez at, falcon_owner_reject_action_below_ten
        nop
        sltiu t1, t0, 0xa7
        bnez t1, falcon_owner_check_character_entry_actions
        sltiu t1, t0, 0xbd
        bnez t1, falcon_owner_reject_action_a7_to_bc
        nop
    falcon_owner_check_character_entry_actions:
        lw t2, 0x8(a0)
        sltiu at, t2, 0x61
        beqz at, falcon_owner_reject_entry_action
        sll t2, t2, 0x3
        lui t3, (Character.entry_action.table >> 16)
        ori t3, t3, (Character.entry_action.table & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        beq t0, t4, falcon_owner_reject_entry_action
        lw t4, 0x4(t3)
        beq t0, t4, falcon_owner_reject_entry_action
        nop
        lbu t1, 0x193(a0)
        andi t1, t1, 0x20
        bnez t1, falcon_owner_reject_status_flag
        nop
        addiu v0, r0, 0x1
        or v1, r0, r0
        jr ra
        nop
    falcon_owner_reject_action_below_ten:
        addiu v1, r0, 0x15
        b falcon_owner_return_ineligible
        nop
    falcon_owner_reject_entry_action:
        addiu v1, r0, 0x16
        b falcon_owner_return_ineligible
        nop
    falcon_owner_reject_action_a7_to_bc:
        addiu v1, r0, 0x17
        b falcon_owner_return_ineligible
        nop
    falcon_owner_reject_status_flag:
        addiu v1, r0, 0x18
    falcon_owner_return_ineligible:
        or v0, r0, r0
        jr ra
        nop
    if pc() - check_contact_action_ != 0xA8 {
        error "check_contact_action_ recovered size changed"
    }

    // Interrupt callback referenced by the final extended action row.
