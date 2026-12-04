scope K76PrivateFighterHistory {
    p6_fighter_constructor_path_:
        lui s7, (P6_STATE_RECORD >> 16)
        ori s7, s7, (P6_STATE_RECORD & 0xFFFF)
        nop
        sw r0, 0x14(s7)
        lui t0, 0x800a
        lw t1, 0x4df4(t0)
        sw t1, 0x30(s7)
        beqz t1, private_history_constructor_clear_invalid_owner
        nop
        lw s6, 0x84(t1)
        beqz s6, private_history_constructor_clear_invalid_owner
        nop
        nop
        nop
        nop
        nop
        nop
        lui t0, 0x8011
        ori t0, t0, 0x6dd0
        addiu t1, sp, 0x20
        addiu t2, r0, 0x10
    private_history_copy_fighter_constructor_words:
        lw t3, 0x0(t0)
        sw t3, 0x0(t1)
        addiu t0, t0, 0x4
        addiu t1, t1, 0x4
        addiu t2, t2, -0x1
        bnez t2, private_history_copy_fighter_constructor_words
        nop
        jal p5_random_picker_legacy_
        nop
        sw v0, 0x4(s7)
        lw t4, 0x30(s7)
        lw t4, 0x74(t4)
        beqz t4, private_history_constructor_clear_invalid_owner
        nop
        lw t3, 0x1c(t4)
        sw t3, 0x24(sp)
        lw t3, 0x20(t4)
        sw t3, 0x28(sp)
        lw t3, 0x24(t4)
        sw t3, 0x2c(sp)
        addiu t3, r0, 0x1
        sw t3, 0x30(sp)
        lw t3, 0x20(s6)
        sw t3, 0x28(s7)
        lbu t3, 0xc(s6)
        sb t3, 0x34(sp)
        addiu t3, r0, 0x5
        sb t3, 0x35(sp)
        lbu t3, 0xe(s6)
        sb t3, 0x36(sp)
        lbu t3, 0x10(s6)
        sb t3, 0x37(sp)
        sb r0, 0x38(sp)
        lbu t3, 0x12(s6)
        sb t3, 0x39(sp)
        jal BRP5P6DefaultCPULevel.br_default_cpu_level_
        addiu t3, r0, 0x1
        sb v0, 0x3a(sp)
        sw v0, 0x8(s7)
        sb t3, 0x3b(sp)
        addiu t3, r0, 0xc0
        sb t3, 0x3f(sp)
        sw r0, 0x44(sp)
        lw t3, 0x20(s6)
        sw t3, 0x48(sp)
        lw t3, 0x1b0(s6)
        sw t3, 0x4c(sp)
        sw t3, 0x34(s7)
        nop
        nop
        lw a0, 0x20(sp)
        jal private_character_resource_bridge_
        nop
        sw v0, 0x58(sp)
        addiu a0, sp, 0x20
        jal Global.native.make_fighter_
        nop
        beqz v0, private_history_constructor_clear_failed_create
        nop
        sw v0, 0x20(s7)
        nop
        nop
        lw t0, 0x84(v0)
        beqz t0, private_history_constructor_clear_missing_record
        addiu t9, r0, 0x1
        sw t0, 0x24(s7)
        nop
        nop
        j private_spawn_and_stockhead_bridge_
        sw t9, 0x14(s7)
    private_history_constructor_clear_invalid_owner:
        nop
        sw r0, 0x14(s7)
        b private_history_constructor_restore_registers
        nop
    private_history_constructor_clear_failed_create:
        nop
        sw r0, 0x14(s7)
        b private_history_constructor_restore_registers
        nop
    private_history_constructor_clear_missing_record:
        nop
        sw r0, 0x14(s7)
    private_history_constructor_restore_registers:
        lw s6, 0xa8(sp)
        lw s7, 0xac(sp)
        addiu sp, sp, 0xb0
        j Global.native_entry.fighter.private_constructor_resume
    if pc() - p6_fighter_constructor_path_ != 0x1A4 {
        error "p6_fighter_constructor_path_ recovered size changed"
    }

    // Private-port timer/address adapters for the native input update and state-change callsites.
    private_input_timer_lookup_:
        lbu t1, 0xd(a0)
        sltiu at, t1, 0x4
        bnez at, private_history_franklin_timer_native_path
        addiu t0, t1, -0x4
        sll t0, t0, 0x2
        lui at, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        addiu at, at, ((K76PrivateFighterHistory.legacy_private_hud_record) & 0xFFFF)
        addu t0, at, t0
        j private_bridge_franklin_initialize_timer
        nop
    private_history_franklin_timer_native_path:
        lui t0, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori t0, t0, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.pickup_franklin_badge.franklin_pickup_read_native_badge
        nop
    private_input_state_change:
        lbu t1, 0xd(a0)
        sltiu at, t1, 0x4
        bnez at, private_history_franklin_state_native_path
        addiu t0, t1, -0x4
        sll t0, t0, 0x2
        lui at, (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16)
        addiu at, at, ((K76PrivateFighterHistory.legacy_private_hud_record) & 0xFFFF)
        addu t0, at, t0
        j private_bridge_franklin_second_timer_init
        nop
    private_history_franklin_state_native_path:
        lui t0, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori t0, t0, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.pickup_franklin_badge.franklin_pickup_read_native_badge
        nop
    if pc() - p6_fighter_constructor_path_ != 0x214 {
        error "private_input_timer_lookup_ recovered size changed"
    }

    // Extended controller pointer lookup with existing five-entry bound and native fallback.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    private_controller_pointer_lookup_:
        sltiu t6, t7, 0x5
        beqz t6, private_history_hitbox_angle_native_path
        nop
        lui t6, (Knockback.state_table >> 16)
        ori t6, t6, (Knockback.state_table & 0xFFFF)
        sll t7, t7, 0x2
        addu t6, t6, t7
        lw t6, 0x0(t6)
        legacy_controller_knockback_resume: // original emitted word; overlapping legacy references preserved
        j Knockback.get_angle_hitbox_.knockback_check_random_state_t6
        nop
    private_history_hitbox_angle_native_path:
        j Knockback.get_angle_hitbox_._original
        nop
    private_controller_pointer_second:
        sltiu t2, t3, 0x5
        beqz t2, private_history_throw_angle_native_path
        nop
        lui t2, (Knockback.state_table >> 16)
        ori t2, t2, (Knockback.state_table & 0xFFFF)
        sll t3, t3, 0x2
        addu t2, t2, t3
        lw t2, 0x0(t2)
        j Knockback.get_angle_throw_.knockback_check_random_state_t2
        nop
    private_history_throw_angle_native_path:
        j Knockback.get_angle_throw_._original
        nop
    if pc() - private_controller_pointer_lookup_ != 0x60 {
        error "private_controller_pointer_lookup_ recovered size changed"
    }

    // Private HUD constructor dispatch and original native continuations.
    private_hud_constructor_dispatch_:
        sltiu at, t7, 0x5
        beqz at, private_history_hud_constructor_native_first
        nop
        j K76NativeMatchHistory.private_hud_lookup_match_record
        nop
        nop
    private_history_hud_constructor_native_first:
        j Global.native_entry.hud.first_constructor_resume
        nop
        nop
        nop
        nop
        nop
        sltiu at, t7, 0x5
        beqz at, private_history_hud_constructor_native_second
        nop
        j K76NativeMatchHistory.private_hud_lookup_match_record
        nop
        nop
    private_history_hud_constructor_native_second:
        j Global.native_entry.hud.second_constructor_resume
        nop
    if pc() - private_controller_pointer_lookup_ != 0xB0 {
        error "private_hud_constructor_dispatch_ recovered size changed"
    }

    // Choose native or private HUD callback based on logical player index.
    fill 0x10, 0
    legacy_hud_callback_context: // existing K76 zero-filled storage
    fill 0x20, 0
    OS.align(64) // preserve verified original alignment
    p5_p6_hud_callback_lookup_:
        sltiu at, t7, 0x5
        bnez at, private_history_hud_callback_private_first
        nop
        addiu at, t7, -0x5
        bnez at, private_history_hud_callback_native_first
        nop
        lui t9, ((K76PrivateFighterHistory.legacy_controller_knockback_resume) >> 16)
        ori t9, t9, ((K76PrivateFighterHistory.legacy_controller_knockback_resume) & 0xFFFF)
        jr ra
        nop
    private_history_hud_callback_private_first:
        j K76NativeMatchHistory.private_hud_lookup_match_record
        nop
        nop
        nop
    private_history_hud_callback_native_first:
        j Global.native_entry.hud.first_constructor_resume
        nop
    p5_p6_hud_callback_lookup_second:
        sltiu at, t7, 0x5
        bnez at, private_history_hud_callback_private_second
        nop
        addiu at, t7, -0x5
        bnez at, private_history_hud_callback_native_second
        nop
        lui t9, ((K76PrivateFighterHistory.legacy_controller_knockback_resume) >> 16)
        ori t9, t9, ((K76PrivateFighterHistory.legacy_controller_knockback_resume) & 0xFFFF)
        jr ra
        nop
    private_history_hud_callback_private_second:
        j K76NativeMatchHistory.private_hud_lookup_match_record
        nop
        nop
        nop
    private_history_hud_callback_native_second:
        j Global.native_entry.hud.second_constructor_resume
        nop
    if pc() - p5_p6_hud_callback_lookup_ != 0x80 {
        error "p5_p6_hud_callback_lookup_ recovered size changed"
    }

    // Existing auxiliary object allocation and initialization; saves the handle in the private P6 record.
    create_p6_hud_auxiliary_object_:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw v0, 0x28(sp)
        beqz v0, private_history_auxiliary_object_return
        nop
        addiu a0, r0, 0x3f8
        or a1, r0, r0
        addiu a2, r0, 0xc
        lui a3, 0x8000
        jal Render.CREATE_OBJECT_
        nop
        sw v0, 0x24(sp)
        or a0, v0, r0
        lui a1, 0x8013
        lw a1, 0xd40(a1)
        jal Global.native_entry.hud.create_object_for_private_hud
        addiu a1, a1, 0x30
        or a0, v0, r0
        addiu a1, r0, 0x1c
        or a2, r0, r0
        jal Global.native.apply_render_routine_
        nop
        lw t0, 0x24(sp)
        lui t1, ((K76PrivateFighterHistory.legacy_hud_callback_context) >> 16)
        ori t1, t1, ((K76PrivateFighterHistory.legacy_hud_callback_context) & 0xFFFF)
        sw t0, 0x18(t1)
        sb r0, 0x1c(t1)
    private_history_auxiliary_object_return:
        lw v0, 0x28(sp)
        lw ra, 0x2c(sp)
        addiu sp, sp, 0x30
        j private_bridge_constructor_resume_auxiliary_resource
        nop
    if pc() - p5_p6_hud_callback_lookup_ != 0x100 {
        error "create_p6_hud_auxiliary_object_ recovered size changed"
    }

    // Existing six-entry random history rejection and update logic.
}

