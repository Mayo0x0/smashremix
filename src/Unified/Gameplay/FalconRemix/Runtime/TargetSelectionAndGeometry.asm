    select_contact_target_:
        addiu sp, sp, -0x60
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw r0, 0x20(sp)
        lui t0, 0x7f7f
        ori t0, t0, 0xffff
        sw t0, 0x24(sp)
        sw r0, 0x28(sp)
        sw r0, 0x30(sp)
        beqz a0, select_contact_return_false
        nop
        beqz a1, select_contact_return_false
        nop
        lw t0, 0x84(a0)
        beqz t0, select_contact_return_false
        sw t0, 0x2c(sp)
        lw t1, 0x0(a1)
        bne t1, a0, select_contact_return_false
        lw t1, 0x4(a1)
        addiu at, r0, 0x2
        bne t1, at, select_contact_return_false
        lw t1, 0x18(a1)
        bnez t1, select_contact_return_false
        lw t1, 0xc(a1)
        bnez t1, select_contact_return_false
        nop
    select_contact_scan_port:
        lw a0, 0x30(sp)
        jal Character.port_to_struct_
        nop
        beqz v0, select_contact_next_port
        sw v0, 0x34(sp)
        lw t0, 0x2c(sp)
        beq v0, t0, select_contact_next_port
        nop
        lw t1, 0x24(v0)
        sltiu at, t1, 0x98
        bnez at, select_contact_next_port
        sltiu at, t1, 0x9c
        beqz at, select_contact_next_port
        nop
        or a0, v0, r0
        jal validate_fighter_object_
        nop
        beqz v0, select_contact_next_port
        lw t0, 0x34(sp)
        lw t1, 0x4(t0)
        bne v1, t1, select_contact_next_port
        nop
        lw a0, 0x34(sp)
        jal check_contact_action_
        nop
        beqz v0, select_contact_next_port
        nop
        lui t0, ((Global.match_info) >> 16)
        ori t0, t0, (Global.match_info & 0xFFFF)
        lw t0, 0x0(t0)
        beqz t0, select_contact_next_port
        nop
        lbu t1, 0x2(t0)
        beqz t1, select_contact_read_position_pointers
        lbu t1, 0x9(t0)
        bnez t1, select_contact_read_position_pointers
        nop
        lw t2, 0x2c(sp)
        lw t3, 0x34(sp)
        lbu t4, 0xc(t2)
        lbu t5, 0xc(t3)
        beq t4, t5, select_contact_next_port
        nop
    select_contact_read_position_pointers:
        lw t2, 0x2c(sp)
        lw t3, 0x34(sp)
        lw t4, 0x78(t2)
        beqz t4, select_contact_next_port
        lw t5, 0x78(t3)
        beqz t5, select_contact_next_port
        nop
        lwc1 f0, 0x0(t4)
        lwc1 f2, 0x0(t5)
        sub.s f4, f2, f0
        lw t6, 0x1c(sp)
        lw t7, 0x10(t6)
        bgtz t7, select_contact_check_forward_delta
        nop
        bltz t7, select_contact_negate_horizontal_delta
        nop
        b select_contact_next_port
        nop
    select_contact_negate_horizontal_delta:
        neg.s f4, f4
    select_contact_check_forward_delta:
        mtc1 r0, f6
        c.le.s f4, f6
        nop
        bc1t select_contact_next_port
        nop
        lui t8, 0x435c
        ori t8, t8, 0x0
        mtc1 t8, f6
        c.le.s f4, f6
        nop
        bc1f select_contact_next_port
        nop
        lwc1 f8, 0x4(t4)
        lwc1 f10, 0x4(t5)
        sub.s f8, f10, f8
        abs.s f8, f8
        lui t8, 0x4396
        ori t8, t8, 0x0
        mtc1 t8, f6
        c.le.s f8, f6
        nop
        bc1f select_contact_next_port
        nop
        lw t8, 0x24(sp)
        mtc1 t8, f6
        c.lt.s f4, f6
        nop
        bc1f select_contact_next_port
        nop
        swc1 f4, 0x24(sp)
        lw t9, 0x34(sp)
        sw t9, 0x20(sp)
        lw t9, 0x30(sp)
        sw t9, 0x28(sp)
    select_contact_next_port:
        lw t0, 0x30(sp)
        addiu t0, t0, 0x1
        sw t0, 0x30(sp)
        sltiu at, t0, 0x4
        bnez at, select_contact_scan_port
        nop
        lw t9, 0x20(sp)
        beqz t9, select_contact_return_false
        lw t5, 0x1c(sp)
        sw t9, 0xc(t5)
        addiu t6, r0, 0x1
        sw t6, 0x18(t5)
        lw t6, 0x14(t5)
        ori t6, t6, 0x80
        sw t6, 0x14(t5)
        lw t0, 0x2c(sp)
        lbu t3, 0xd(t0)
        lw t7, 0x28(sp)
        sll t4, t3, 0x5
        lui t6, ((K76FalconPrivateStorage.legacy_owner_record_base) >> 16)
        ori t6, t6, ((K76FalconPrivateStorage.legacy_owner_record_base) & 0xFFFF)
        addu t6, t6, t4
        sw t9, 0x8(t6)
        sw t7, 0xc(t6)
        lw t8, 0x4(t9)
        beqz t8, select_contact_set_no_target_action
        sw t8, 0x830(t0)
        lw a0, 0x18(sp)
        or a1, t5, r0
        jal apply_target_action_
        nop
        beqz v0, select_contact_set_no_target_action
        nop
        lw t5, 0x1c(sp)
        lw t9, 0xc(t5)
        beqz t9, select_contact_set_no_target_action
        nop
        lw a0, 0x4(t9)
        beqz a0, select_contact_set_no_target_action
        lw a1, 0x18(sp)
        jal apply_native_contact_
        nop
        lw t0, 0x2c(sp)
        lbu t3, 0xd(t0)
        sll t4, t3, 0x7
        lui t6, ((K76DraftDiagnostics.legacy_falcon_record_base) >> 16)
        ori t6, t6, ((K76DraftDiagnostics.legacy_falcon_record_base) & 0xFFFF)
        addu t6, t6, t4
        lw t7, 0x8(t6)
        addiu at, r0, 0x1
        bne t7, at, select_contact_set_no_target_action
        nop
        addiu v0, r0, 0x1
        b select_contact_restore_frame
        nop
    select_contact_set_no_target_action:
        lw a0, 0x18(sp)
        addiu a1, r0, 0x23
        jal set_private_action_state_
        addiu a2, r0, 0x1
        lw a0, 0x18(sp)
        ori a1, r0, 0xf1
        jal change_action_from_start_
        nop
        or v0, r0, r0
        b select_contact_restore_frame
        nop
        nop
    select_contact_return_false:
        or v0, r0, r0
    select_contact_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x60
    if pc() - select_contact_target_ != 0x308 {
        error "select_contact_target_ recovered size changed"
    }

    // Existing target distance and direction test.
    // @ Arguments: a0/a1 = fighter structs, a2 = private action record.
    // Save target-minus-owner X/Y deltas in the port bank. Return v0=1 only
    // if both position pointers and the port index are valid.
    check_target_distance_:
        beqz a0, target_distance_return_false
        nop
        beqz a1, target_distance_return_false
        nop
        beqz a2, target_distance_return_false
        nop
        lw t0, 0x78(a0)
        beqz t0, target_distance_return_false
        lw t1, 0x78(a1)
        beqz t1, target_distance_return_false
        lw t2, 0x1c(a2)
        sltiu at, t2, 0x5
        beqz at, target_distance_return_false
        sll t2, t2, 0x2
        lwc1 f0, 0x0(t1)
        lwc1 f2, 0x0(t0)
        sub.s f0, f0, f2
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_x) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_x) & 0xFFFF)
        addu t3, t3, t2
        swc1 f0, 0x0(t3)
        lwc1 f0, 0x4(t1)
        lwc1 f2, 0x4(t0)
        sub.s f0, f0, f2
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_y) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_y) & 0xFFFF)
        addu t3, t3, t2
        swc1 f0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_valid) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_valid) & 0xFFFF)
        addu t3, t3, t2
        addiu t4, r0, 0x1
        sw t4, 0x0(t3)
        jr ra
        addiu v0, r0, 0x1
    target_distance_return_false:
        jr ra
        or v0, r0, r0
    if pc() - check_target_distance_ != 0x94 {
        error "check_target_distance_ recovered size changed"
    }

    // Existing target geometry test used by the air update.
    // @ Arguments: same as check_target_distance_. Return v0=1 if current
    // relative X/Y remains within 160/120 units of the recorded deltas.
    check_target_contact_geometry_:
        beqz a0, target_contact_geometry_return_false
        nop
        beqz a1, target_contact_geometry_return_false
        nop
        beqz a2, target_contact_geometry_return_false
        nop
        lw t0, 0x78(a0)
        beqz t0, target_contact_geometry_return_false
        lw t1, 0x78(a1)
        beqz t1, target_contact_geometry_return_false
        lw t2, 0x1c(a2)
        sltiu at, t2, 0x5
        beqz at, target_contact_geometry_return_false
        sll t2, t2, 0x2
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_valid) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_valid) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        beqz t4, target_contact_geometry_return_false
        nop
        lwc1 f0, 0x0(t1)
        lwc1 f2, 0x0(t0)
        sub.s f0, f0, f2
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_x) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_x) & 0xFFFF)
        addu t3, t3, t2
        lwc1 f2, 0x0(t3)
        sub.s f0, f0, f2
        abs.s f0, f0
        lui t3, 0x4320
        ori t3, t3, 0x0
        mtc1 t3, f2
        c.le.s f0, f2
        nop
        bc1f target_contact_geometry_return_false
        nop
        lwc1 f0, 0x4(t1)
        lwc1 f2, 0x4(t0)
        sub.s f0, f0, f2
        lui t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_y) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.K76FalconPrivateFields.target_delta_y) & 0xFFFF)
        addu t3, t3, t2
        lwc1 f2, 0x0(t3)
        sub.s f0, f0, f2
        abs.s f0, f0
        lui t3, 0x42f0
        ori t3, t3, 0x0
        mtc1 t3, f2
        c.le.s f0, f2
        nop
        bc1f target_contact_geometry_return_false
        nop
        jr ra
        addiu v0, r0, 0x1
    target_contact_geometry_return_false:
        jr ra
        or v0, r0, r0
    if pc() - check_target_contact_geometry_ != 0xE0 {
        error "check_target_contact_geometry_ recovered size changed"
    }

    // Existing target selection and geometry helper.
    find_target_for_contact_:
        addiu sp, sp, -0x60
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        or v0, r0, r0
        beqz a0, find_contact_restore_frame
        nop
        beqz a1, find_contact_restore_frame
        nop
        lw t0, 0x84(a0)
        beqz t0, find_contact_restore_frame
        sw t0, 0x20(sp)
        lw t1, 0x0(a1)
        bne t1, a0, find_contact_restore_frame
        lw t2, 0xc(a1)
        beqz t2, find_contact_restore_frame
        sw t2, 0x24(sp)
        lw t3, 0x78(t2)
        beqz t3, find_contact_restore_frame
        sw t3, 0x28(sp)
        sw r0, 0x2c(sp)
    find_contact_scan_port:
        lw a0, 0x2c(sp)
        jal Character.port_to_struct_
        nop
        beqz v0, find_contact_next_port
        sw v0, 0x30(sp)
        lw t0, 0x20(sp)
        beq v0, t0, find_contact_next_port
        lw t1, 0x24(sp)
        beq v0, t1, find_contact_next_port
        nop
        lw t2, 0x4(v0)
        beqz t2, find_contact_next_port
        nop
        lw t3, 0x84(t2)
        bne t3, v0, find_contact_next_port
        nop
        lw t4, 0x78(v0)
        beqz t4, find_contact_next_port
        lw t5, 0x28(sp)
        lwc1 f0, 0x0(t4)
        lwc1 f2, 0x0(t5)
        sub.s f4, f0, f2
        abs.s f4, f4
        lui t6, 0x43b4
        ori t6, t6, 0x0
        mtc1 t6, f6
        c.le.s f4, f6
        nop
        bc1f find_contact_next_port
        nop
        lwc1 f0, 0x4(t4)
        lwc1 f2, 0x4(t5)
        sub.s f4, f0, f2
        abs.s f4, f4
        lui t6, 0x4370
        ori t6, t6, 0x0
        mtc1 t6, f6
        c.le.s f4, f6
        nop
        bc1f find_contact_next_port
        nop
        lw t7, 0x30(sp)
        addiu t7, t7, 0x294
        addiu t8, r0, 0x4
    find_contact_scan_hitboxes:
        lw t9, 0x0(t7)
        bnez t9, find_contact_return_true
        addiu t7, t7, 0xc4
        addiu t8, t8, -0x1
        bnez t8, find_contact_scan_hitboxes
        nop
    find_contact_next_port:
        lw t0, 0x2c(sp)
        addiu t0, t0, 0x1
        sltiu at, t0, 0x4
        bnez at, find_contact_scan_port
        sw t0, 0x2c(sp)
        b find_contact_restore_frame
        or v0, r0, r0
    find_contact_return_true:
        addiu v0, r0, 0x1
    find_contact_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x60
    if pc() - find_target_for_contact_ != 0x148 {
        error "find_target_for_contact_ recovered size changed"
    }

    // Walk the live fighter object list using the original scan limit.
    scan_live_fighter_objects_:
        or v0, r0, r0
        lui t0, 0x8004
        ori t0, t0, 0x66fc
        lw t0, 0x0(t0)
        addiu t4, r0, 0x10
    scan_live_fighter_check_object:
        beqz t0, scan_live_fighter_return
        nop
        beq t0, a0, scan_live_fighter_next_object
        nop
        lw t1, 0x84(t0)
        beqz t1, scan_live_fighter_next_object
        nop
        beq t1, a1, scan_live_fighter_next_object
        nop
        addiu v0, r0, 0x1
        b scan_live_fighter_return
        nop
    scan_live_fighter_next_object:
        lw t0, 0x4(t0)
        addiu t4, t4, -0x1
        bnez t4, scan_live_fighter_check_object
        nop
    scan_live_fighter_return:
        jr ra
        nop
    if pc() - scan_live_fighter_objects_ != 0x5C {
        error "scan_live_fighter_objects_ recovered size changed"
    }

    // Validate candidate fighter object and fighter-structure ownership.
    validate_fighter_object_:
        or v0, r0, r0
        or v1, r0, r0
        lui t0, 0x8000
        sltu at, a0, t0
        bnez at, validate_fighter_return
        lui t0, 0x8080
        sltu at, a0, t0
        beqz at, validate_fighter_return
        andi t0, a0, 0x3
        bnez t0, validate_fighter_return
        nop
        lui t0, 0x8004
        ori t0, t0, 0x66fc
        lw t0, 0x0(t0)
        addiu t4, r0, 0x10
    validate_fighter_scan_live_object:
        beqz t0, validate_fighter_return
        nop
        lui t2, 0x8000
        sltu at, t0, t2
        bnez at, validate_fighter_return
        lui t2, 0x8080
        sltu at, t0, t2
        beqz at, validate_fighter_return
        andi t2, t0, 0x3
        bnez t2, validate_fighter_return
        nop
        lw t1, 0x84(t0)
        beq t1, a0, validate_fighter_return_valid_object
        nop
        lw t0, 0x4(t0)
        addiu t4, t4, -0x1
        bnez t4, validate_fighter_scan_live_object
        nop
        b validate_fighter_return
        nop
    validate_fighter_return_valid_object:
        addiu v0, r0, 0x1
        or v1, t0, r0
    validate_fighter_return:
        jr ra
        nop
    if pc() - validate_fighter_object_ != 0x9C {
        error "validate_fighter_object_ recovered size changed"
    }

    // Existing target position/contact geometry routine.
    resolve_target_geometry_:
        addiu sp, sp, -0x70
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        beqz a0, resolve_geometry_restore_frame
        nop
        beqz a1, resolve_geometry_restore_frame
        nop
        lw t0, 0x84(a0)
        beqz t0, resolve_geometry_restore_frame
        sw t0, 0x20(sp)
        lw t1, 0x0(a1)
        bne t1, a0, resolve_geometry_restore_frame
        lw t1, 0x4(a1)
        addiu at, r0, 0x5
        bne t1, at, resolve_geometry_restore_frame
        lw t2, 0xc(a1)
        beqz t2, resolve_geometry_restore_frame
        sw t2, 0x24(sp)
        sw r0, 0x28(sp)
    resolve_geometry_scan_port:
        lw a0, 0x28(sp)
        jal Character.port_to_struct_
        nop
        beqz v0, resolve_geometry_next_port
        sw v0, 0x2c(sp)
        lw t0, 0x20(sp)
        beq v0, t0, resolve_geometry_next_port
        lw t1, 0x24(sp)
        beq v0, t1, resolve_geometry_next_port
        nop
        lw t2, 0x4(v0)
        beqz t2, resolve_geometry_next_port
        sw t2, 0x30(sp)
        lw t3, 0x84(t2)
        bne t3, v0, resolve_geometry_next_port
        nop
        lw t4, 0x20(sp)
        addiu t4, t4, 0x294
        sw t4, 0x34(sp)
        sw r0, 0x38(sp)
    resolve_geometry_scan_active_hitbox:
        lw t4, 0x34(sp)
        lw t5, 0x0(t4)
        beqz t5, resolve_geometry_next_hitbox
        lw t5, 0x4(t4)
        bnez t5, resolve_geometry_next_hitbox
        lw t5, 0xc(t4)
        addiu at, r0, 0x14
        bne t5, at, resolve_geometry_next_hitbox
        lw t5, 0x10(t4)
        addiu at, r0, 0x1
        bne t5, at, resolve_geometry_next_hitbox
        nop
        addiu t6, t4, 0x5c
        sw r0, 0x3c(sp)
        sw r0, 0x40(sp)
    resolve_geometry_scan_hitbox_target_slots:
        lw t7, 0x0(t6)
        lw t8, 0x30(sp)
        beq t7, t8, resolve_geometry_mark_matching_target
        nop
        bnez t7, resolve_geometry_next_target_slot
        lw t9, 0x3c(sp)
        bnez t9, resolve_geometry_next_target_slot
        nop
        sw t6, 0x3c(sp)
    resolve_geometry_next_target_slot:
        lw t9, 0x40(sp)
        addiu t9, t9, 0x1
        sw t9, 0x40(sp)
        sltiu at, t9, 0x4
        bnez at, resolve_geometry_scan_hitbox_target_slots
        addiu t6, t6, 0x8
        lw t6, 0x3c(sp)
        beqz t6, resolve_geometry_next_hitbox
        lw t8, 0x30(sp)
        sw t8, 0x0(t6)
        lui t9, 0x8e00
        ori t9, t9, 0x0
        sw t9, 0x4(t6)
        b resolve_geometry_next_hitbox
        nop
    resolve_geometry_mark_matching_target:
        lw t9, 0x4(t6)
        lui at, 0x8000
        or t9, t9, at
        sw t9, 0x4(t6)
    resolve_geometry_next_hitbox:
        lw t4, 0x34(sp)
        addiu t4, t4, 0xc4
        sw t4, 0x34(sp)
        lw t5, 0x38(sp)
        addiu t5, t5, 0x1
        sw t5, 0x38(sp)
        sltiu at, t5, 0x4
        bnez at, resolve_geometry_scan_active_hitbox
        nop
    resolve_geometry_next_port:
        lw t0, 0x28(sp)
        addiu t0, t0, 0x1
        sw t0, 0x28(sp)
        sltiu at, t0, 0x4
        bnez at, resolve_geometry_scan_port
        nop
    resolve_geometry_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x70
    if pc() - resolve_target_geometry_ != 0x194 {
        error "resolve_target_geometry_ recovered size changed"
    }

    // Validate the current private state owner before using its fighter record.
