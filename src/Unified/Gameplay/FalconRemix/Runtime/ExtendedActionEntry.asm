    // @ Arguments: a0 = fighter GObj. Read the port Remix flag and signed stick
    // displacement. Dispatch to extended entry or tail-call the native entry.
    select_extended_entry_:
        lw t0, 0x84(a0)
        lbu t4, 0xd(t0)
        sll t4, t4, 0x2
        lui t3, (K76_FALCON_REMIX_MATCH_STATE >> 16)
        ori t3, t3, (K76_FALCON_REMIX_MATCH_STATE & 0xFFFF)
        addu t3, t3, t4
        lw t3, 0x0(t3)
        beqz t3, falcon_entry_dispatch_native_entry
        nop
        lb t1, 0x1c2(t0)
        bgez t1, falcon_entry_check_ground_action_range
        or t2, t1, r0
        subu t2, r0, t1
    falcon_entry_check_ground_action_range:
        slti at, t2, 0x28
        beqz at, falcon_entry_dispatch_extended_entry
        nop
        lbu t3, 0x23(t0)
        bnez t3, falcon_entry_dispatch_native_entry
        nop
        lw t3, 0x1b0(t0)
        beqz t3, falcon_entry_dispatch_native_entry
        nop
        lb t1, 0x8(t3)
        bgez t1, falcon_entry_check_air_action_range
        or t2, t1, r0
        subu t2, r0, t1
    falcon_entry_check_air_action_range:
        slti at, t2, 0x28
        bnez at, falcon_entry_dispatch_native_entry
        nop
    falcon_entry_dispatch_extended_entry:
        j extended_action_entry_
        nop
    falcon_entry_dispatch_native_entry:
        lui t9, 0x8015
        ori t9, t9, 0xfb5c
        jr t9
        nop
    if pc() - select_extended_entry_ != 0x8C {
        error "select_extended_entry_ recovered size changed"
    }

    // Existing extended action entry and private action initialization.
    // @ Arguments: a0 = fighter GObj. Resolve the private record, initialize
    // facing, phase and contact trace fields, then dispatch the existing action.
    // The trace uses 0x80-byte stride; the archived reservation is smaller than
    // five such records. Preserve and disclose that historical layout.
    extended_action_entry_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        jal read_action_owner_state_
        nop
        beqz v0, falcon_entry_extended_entry_return
        nop
        lw t0, 0x18(sp)
        lw t1, 0x84(t0)
        lb t2, 0x1c2(t1)
        bnez t2, falcon_entry_choose_facing_direction
        nop
        lbu t4, 0x23(t1)
        bnez t4, falcon_entry_choose_facing_direction
        nop
        lw t4, 0x1b0(t1)
        beqz t4, falcon_entry_choose_facing_direction
        nop
        lb t2, 0x8(t4)
    falcon_entry_choose_facing_direction:
        bgez t2, falcon_entry_store_facing_and_owner
        addiu t3, r0, 0x1
        addiu t3, r0, -0x1
    falcon_entry_store_facing_and_owner:
        sw t3, 0x44(t1)
        sw t0, 0x0(v0)
        ori t4, r0, 0x1
        sw t4, 0x4(v0)
        sw r0, 0x8(v0)
        sw r0, 0xc(v0)
        sw t3, 0x10(v0)
        sw r0, 0x14(v0)
        sw r0, 0x18(v0)
        lbu t4, 0xd(t1)
        sw t4, 0x1c(v0)
        sll t5, t4, 0x7
        lui t6, ((K76FalconPrivateStorage.K76FalconPrivateFields.raptor_contact_trace) >> 16)
        ori t6, t6, ((K76FalconPrivateStorage.K76FalconPrivateFields.raptor_contact_trace) & 0xFFFF)
        addu t6, t6, t5
        lw t7, 0x4(t6)
        addiu t7, t7, 0x1
        or t8, t6, r0
        addiu t9, r0, 0x20
    falcon_entry_clear_state_words_loop:
        sw r0, 0x0(t8)
        addiu t8, t8, 0x4
        addiu t9, t9, -0x1
        bnez t9, falcon_entry_clear_state_words_loop
        nop
        lui t8, 0x4632
        ori t8, t8, 0x4135
        sw t8, 0x0(t6)
        sw t7, 0x4(t6)
        addiu t8, r0, 0x1
        sw t8, 0x8(t6)
        sw t1, 0xc(t6)
        sw t0, 0x10(t6)
        sw t4, 0x14(t6)
        addiu t8, t1, 0x294
        sw t8, 0x18(t6)
        lw t0, 0x18(sp)
        lw t1, 0x84(t0)
        beqz t1, falcon_entry_fallback_action_ef
        nop
        lw t2, 0x24(t1)
        ori at, r0, 0x10
        bne t2, at, falcon_entry_fallback_action_ef
        nop
        ori t3, r0, 0x2
        sw t3, 0x4(v0)
        sw r0, 0x8(v0)
        lw t4, 0x14(v0)
        ori t4, t4, 0x800
        sw t4, 0x14(v0)
        or a0, t0, r0
        ori a1, r0, 0xf0
        jal change_air_action_
        nop
        lw a0, 0x18(sp)
        jal private_state_for_fighter_
        nop
        beqz v0, falcon_entry_extended_entry_return
        sw v0, 0x1c(sp)
        or a0, v0, r0
        jal validate_private_owner_
        nop
        lw a1, 0x1c(sp)
        jal select_contact_target_
        lw a0, 0x18(sp)
        b falcon_entry_extended_entry_return
        nop
    falcon_entry_fallback_action_ef:
        lw a0, 0x18(sp)
        ori a1, r0, 0xef
        jal change_action_from_start_
        nop
    falcon_entry_extended_entry_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - extended_action_entry_ != 0x17C {
        error "extended_action_entry_ recovered size changed"
    }

    // Change native action with zero start frame, then run the original initialization.
    change_action_from_start_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        or a2, r0, r0
        lui a3, 0x3f80
        jal Global.native.change_action_
        sw r0, 0x10(sp)
        jal Global.native_entry.fighter.common_post_action_setup
        lw a0, 0x18(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - change_action_from_start_ != 0x30 {
        error "change_action_from_start_ recovered size changed"
    }

    // Change native action with the current animation frame.
    change_action_keep_frame_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        lw a2, 0x78(a0)
        lui a3, 0x3f80
        jal Global.native.change_action_
        sw r0, 0x10(sp)
        jal Global.native_entry.fighter.common_post_action_setup
        lw a0, 0x18(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - change_action_keep_frame_ != 0x30 {
        error "change_action_keep_frame_ recovered size changed"
    }

    // Initialize a native grounded action with the original argument preservation.
    change_ground_action_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        or a2, r0, r0
        lui a3, 0x3f80
        jal Global.native.change_action_
        sw r0, 0x10(sp)
        lw t0, 0x18(sp)
        lw a0, 0x84(t0)
        beqz a0, falcon_entry_ground_call_native_update
        addiu a1, r0, 0x20
        lui a2, (find_contact_target_ >> 16)
        ori a2, a2, (find_contact_target_ & 0xFFFF)
        lui a3, (apply_native_contact_ >> 16)
        ori a3, a3, (apply_native_contact_ & 0xFFFF)
        jal Global.native_entry.falcon.ground_action_native_setup
        nop
    falcon_entry_ground_call_native_update:
        jal Global.native_entry.fighter.common_post_action_setup
        lw a0, 0x18(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - change_ground_action_ != 0x5C {
        error "change_ground_action_ recovered size changed"
    }

    // Initialize a native airborne action using the current animation frame.
    change_air_action_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        lw t0, 0x78(a0)
        sw t0, 0x20(sp)
        or a2, r0, r0
        lui a3, 0x3f80
        jal Global.native.change_action_
        sw r0, 0x10(sp)
        lw t0, 0x18(sp)
        lw a0, 0x84(t0)
        beqz a0, falcon_entry_air_call_native_update
        addiu a1, r0, 0x20
        lui a2, (find_contact_target_ >> 16)
        ori a2, a2, (find_contact_target_ & 0xFFFF)
        lui a3, (apply_native_contact_ >> 16)
        ori a3, a3, (apply_native_contact_ & 0xFFFF)
        jal Global.native_entry.falcon.ground_action_native_setup
        nop
    falcon_entry_air_call_native_update:
        jal Global.native_entry.fighter.common_post_action_setup
        lw a0, 0x18(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - change_air_action_ != 0x64 {
        error "change_air_action_ recovered size changed"
    }

    // Existing target action and contact transition helper.