scope K76P6RecentHistory {
    entries:
    fill 6, 0xFF
    reserved_and_index:
    db 0, 0
}

fill 0x8, 0 // existing zero padding between named owners
scope K76PrivateFighterHistory {
    p6_recent_random_history_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        lui t0, (K76P6RecentHistory.entries >> 16)
        ori t0, t0, (K76P6RecentHistory.entries & 0xFFFF)
        lbu t1, 0x7(t0)
        addiu t2, t1, -0x1
        bgez t2, private_history_history_duplicate_scan
        nop
        ori t2, r0, 0x5
    private_history_history_duplicate_scan:
        addu t3, t0, t2
        lbu t4, 0x0(t3)
        beq t4, a0, private_history_history_reject_candidate
        nop
        addu t3, t0, t1
        sb a0, 0x0(t3)
        ori t5, r0, 0x6
        or t6, r0, r0
    private_history_history_shift_loop:
        addiu t5, t5, -0x1
        bltz t5, private_history_history_after_shift
        nop
        addu t7, t0, t5
        lbu t7, 0x0(t7)
        bne t7, a0, private_history_history_shift_loop
        nop
        addiu t6, t6, 0x1
        b private_history_history_shift_loop
        nop
    private_history_history_after_shift:
        addiu t7, t6, -0x1
        blez t7, private_history_history_increment_count
        nop
        or a0, t6, r0
        jal Global.get_random_int_safe_
        nop
        bnez v0, private_history_history_reject_candidate
        nop
    private_history_history_increment_count:
        lui t0, (K76P6RecentHistory.entries >> 16)
        ori t0, t0, (K76P6RecentHistory.entries & 0xFFFF)
        lbu t1, 0x7(t0)
        addiu t1, t1, 0x1
        sltiu t2, t1, 0x6
        bnez t2, private_history_history_store_count
        nop
        or t1, r0, r0
    private_history_history_store_count:
        sb t1, 0x7(t0)
        ori v0, r0, 0x1
        b private_history_history_return
        nop
    private_history_history_reject_candidate:
        or v0, r0, r0
    private_history_history_return:
        lw ra, 0x14(sp)
        addiu sp, sp, 0x18
        jr ra
        nop
    if pc() - p6_recent_random_history_ != 0xD4 {
        error "p6_recent_random_history_ recovered size changed"
    }

    // Two native input-index continuation adapters, preserving the five-entry check.
}

fill 0x1C, 0 // existing zero padding between named owners
scope K76RecoveredState {
    size_multiplier:
    float32 1.0, 1.0, 1.0, 1.0, 1.0, 1.0

    size_base_multiplier:
    float32 1.0, 1.0, 1.0, 1.0, 1.0, 1.0

    size_css_state:
    fill 24, 0

    size_match_state:
    fill 24, 0

}

fill 0xA0, 0 // existing zero padding between named owners
