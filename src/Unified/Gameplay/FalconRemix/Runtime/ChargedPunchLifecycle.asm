    // @ Arguments: a0 = fighter GObj, a1 = native update callback.
    // Save both before calling native functions. The fighter struct is GObj+0x84.
    // The separate charge bank records initialization, phase, CPU limit and release count.
    // While charging, save the animation speed and hold it at zero. On release,
    // restore the saved speed and let the native callback continue.
    // The 0x60-byte frame holds callback, owner, port offsets and saved animation bits.
    charged_punch_update_:
        addiu sp, sp, -0x60
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        sw a1, 0x1c(sp)
        sw s0, 0x2c(sp)
        lw s0, 0x84(a0)
        sw s0, 0x20(sp)
        lbu t0, 0xd(s0)
        sll t1, t0, 0x3
        sll t2, t0, 0x2
        sw t1, 0x24(sp)
        sw t2, 0x28(sp)
        lui v0, (((Toggles.entry_charge_falcon_punch + 4) + 0x8000) >> 16)
        lw v0, Toggles.entry_charge_falcon_punch + 4 & 0xFFFF(v0)
        beqz v0, punch_call_native_update_only
        nop
        lui t5, ((K76FalconPrivateStorage.punch_air_entry_pending) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_air_entry_pending) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t5, t5, t2
        lw t6, 0x0(t5)
        bnez t6, punch_call_native_update_and_charge_cleanup
        nop
        lui t5, ((K76FalconPrivateStorage.punch_initialized) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_initialized) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t5, t5, t2
        lw t6, 0x0(t5)
        bnez t6, punch_check_action_and_charge_phase
        nop
        ori t6, r0, 0x1
        sw t6, 0x0(t5)
        lui t5, (K76RecoveredState.charged_smash_fighter_array >> 16)
        ori t5, t5, (K76RecoveredState.charged_smash_fighter_array & 0xFFFF)
        lw t1, 0x24(sp)
        addu t5, t5, t1
        sw r0, 0x0(t5)
        sw r0, 0x4(t5)
        lui t5, ((K76FalconPrivateStorage.punch_damage_bonus_applied) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_damage_bonus_applied) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t5, t5, t2
        sw r0, 0x0(t5)
        lui t5, ((K76FalconPrivateStorage.punch_charge_phase) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_charge_phase) & 0xFFFF)
        addu t5, t5, t2
        sw r0, 0x0(t5)
        lui t5, ((K76FalconPrivateStorage.punch_release_charge_count) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_release_charge_count) & 0xFFFF)
        addu t5, t5, t2
        sw r0, 0x0(t5)
        lui t5, ((K76FalconPrivateStorage.punch_transition_countdown) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_transition_countdown) & 0xFFFF)
        addu t5, t5, t2
        sw r0, 0x0(t5)
        lui t5, ((K76FalconPrivateStorage.punch_transition_result) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_transition_result) & 0xFFFF)
        addu t5, t5, t2
        sw r0, 0x0(t5)
        lui t5, ((K76FalconPrivateStorage.punch_cpu_charge_limit) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_cpu_charge_limit) & 0xFFFF)
        addu t5, t5, t2
        sw r0, 0x0(t5)
        jal punch_charge_for_port_
        or a0, s0, r0
        lw a0, 0x18(sp)
    punch_check_action_and_charge_phase:
        lw t3, 0x1c(s0)
        slti at, t3, 0x14
        bnez at, punch_call_native_update_and_cleanup
        nop
        lui t8, ((K76FalconPrivateStorage.punch_charge_phase) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.punch_charge_phase) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t8, t8, t2
        lw t9, 0x0(t8)
        ori at, r0, 0x2
        beq t9, at, punch_call_native_update_and_cleanup
        nop
        lui t5, (K76RecoveredState.charged_smash_fighter_array >> 16)
        ori t5, t5, (K76RecoveredState.charged_smash_fighter_array & 0xFFFF)
        lw t1, 0x24(sp)
        addu t5, t5, t1
        lw t6, 0x0(t5)
        bnez t9, punch_check_charge_limit
        nop
        lui t7, ((K76FalconPrivateStorage.punch_cpu_charge_limit) >> 16)
        ori t7, t7, ((K76FalconPrivateStorage.punch_cpu_charge_limit) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t7, t7, t2
        lw t7, 0x0(t7)
        bnez t7, punch_mark_charge_active
        nop
        lhu t7, 0x1bc(s0)
        andi t7, t7, Joypad.B
        beqz t7, punch_mark_charge_cancelled
        nop
    punch_mark_charge_active:
        ori t9, r0, 0x1
        sw t9, 0x0(t8)
        b punch_check_charge_limit
        nop
    punch_mark_charge_cancelled:
        ori at, r0, 0x2
        sw at, 0x0(t8)
        b punch_call_native_update_and_cleanup
        nop
    punch_check_charge_limit:
        slti at, t6, PUNCH_MAX_CHARGE
        beqz at, punch_release_charge
        nop
        lui t7, ((K76FalconPrivateStorage.punch_cpu_charge_limit) >> 16)
        ori t7, t7, ((K76FalconPrivateStorage.punch_cpu_charge_limit) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t7, t7, t2
        lw t7, 0x0(t7)
        beqz t7, punch_check_held_button
        nop
        sltu at, t6, t7
        beqz at, punch_release_charge
        nop
        b punch_pause_animation_for_charge
        nop
    punch_check_held_button:
        lhu t7, 0x1bc(s0)
        andi t7, t7, Joypad.B
        beqz t7, punch_release_charge
        nop
    punch_pause_animation_for_charge:
        lw t8, 0x74(a0)
        lw t9, 0x78(t8)
        lw at, 0x4(t5)
        bnez at, punch_update_charge_animation
        nop
        sw t9, 0x4(t5)
        sw r0, 0x78(t8)
        lw at, 0xa28(s0)
        bnez at, punch_start_charge_effect_and_sound
        lui at, (GFXRoutine.CHARGE_SMASH >> 16)
        ori at, at, (GFXRoutine.CHARGE_SMASH & 0xFFFF)
        sw at, 0xa28(s0)
    punch_start_charge_effect_and_sound:
        jal Global.native.animation_fsm_
        addiu a1, r0, 0x0
        jal Global.native.play_fgm_
        addiu a0, r0, 0x528
        lui t5, ((K76FalconPrivateStorage.punch_charge_phase) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_charge_phase) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t5, t5, t2
        ori at, r0, 0x1
        sw at, 0x0(t5)
        lui t5, ((K76FalconPrivateStorage.punch_transition_countdown) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_transition_countdown) & 0xFFFF)
        addu t5, t5, t2
        ori at, r0, 0x8
        sw at, 0x0(t5)
    punch_update_charge_animation:
        jal charged_punch_transition_
        lw a0, 0x18(sp)
        ori at, r0, 0xff
        sh at, 0x276(s0)
        sb r0, 0x272(s0)
        ori at, r0, 0x2
        sb at, 0x274(s0)
        ori at, r0, 0x4
        sb at, 0x273(s0)
        lui t5, (K76RecoveredState.charged_smash_fighter_array >> 16)
        ori t5, t5, (K76RecoveredState.charged_smash_fighter_array & 0xFFFF)
        lw t1, 0x24(sp)
        addu t5, t5, t1
        lw t6, 0x0(t5)
        addiu t6, t6, 0x1
        sltiu at, t6, (PUNCH_MAX_CHARGE + 1)
        bnez at, punch_store_clamped_charge_count
        nop
        ori t6, r0, PUNCH_MAX_CHARGE
    punch_store_clamped_charge_count:
        sw t6, 0x0(t5)
        b punch_restore_update_frame
        nop
    punch_release_charge:
        lui t8, ((K76FalconPrivateStorage.punch_charge_phase) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.punch_charge_phase) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t8, t8, t2
        ori at, r0, 0x2
        sw at, 0x0(t8)
        sh r0, 0x276(s0)
        lui t5, (K76RecoveredState.charged_smash_fighter_array >> 16)
        ori t5, t5, (K76RecoveredState.charged_smash_fighter_array & 0xFFFF)
        lw t1, 0x24(sp)
        addu t5, t5, t1
        lw t6, 0x0(t5)
        lw a1, 0x4(t5)
        sw a1, 0x30(sp)
        sw r0, 0x0(t5)
        sw r0, 0x4(t5)
        sltiu at, t6, (PUNCH_MAX_CHARGE + 1)
        bnez at, punch_store_release_strength
        nop
        ori t6, r0, PUNCH_MAX_CHARGE
    punch_store_release_strength:
        lui t8, ((K76FalconPrivateStorage.punch_release_charge_count) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.punch_release_charge_count) & 0xFFFF)
        lw t2, 0x28(sp)
        addu t8, t8, t2
        sw t6, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.punch_transition_countdown) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.punch_transition_countdown) & 0xFFFF)
        addu t8, t8, t2
        sw r0, 0x0(t8)
        lui t8, ((K76FalconPrivateStorage.punch_transition_result) >> 16)
        ori t8, t8, ((K76FalconPrivateStorage.punch_transition_result) & 0xFFFF)
        addu t8, t8, t2
        lw a0, 0x0(t8)
        beqz a0, punch_restore_animation_after_release
        sw r0, 0x0(t8)
        nop
        nop
    punch_restore_animation_after_release:
        lw s0, 0x20(sp)
        lw a0, 0x18(sp)
        jal Global.native.end_graphics_effect_
        or v1, s0, r0
        lw a1, 0x30(sp)
        beqz a1, punch_call_native_update_and_cleanup
        nop
        lw a0, 0x18(sp)
        lw t8, 0x74(a0)
        jal Global.native.animation_fsm_
        sw a1, 0x78(t8)
    punch_call_native_update_and_cleanup:
        lw t9, 0x1c(sp)
        jalr t9
        lw a0, 0x18(sp)
        jal clear_punch_charge_state_
        lw a0, 0x18(sp)
        jal punch_ground_cleanup_hook_
        lw a0, 0x18(sp)
        b punch_restore_update_frame
        nop
    punch_call_native_update_and_charge_cleanup:
        lw t9, 0x1c(sp)
        jalr t9
        lw a0, 0x18(sp)
        jal punch_charge_cleanup_hook_
        lw a0, 0x18(sp)
        b punch_restore_update_frame
        nop
    punch_call_native_update_only:
        lw t9, 0x1c(sp)
        jalr t9
        lw a0, 0x18(sp)
    punch_restore_update_frame:
        lw s0, 0x2c(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x60
    if pc() - charged_punch_update_ != 0x3CC {
        error "charged_punch_update_ recovered size changed"
    }

    // Existing charged-punch transition and native action continuation.
    charged_punch_transition_:
        addiu sp, sp, -0x40
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        lw t0, 0x84(a0)
        lbu t1, 0xd(t0)
        sll t2, t1, 0x2
        sw t2, 0x1c(sp)
        lui t3, ((K76FalconPrivateStorage.punch_transition_countdown) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_transition_countdown) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        addiu t4, t4, -0x1
        bgtz t4, punch_transition_store_counter
        nop
        ori t4, r0, 0xc
        sw t4, 0x0(t3)
        lui t5, ((K76FalconPrivateStorage.punch_transition_result) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_transition_result) & 0xFFFF)
        lw t2, 0x1c(sp)
        addu t5, t5, t2
        lw a0, 0x0(t5)
        beqz a0, punch_transition_set_announcement_and_action
        sw r0, 0x0(t5)
        nop
        nop
    punch_transition_set_announcement_and_action:
        lui t5, (K76FalconRemix.announcement_state >> 16)
        ori t5, t5, (K76FalconRemix.announcement_state & 0xFFFF)
        ori at, r0, 0x1
        sw at, 0x0(t5)
        lw a0, 0x18(sp)
        lw v1, 0x84(a0)
        jal Global.native.falcon_punch_effect_
        nop
        lui t5, (K76FalconRemix.announcement_state >> 16)
        ori t5, t5, (K76FalconRemix.announcement_state & 0xFFFF)
        sw r0, 0x0(t5)
        lw t6, 0x18(sp)
        lw t7, 0x84(t6)
        lbu at, 0x18f(t7)
        ori at, at, 0x10
        sb at, 0x18f(t7)
        lui t5, ((K76FalconPrivateStorage.punch_transition_result) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_transition_result) & 0xFFFF)
        lw t2, 0x1c(sp)
        addu t5, t5, t2
        sw v0, 0x0(t5)
        b punch_transition_restore_frame
        nop
    punch_transition_store_counter:
        sw t4, 0x0(t3)
    punch_transition_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x40
        beqz a0, punch_transition_cleanup_return
        nop
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        lw a0, 0x84(a0)
        beqz a0, punch_transition_cleanup_object
        nop
        jal Global.native.allocate_previous_effect_struct_
        nop
    punch_transition_cleanup_object:
        jal Render.DESTROY_OBJECT_
        lw a0, 0x18(sp)
        lw ra, 0x14(sp)
        addiu sp, sp, 0x20
    punch_transition_cleanup_return:
        jr ra
        nop
    punch_ground_entry_callback_:
        lui a1, 0x800d
        ori a1, a1, 0x94c4
        j charged_punch_update_
        nop
    punch_air_entry_callback_:
        lw t0, 0x84(a0)
        lbu t1, 0xd(t0)
        sll t1, t1, 0x2
        lui t2, ((K76FalconPrivateStorage.punch_air_entry_pending) >> 16)
        ori t2, t2, ((K76FalconPrivateStorage.punch_air_entry_pending) & 0xFFFF)
        addu t2, t2, t1
        ori t3, r0, 0x1
        sw t3, 0x0(t2)
        j Global.native.animation_end_to_fall_
        nop
    if pc() - punch_air_entry_callback_ != 0x28 {
        error "charged_punch_transition_ recovered size changed"
    }

    // Clear the existing per-port charge state after the original action conditions.
    // @ Arguments: a0 = fighter GObj. One-shot bonus: after a nonzero release count,
    // scan the four 0xC4-byte hitbox records starting at fighter+0x294.
    // Only active hitboxes are adjusted. Latch bonus-applied only if one was updated.
    clear_punch_charge_state_:
        addiu sp, sp, -0x40
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        lw t0, 0x84(a0)
        lbu t1, 0xd(t0)
        sll t2, t1, 0x2
        lui t3, ((K76FalconPrivateStorage.punch_damage_bonus_applied) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_damage_bonus_applied) & 0xFFFF)
        addu t3, t3, t2
        lw at, 0x0(t3)
        bnez at, punch_clear_restore_frame
        nop
        lui t4, ((K76FalconPrivateStorage.punch_release_charge_count) >> 16)
        ori t4, t4, ((K76FalconPrivateStorage.punch_release_charge_count) & 0xFFFF)
        addu t4, t4, t2
        lw t4, 0x0(t4)
        beqz t4, punch_clear_restore_frame
        nop
        sltiu at, t4, (PUNCH_MAX_CHARGE + 1)
        bnez at, punch_clear_prepare_hitbox_scan
        nop
        ori t4, r0, PUNCH_MAX_CHARGE
    punch_clear_prepare_hitbox_scan:
        addiu t5, t0, 0x294
        addiu t6, t5, 0x310
        or t9, r0, r0
    punch_clear_scan_hitbox_loop:
        lw t7, 0x0(t5)
        beqz t7, punch_clear_next_hitbox
        nop
        lw t7, 0xc(t5)
        multu t7, t4
        mflo t8
        ori at, r0, 0x64
        multu t8, at
        mflo t8
        addiu t8, t8, 0xfa0
        ori at, r0, 0x1f40
        divu t8, at
        mflo t8
        addu t7, t7, t8
        sw t7, 0xc(t5)
        ori t9, r0, 0x1
    punch_clear_next_hitbox:
        addiu t5, t5, 0xc4
        bne t5, t6, punch_clear_scan_hitbox_loop
        nop
        beqz t9, punch_clear_restore_frame
        nop
        sw t9, 0x0(t3)
    punch_clear_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x40
    if pc() - clear_punch_charge_state_ != 0xC8 {
        error "clear_punch_charge_state_ recovered size changed"
    }

    // Look up and update the existing per-port charge words.
    // @ Arguments: a0 = fighter struct. Clears the port's CPU limit, then
    // computes a duration for eligible CPU Falcon Remix fighters from X separation.
    // The four-player port guard is intentionally retained; no new P5 behavior.
    punch_charge_for_port_:
        lbu t0, 0xd(a0)
        sltiu at, t0, 0x4
        beqz at, punch_charge_for_port_return
        sll t1, t0, 0x2
        lui t2, ((K76FalconPrivateStorage.punch_cpu_charge_limit) >> 16)
        ori t2, t2, ((K76FalconPrivateStorage.punch_cpu_charge_limit) & 0xFFFF)
        addu t2, t2, t1
        sw r0, 0x0(t2)
        lbu t3, 0x23(a0)
        ori t4, r0, 0x1
        bne t3, t4, punch_charge_for_port_return
        nop
        lw t3, 0x8(a0)
        ori t4, r0, Character.id.FALCON
        bne t3, t4, punch_charge_for_port_return
        nop
        sll t5, t3, 0x2
        lui t4, (K76_ORIGINAL12_MATCH_TABLE >> 16)
        ori t4, t4, (K76_ORIGINAL12_MATCH_TABLE & 0xFFFF)
        addu t4, t4, t5
        lw t4, 0x0(t4)
        lbu t5, 0xd(a0)
        sll t5, t5, 0x2
        addu t4, t4, t5
        lw t4, 0x0(t4)
        beqz t4, punch_charge_for_port_return
        nop
        ori t6, r0, 0x18
        lw t3, 0x238(a0)
        beqz t3, punch_charge_store_duration
        nop
        lw t4, 0x78(a0)
        lw t5, 0x78(t3)
        beqz t4, punch_charge_store_duration
        nop
        beqz t5, punch_charge_store_duration
        nop
        lwc1 f0, 0x0(t4)
        lwc1 f2, 0x0(t5)
        sub.s f2, f2, f0
        abs.s f2, f2
        lui t4, 0x43c8
        mtc1 t4, f4
        c.lt.s f2, f4
        nop
        bc1t punch_charge_select_16_frames
        nop
        lui t4, 0x4448
        mtc1 t4, f4
        c.lt.s f2, f4
        nop
        bc1t punch_charge_select_32_frames
        nop
        ori t6, r0, 0x34
        b punch_charge_store_duration
        nop
    punch_charge_select_16_frames:
        ori t6, r0, 0x10
        b punch_charge_store_duration
        nop
    punch_charge_select_32_frames:
        ori t6, r0, 0x20
    punch_charge_store_duration:
        sw t6, 0x0(t2)
    punch_charge_for_port_return:
        jr ra
        nop
    if pc() - punch_charge_for_port_ != 0xFC {
        error "punch_charge_for_port_ recovered size changed"
    }

    // Ground Punch-specific cleanup dispatch.
    punch_ground_cleanup_hook_:
        lw t0, 0x84(a0)
        lw t1, 0x24(t0)
        ori at, r0, Action.CAPTAIN.FalconPunch
        beq t1, at, punch_ground_cleanup_return
        nop
        j clear_punch_private_words_
        nop
    punch_ground_cleanup_return:
        jr ra
        nop
    if pc() - punch_ground_cleanup_hook_ != 0x24 {
        error "punch_ground_cleanup_hook_ recovered size changed"
    }

    // Existing punch cleanup dispatch for the original action.
    punch_charge_cleanup_hook_:
        lw t0, 0x84(a0)
        lw t1, 0x24(t0)
        ori at, r0, Action.CAPTAIN.FalconPunch
        beq t1, at, punch_charge_cleanup_return
        nop
        ori at, r0, Action.CAPTAIN.FalconPunchAir
        beq t1, at, punch_charge_cleanup_return
        nop
        lbu t1, 0xd(t0)
        sll t1, t1, 0x2
        lui t2, ((K76FalconPrivateStorage.punch_air_entry_pending) >> 16)
        ori t2, t2, ((K76FalconPrivateStorage.punch_air_entry_pending) & 0xFFFF)
        addu t2, t2, t1
        sw r0, 0x0(t2)
    punch_charge_cleanup_return:
        jr ra
        nop
    if pc() - punch_charge_cleanup_hook_ != 0x40 {
        error "punch_charge_cleanup_hook_ recovered size changed"
    }

    // Clear the existing punch state words and fighter-local flag.
    clear_punch_private_words_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        lw t0, 0x84(a0)
        lbu t1, 0xd(t0)
        sll t2, t1, 0x3
        lui t3, (K76RecoveredState.charged_smash_fighter_array >> 16)
        ori t3, t3, (K76RecoveredState.charged_smash_fighter_array & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        sw r0, 0x4(t3)
        sll t2, t1, 0x2
        sw t0, 0x1c(sp)
        sw t2, 0x20(sp)
        lui t3, ((K76FalconPrivateStorage.punch_air_entry_pending) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_air_entry_pending) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x24(t0)
        ori at, r0, Action.CAPTAIN.FalconPunchAir
        bne t4, at, punch_private_clear_state_word
        ori t5, r0, 0x1
        sw t5, 0x0(t3)
        b punch_private_check_charge_phase
        nop
    punch_private_clear_state_word:
        sw r0, 0x0(t3)
    punch_private_check_charge_phase:
        lui t3, ((K76FalconPrivateStorage.punch_charge_phase) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_charge_phase) & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        ori at, r0, 0x1
        nop
        nop
        lui t5, ((K76FalconPrivateStorage.punch_transition_result) >> 16)
        ori t5, t5, ((K76FalconPrivateStorage.punch_transition_result) & 0xFFFF)
        addu t5, t5, t2
        lw a0, 0x18(sp)
        beqz a0, punch_private_clear_fighter_flags
        sw r0, 0x0(t5)
        jal Global.native.end_graphics_effect_
        lw v1, 0x1c(sp)
    punch_private_clear_fighter_flags:
        lw t0, 0x1c(sp)
        lw t2, 0x20(sp)
        lbu t3, 0x18f(t0)
        andi t3, t3, 0xffef
        sb t3, 0x18f(t0)
        lui t3, ((K76FalconPrivateStorage.punch_transition_result) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_transition_result) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.punch_damage_bonus_applied) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_damage_bonus_applied) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.punch_charge_phase) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_charge_phase) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.punch_cpu_charge_limit) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_cpu_charge_limit) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.punch_release_charge_count) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_release_charge_count) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.punch_transition_countdown) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_transition_countdown) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.punch_initialized) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_initialized) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        sh r0, 0x276(t0)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - clear_punch_private_words_ != 0x134 {
        error "clear_punch_private_words_ recovered size changed"
    }

    // Existing action-change hook for Punch ground/air ownership.
    punch_action_cleanup_:
        lbu t0, 0xd(a3)
        sll t1, t0, 0x2
        lw t2, 0x24(a3)
        ori at, r0, Action.CAPTAIN.FalconPunchAir
        beq t2, at, punch_action_cleanup_mark_pending
        nop
        ori at, r0, Action.CAPTAIN.FalconPunch
        beq t2, at, punch_action_cleanup_resume_native
        nop
        lui t3, ((K76FalconPrivateStorage.punch_air_entry_pending) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_air_entry_pending) & 0xFFFF)
        addu t3, t3, t1
        sw r0, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.punch_initialized) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_initialized) & 0xFFFF)
        addu t3, t3, t1
        lw t3, 0x0(t3)
        beqz t3, punch_action_cleanup_resume_native
        nop
        b punch_action_cleanup_clear_private_words
        nop
    punch_action_cleanup_mark_pending:
        lui t3, ((K76FalconPrivateStorage.punch_air_entry_pending) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_air_entry_pending) & 0xFFFF)
        addu t3, t3, t1
        ori t4, r0, 0x1
        sw t4, 0x0(t3)
        lui t3, ((K76FalconPrivateStorage.punch_initialized) >> 16)
        ori t3, t3, ((K76FalconPrivateStorage.punch_initialized) & 0xFFFF)
        addu t3, t3, t1
        lw t3, 0x0(t3)
        beqz t3, punch_action_cleanup_resume_native
        nop
    punch_action_cleanup_clear_private_words:
        lw a0, 0x20(sp)
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        jal clear_punch_private_words_
        sw a3, 0x18(sp)
        lw a3, 0x18(sp)
        lw ra, 0x14(sp)
        addiu sp, sp, 0x20
    punch_action_cleanup_resume_native:
        j Global.native_entry.fighter.action_cleanup_resume
        lw a3, 0x1c(sp)
    if pc() - punch_action_cleanup_ != 0xA8 {
        error "punch_action_cleanup_ recovered size changed"
    }

    // Return the existing Falcon Remix flag for one of the original Falcon Kick actions.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
