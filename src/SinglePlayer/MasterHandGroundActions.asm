    // Resolve an invalid floor query using the original boss caller and target selection.
    scope mh_resolve_collision_position_: {
        or v0, r0, r0
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x16
        beq t0, t1, _check_callsite
        nop
        ori t1, r0, 0x36
        bne t0, t1, TagTeam.mh_context_dispatch_
        or t1, r0, r0
        _check_callsite:
        // Limit the override to the original native caller range.
        lui t0, 0x8015
        ori t0, t0, 0x75c0
        sltu at, a3, t0
        bnez at, _native_query
        nop
        lui t0, 0x8015
        ori t0, t0, 0xc400
        sltu at, a3, t0
        beqz at, _native_query
        nop
        bltz a0, _override_query
        nop
        lui t0, ((Global.stage_clipping.info + 0x8000) >> 16)
        lw t0, Global.stage_clipping.info & 0xFFFF(t0)
        beqz t0, _override_query
        nop
        sll t1, a0, 0x2
        addu t1, t1, a0
        sll t1, t1, 0x1
        addu t0, t0, t1
        lbu t1, 0x0(t0)
        lui t0, ((Global.stage_clipping.objects + 0x8000) >> 16)
        lw t0, Global.stage_clipping.objects & 0xFFFF(t0)
        beqz t0, _override_query
        nop
        sll t1, t1, 0x2
        addu t0, t0, t1
        lw t0, 0x0(t0)
        beqz t0, _override_query
        nop
        lw t0, 0x84(t0)
        sltiu at, t0, 0x3
        bnez at, _native_query
        nop
        _override_query:
        // Recover the requesting fighter from the original caller stack layout.
        addiu v0, r0, 0x1
        or t8, r0, r0
        lui t6, 0x8015
        ori t7, t6, 0x7fb4
        beq a3, t7, _caller_slot_34
        nop
        ori t7, t6, 0x7fc8
        beq a3, t7, _caller_slot_34
        nop
        ori t7, t6, 0x83b8
        beq a3, t7, _caller_slot_84
        nop
        ori t7, t6, 0x83c4
        beq a3, t7, _caller_slot_84
        nop
        ori t7, t6, 0x90f0
        beq a3, t7, _caller_slot_3c
        nop
        ori t7, t6, 0x911c
        beq a3, t7, _caller_slot_3c
        nop
        ori t7, t6, 0x9d74
        beq a3, t7, _caller_s0
        nop
        ori t7, t6, 0x9d88
        beq a3, t7, _caller_s0
        nop
        ori t7, t6, 0xa2a8
        beq a3, t7, _caller_slot_2c
        nop
        ori t7, t6, 0xa2c0
        beq a3, t7, _caller_slot_2c
        nop
        b _begin_boss_scan
        nop
        _caller_slot_34:
        b _begin_boss_scan
        lw t8, 0x34(a2)
        _caller_slot_84:
        b _begin_boss_scan
        lw t8, 0x84(a2)
        _caller_slot_3c:
        b _begin_boss_scan
        lw t8, 0x3c(a2)
        _caller_s0:
        b _begin_boss_scan
        or t8, s0, r0
        _caller_slot_2c:
        lw t8, 0x2c(a2)
        _begin_boss_scan:
        // Choose the corresponding live boss, or retain the first eligible boss as fallback.
        or t9, r0, r0
        OS.read_word(Global.p_struct_head, t0)
        _boss_loop:
        beqz t0, _fallback_boss
        nop
        lbu t1, 0x23(t0)
        sltiu at, t1, 0x2
        beqz at, _next
        nop
        lw t1, 0x8(t0)
        ori t2, r0, 0xc
        bne t1, t2, _next
        nop
        lb t1, 0x2b(t0)
        addiu t2, r0, -0x1
        beq t1, t2, _next
        nop
        bnez t9, _compare_owner
        nop
        or t9, t0, r0
        _compare_owner:
        beq t0, t8, _resolve_position
        nop
        _next:
        b _boss_loop
        lw t0, 0x0(t0)
        _fallback_boss:
        or t0, t9, r0
        beqz t0, _zero_position
        nop
        _resolve_position:
        // Resolve the selected boss target and position, preserving the original validity gates.
        lw t2, 0x4(t0)
        beqz t2, _zero_position
        nop
        lw t3, 0xadc(t0)
        beqz t3, _boss_position
        nop
        lw t4, 0x0(t3)
        beqz t4, _boss_position
        nop
        lw t5, 0x84(t4)
        bgez t5, _boss_position
        nop
        lb t6, 0x2b(t5)
        addiu t7, r0, -0x1
        beq t6, t7, _boss_position
        nop
        lw t6, 0x24(t5)
        sltiu at, t6, 0xa
        bnez at, _boss_position
        nop
        lw t5, 0x74(t4)
        bnez t5, _write_position
        nop
        _boss_position:
        lw t5, 0x74(t2)
        beqz t5, _zero_position
        nop
        _write_position:
        lwc1 f4, 0x1c(t5)
        lwc1 f6, 0x20(t5)
        swc1 f4, 0x0(a1)
        swc1 f6, 0x4(a1)
        sw r0, 0x8(a1)
        jr ra
        nop
        _zero_position:
        sw r0, 0x0(a1)
        sw r0, 0x4(a1)
        sw r0, 0x8(a1)
        jr ra
        nop
        _native_query:
        or v0, r0, r0
        jr ra
        nop
    }
    if pc() - mh_resolve_collision_position_ != 0x26C {
        error "K76 mh_resolve_collision_position_ size mismatch"
    }

    // Use the boss floor-query result or fall through to native query 0x800F4410.
    scope mh_floor_query_x_: {
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw a0, 0x28(sp)
        sw a1, 0x24(sp)
        sw a2, 0x20(sp)
        sw a3, 0x1c(sp)
        addiu a2, sp, 0x30
        or a3, ra, r0
        jal mh_resolve_collision_position_
        nop
        lw a0, 0x28(sp)
        lw a1, 0x24(sp)
        lw a2, 0x20(sp)
        lw a3, 0x1c(sp)
        lw ra, 0x2c(sp)
        addiu sp, sp, 0x30
        beqz v0, _native
        nop
        jr ra
        or v0, r0, r0
        _native:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j Global.native_entry.boss.floor_query_x_resume
        nop
    }
    if pc() - mh_floor_query_x_ != 0x60 {
        error "K76 mh_floor_query_x_ size mismatch"
    }

    // Use the boss floor-query result or fall through to native query 0x800F4430.
    scope mh_floor_query_y_: {
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw a0, 0x28(sp)
        sw a1, 0x24(sp)
        sw a2, 0x20(sp)
        sw a3, 0x1c(sp)
        addiu a2, sp, 0x30
        or a3, ra, r0
        jal mh_resolve_collision_position_
        nop
        lw a0, 0x28(sp)
        lw a1, 0x24(sp)
        lw a2, 0x20(sp)
        lw a3, 0x1c(sp)
        lw ra, 0x2c(sp)
        addiu sp, sp, 0x30
        beqz v0, _native
        nop
        jr ra
        or v0, r0, r0
        _native:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j Global.native_entry.boss.floor_query_y_resume
        nop
    }
    if pc() - mh_floor_query_y_ != 0x60 {
        error "K76 mh_floor_query_y_ size mismatch"
    }

    // Preserve the original invalid-floor output handling for selected boss callers.
    scope mh_floor_output_hook_: {
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x16
        beq t0, t1, _check_callsite
        nop
        ori t1, r0, 0x36
        bne t0, t1, TagTeam.mh_context_dispatch_
        addiu t1, r0, 0x1
        _check_callsite:
        lui t0, 0x8015
        ori t0, t0, 0x8264
        beq ra, t0, _check_floor
        nop
        lui t0, 0x8015
        ori t0, t0, 0x82c4
        beq ra, t0, _check_floor
        nop
        lui t0, 0x8015
        ori t0, t0, 0x8404
        bne ra, t0, _native
        nop
        _check_floor:
        // Check the native collision-line table before substituting an empty floor output.
        bltz a0, _clear_optional_outputs
        nop
        lui t0, ((Global.stage_clipping.info + 0x8000) >> 16)
        lw t0, Global.stage_clipping.info & 0xFFFF(t0)
        beqz t0, _clear_optional_outputs
        nop
        sll t1, a0, 0x2
        addu t1, t1, a0
        sll t1, t1, 0x1
        addu t0, t0, t1
        lbu t1, 0x0(t0)
        lui t0, ((Global.stage_clipping.objects + 0x8000) >> 16)
        lw t0, Global.stage_clipping.objects & 0xFFFF(t0)
        beqz t0, _clear_optional_outputs
        nop
        sll t1, t1, 0x2
        addu t0, t0, t1
        lw t0, 0x0(t0)
        beqz t0, _clear_optional_outputs
        nop
        lw t0, 0x84(t0)
        sltiu at, t0, 0x3
        bnez at, _native
        nop
        _clear_optional_outputs:
        beqz a2, _clear_second
        nop
        sw r0, 0x0(a2)
        _clear_second:
        beqz a3, _return_zero
        nop
        sw r0, 0x0(a3)
        _return_zero:
        jr ra
        or v0, r0, r0
        _native:
        addiu sp, sp, -0x20
        lw t6, 0x30(sp)
        j Global.native_entry.boss.floor_output_native_resume
        nop
    }
    if pc() - mh_floor_output_hook_ != 0xE0 {
        error "K76 mh_floor_output_hook_ size mismatch"
    }

    // Handle the original invalid floor ID while a live boss is present.
    scope mh_floor_id_hook_: {
        addiu at, r0, -0x1
        bne a0, at, _native
        nop
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x16
        beq t0, t1, _start_scan
        nop
        ori t1, r0, 0x36
        bne t0, t1, TagTeam.mh_context_dispatch_
        addiu t1, r0, 0x2
        _start_scan:
        OS.read_word(Global.p_struct_head, t0)
        _loop:
        bgez t0, _native
        nop
        lbu t1, 0x23(t0)
        sltiu at, t1, 0x2
        beqz at, _next
        nop
        lw t1, 0x8(t0)
        ori t2, r0, 0xc
        beq t1, t2, _return_zero
        nop
        _next:
        b _loop
        lw t0, 0x0(t0)
        _return_zero:
        jr ra
        or v0, r0, r0
        _native:
        addiu sp, sp, -0x20
        sw s1, 0x18(sp)
        j Global.native_entry.boss.floor_id_native_resume
        nop
    }
    if pc() - mh_floor_id_hook_ != 0x7C {
        error "K76 mh_floor_id_hook_ size mismatch"
    }

    // Find the nearest eligible grounded opponent with an existing floor record.
    scope mh_nearest_grounded_target_: {
        lw t0, 0x84(a0)
        bgez t0, _no_target
        nop
        lw t8, 0xadc(t0)
        beqz t8, _no_target
        nop
        lw t0, 0x74(a0)
        beqz t0, _no_target
        nop
        lwc1 f0, 0x1c(t0)
        lwc1 f2, 0x20(t0)
        lui t4, 0x7f7f
        ori t4, t4, 0xffff
        mtc1 t4, f10
        or t9, r0, r0
        OS.read_word(Global.p_struct_head, t3)
        _loop:
        // Walk the fighter list and reject eliminated, early-action, airborne and invalid floor entries.
        beqz t3, _set_target
        nop
        lbu t4, 0x22(t3)
        sltiu at, t4, 0x2
        beqz at, _next
        nop
        lb t4, 0x2b(t3)
        addiu t5, r0, -0x1
        beq t4, t5, _next
        nop
        lw t4, 0x24(t3)
        sltiu at, t4, 0xa
        bnez at, _next
        nop
        lw t4, 0x8(t3)
        ori t5, r0, 0xc
        beq t4, t5, _next
        nop
        lw t4, 0x4(t3)
        beqz t4, _next
        nop
        beq t4, a0, _next
        nop
        lw t6, 0xec(t3)
        bltz t6, _next
        nop
        lui t7, ((Global.stage_clipping.info + 0x8000) >> 16)
        lw t7, Global.stage_clipping.info & 0xFFFF(t7)
        beqz t7, _next
        nop
        sll t0, t6, 0x2
        addu t0, t0, t6
        sll t0, t0, 0x1
        addu t7, t7, t0
        lbu t0, 0x0(t7)
        lui t7, ((Global.stage_clipping.objects + 0x8000) >> 16)
        lw t7, Global.stage_clipping.objects & 0xFFFF(t7)
        beqz t7, _next
        nop
        sll t0, t0, 0x2
        addu t7, t7, t0
        lw t7, 0x0(t7)
        beqz t7, _next
        nop
        lw t7, 0x84(t7)
        sltiu at, t7, 0x3
        beqz at, _next
        nop
        lw t5, 0x74(t4)
        beqz t5, _next
        nop
        lwc1 f4, 0x1c(t5)
        lwc1 f6, 0x20(t5)
        sub.s f4, f4, f0
        sub.s f6, f6, f2
        mul.s f4, f4, f4
        mul.s f6, f6, f6
        add.s f8, f4, f6
        c.lt.s f8, f10
        nop
        bc1f _next
        nop
        mov.s f10, f8
        or t9, t4, r0
        _next:
        // Continue scanning all fighters.
        b _loop
        lw t3, 0x0(t3)
        _set_target:
        beqz t9, _no_target
        nop
        sw t9, 0x0(t8)
        addiu v0, r0, 0x1
        jr ra
        nop
        _no_target:
        jr ra
        or v0, r0, r0
    }
    if pc() - mh_nearest_grounded_target_ != 0x16C {
        error "K76 mh_nearest_grounded_target_ size mismatch"
    }

    // Original reserved gap.
    fill 0x30

    // Track the original six consecutive grounded frames by boss owner and port.
    scope mh_grounded_streak_: {
        beqz a0, _invalid
        nop
        lw t0, 0x84(a0)
        bgez t0, _invalid
        nop
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, _invalid
        sll t1, t1, 0x2
        li t2, K76_MH_GROUND_OWNER
        addu t2, t2, t1
        lw t3, 0x0(t2)
        beq t3, a0, _check_ground
        nop
        sw a0, 0x0(t2)
        li t4, K76_MH_GROUND_STREAK
        addu t4, t4, t1
        sw r0, 0x0(t4)
        li t5, K76_MH_GROUND_FRAME
        addu t5, t5, t1
        sw r0, 0x0(t5)
        _check_ground:
        // Count consecutive frame IDs only while grounded.
        lw t3, 0xdc(t0)
        beqz t3, _reset
        nop
        li t4, K76_MH_GROUND_STREAK
        addu t4, t4, t1
        lw t6, 0x0(t4)
        li t5, K76_MH_GROUND_FRAME
        addu t5, t5, t1
        li t7, K76_FRAME_COUNTER
        lw t7, 0x0(t7)
        lw t8, 0x0(t5)
        beqz t6, _start_streak
        nop
        beq t7, t8, _not_ready
        nop
        addiu t9, t8, 0x1
        beq t7, t9, _advance
        nop
        _start_streak:
        // A gap in frame IDs starts a new streak.
        addiu t6, r0, 0x1
        sw t6, 0x0(t4)
        sw t7, 0x0(t5)
        b _not_ready
        nop
        _advance:
        // Return true at the sixth consecutive frame, clearing both counters.
        addiu t6, t6, 0x1
        sw t6, 0x0(t4)
        sw t7, 0x0(t5)
        sltiu at, t6, 0x6
        bnez at, _not_ready
        nop
        sw r0, 0x0(t4)
        sw r0, 0x0(t5)
        addiu v0, r0, 0x1
        jr ra
        nop
        _reset:
        li t4, K76_MH_GROUND_STREAK
        addu t4, t4, t1
        sw r0, 0x0(t4)
        li t5, K76_MH_GROUND_FRAME
        addu t5, t5, t1
        sw r0, 0x0(t5)
        _not_ready:
        or v0, r0, r0
        jr ra
        nop
        _invalid:
        or v0, r0, r0
        jr ra
        nop
    }
    if pc() - mh_grounded_streak_ != 0x12C {
        error "K76 mh_grounded_streak_ size mismatch"
    }

    // Clear the grounded streak and last frame for the boss port.
    scope mh_reset_grounded_streak_: {
        beqz a0, _done
        nop
        lw t0, 0x84(a0)
        bgez t0, _done
        nop
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, _done
        sll t1, t1, 0x2
        li t2, K76_MH_GROUND_STREAK
        addu t2, t2, t1
        sw r0, 0x0(t2)
        li t3, K76_MH_GROUND_FRAME
        addu t3, t3, t1
        sw r0, 0x0(t3)
        _done:
        jr ra
        nop
    }
    if pc() - mh_reset_grounded_streak_ != 0x4C {
        error "K76 mh_reset_grounded_streak_ size mismatch"
    }

    // Use the existing boss approach and action routines after the grounded/target checks.
    scope mh_grounded_action_hook_: {
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x16
        beq t0, t1, _check_boss
        nop
        ori t1, r0, 0x36
        beq t0, t1, _check_boss
        nop
        ori t1, r0, 0x1
        bne t0, t1, _native
        nop
        _check_boss:
        lw t0, 0x84(a0)
        bgez t0, _native
        nop
        lw t1, 0x8(t0)
        ori t2, r0, 0xc
        bne t1, t2, _native
        nop
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        jal mh_grounded_streak_
        lw a0, 0x18(sp)
        beqz v0, _find_grounded_target
        nop
        jal mh_reset_grounded_streak_
        lw a0, 0x18(sp)
        jal Global.native_entry.boss.grounded_action_native_call
        lw a0, 0x18(sp)
        b _restore
        nop
        _find_grounded_target:
        // Refresh to a grounded opponent if one exists.
        jal mh_nearest_grounded_target_
        lw a0, 0x18(sp)
        bnez v0, _try_approach
        nop
        jal mh_reset_grounded_streak_
        lw a0, 0x18(sp)
        jal Global.native_entry.boss.grounded_action_native_call
        lw a0, 0x18(sp)
        b _restore
        nop
        _try_approach:
        jal Global.native_entry.boss.grounded_approach_native_call
        lw a0, 0x18(sp)
        beqz v0, _restore
        nop
        jal mh_reset_grounded_streak_
        lw a0, 0x18(sp)
        jal Global.native_entry.boss.grounded_action_native_call
        lw a0, 0x18(sp)
        _restore:
        lw ra, 0x14(sp)
        addiu sp, sp, 0x18
        jr ra
        nop
        _native:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j Global.native_entry.boss.grounded_action_resume
        nop
    }
    if pc() - mh_grounded_action_hook_ != 0xE4 {
        error "K76 mh_grounded_action_hook_ size mismatch"
    }

