// Master Hand target acquisition and position callbacks; included inside SinglePlayerModes.
    // Choose the nearest eligible live opponent, respecting team and 1P boss rules, and refresh the boss target pointer.
    // @ Arguments: a0 = boss GObj. @ Result: target GObj written to the boss state when found.
    // Scratch: t0-t9, at, f0-f10 (even registers); no v0 return contract.
    scope mh_refresh_target_: {
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x16
        beq t0, t1, _vs_or_training
        nop
        ori t1, r0, 0x36
        beq t0, t1, _vs_or_training
        nop
        ori t1, r0, 0x1
        bne t0, t1, _done
        nop
        lw t1, 0x84(a0)
        bgez t1, _done
        nop
        li t4, K76_1P_SELECTED_CHARACTER
        lbu t5, 0x0(t4)
        ori t6, r0, 0xc
        bne t5, t6, _done
        nop
        b _refresh
        nop
        _vs_or_training:
        lw t1, 0x84(a0)
        bgez t1, _done
        nop
        _refresh:
        // Set the existing boss flag and obtain the boss target-state pointer.
        lbu t4, 0x193(t1)
        ori t4, t4, 0x8
        sb t4, 0x193(t1)
        lw t2, 0xadc(t1)
        beqz t2, _done
        nop
        lw t3, 0x74(a0)
        beqz t3, _done
        nop
        lwc1 f0, 0x1c(t3)
        lwc1 f2, 0x20(t3)
        OS.read_byte(Global.current_screen, t6)
        ori t4, r0, 0x1
        beq t6, t4, _get_team
        nop
        lui t6, ((Global.vs.teams + 0x8000) >> 16)
        lb t6, Global.vs.teams & 0xFFFF(t6)
        beqz t6, _no_team
        nop
        _get_team:
        lbu t7, 0xc(t1)
        b _search_setup
        nop
        _no_team:
        addiu t7, r0, -0x1
        _search_setup:
        // Initialize nearest-distance to max finite float and scan the fighter list.
        lui t4, 0x7f7f
        ori t4, t4, 0xffff
        mtc1 t4, f10
        or t9, r0, r0
        OS.read_word(Global.p_struct_head, t3)
        _fighter_loop:
        beqz t3, _set_target
        nop
        // Reject inactive, eliminated, early-action, missing-object and self candidates.
        lbu t4, 0x23(t3)
        sltiu at, t4, 0x2
        beqz at, _next_fighter
        nop
        lb t4, 0x2b(t3)
        addiu t5, r0, -0x1
        beq t4, t5, _next_fighter
        nop
        lw t4, 0x24(t3)
        sltiu at, t4, 0xa
        bnez at, _next_fighter
        nop
        lw t4, 0x4(t3)
        beqz t4, _next_fighter
        nop
        beq t4, a0, _next_fighter
        nop
        // Keep the native same-team exclusion, with the original special 1P boss exception.
        lbu t6, 0xc(t3)
        bne t6, t7, _distance
        nop
        OS.read_byte(Global.current_screen, t6)
        ori t5, r0, 0x1
        bne t6, t5, _next_fighter
        nop
        lw t6, 0x8(t3)
        ori t5, r0, 0xc
        bne t6, t5, _next_fighter
        nop
        lbu t6, 0x23(t3)
        lbu t5, 0x23(t1)
        beq t6, t5, _next_fighter
        nop
        _distance:
        lw t5, 0x74(t4)
        beqz t5, _next_fighter
        nop
        // Compare squared XY distances; retain the closest candidate.
        lwc1 f4, 0x1c(t5)
        lwc1 f6, 0x20(t5)
        sub.s f4, f4, f0
        sub.s f6, f6, f2
        mul.s f4, f4, f4
        mul.s f6, f6, f6
        add.s f8, f4, f6
        c.lt.s f8, f10
        nop
        bc1f _next_fighter
        nop
        mov.s f10, f8
        or t9, t4, r0
        _next_fighter:
        b _fighter_loop
        lw t3, 0x0(t3)
        _set_target:
        // Only replace the target if a candidate was found.
        beqz t9, _done
        nop
        sw t9, 0x0(t2)
        _done:
        jr ra
        nop
    }
    if pc() - mh_refresh_target_ != 0x1C4 {
        error "K76 mh_refresh_target_ size mismatch"
    }

    // Refresh the target while preserving the caller integer and floating-point registers.
    // @ Hook context: s0 = boss GObj, native frame has a1 at sp+0x44.
    // Restores the caller register frame, replays the two native loads, then tail-transfers.
    scope mh_refresh_target_hook_: {
        addiu sp, sp, -0x20
        swc1 f0, 0x0(sp)
        swc1 f2, 0x4(sp)
        swc1 f4, 0x8(sp)
        swc1 f6, 0xc(sp)
        swc1 f8, 0x10(sp)
        swc1 f10, 0x14(sp)
        OS.save_registers()
        nop
        or a0, s0, r0
        jal mh_refresh_target_
        or a0, s0, r0
        OS.restore_registers()
        lwc1 f0, 0x0(sp)
        lwc1 f2, 0x4(sp)
        lwc1 f4, 0x8(sp)
        lwc1 f6, 0xc(sp)
        lwc1 f8, 0x10(sp)
        lwc1 f10, 0x14(sp)
        addiu sp, sp, 0x20
        lw a1, 0x44(sp)
        lw t0, 0xadc(a1)
        j Global.native_entry.boss.refresh_target_resume
        nop
    }
    if pc() - mh_refresh_target_hook_ != 0x138 {
        error "K76 mh_refresh_target_hook_ size mismatch"
    }

    // Resolve the original target position or boss position on the applicable screens.
    // @ Arguments: a0 = boss GObj, a1 = writable XYZ (three words).
    // Valid target or own position: x, y+100, z=0. Missing position: three zero words.
    // Outside supported screens, reproduce native entry prologue and tail-transfer.
    scope mh_target_position_: {
        OS.save_registers()
        jal mh_refresh_target_
        nop
        OS.restore_registers()
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x16
        beq t0, t1, _check_target
        nop
        ori t1, r0, 0x36
        beq t0, t1, _check_target
        nop
        ori t1, r0, 0x1
        bne t0, t1, _native
        nop
        _check_target:
        // Check the target structure, action and collision line before reading its position.
        lw t0, 0x84(a0)
        bgez t0, _own_position
        nop
        lw t1, 0xadc(t0)
        beqz t1, _own_position
        nop
        lw t2, 0x0(t1)
        beqz t2, _own_position
        nop
        lw t3, 0x84(t2)
        bgez t3, _own_position
        nop
        lb t4, 0x2b(t3)
        addiu t5, r0, -0x1
        beq t4, t5, _own_position
        nop
        lw t4, 0x24(t3)
        sltiu at, t4, 0xa
        bnez at, _own_position
        nop
        lw t4, 0x8(t3)
        ori t5, r0, 0xc
        beq t4, t5, _use_target_position
        nop
        lw t4, 0xec(t3)
        addiu t5, r0, -0x1
        beq t4, t5, _use_target_position
        addiu t5, r0, -0x2
        beq t4, t5, _use_target_position
        nop
        lui t5, ((Global.stage_clipping.info + 0x8000) >> 16)
        lw t5, Global.stage_clipping.info & 0xFFFF(t5)
        sll t6, t4, 0x2
        addu t6, t6, t4
        sll t6, t6, 0x1
        addu t5, t5, t6
        lbu t6, 0x0(t5)
        lui t5, ((Global.stage_clipping.objects + 0x8000) >> 16)
        lw t5, Global.stage_clipping.objects & 0xFFFF(t5)
        sll t6, t6, 0x2
        addu t5, t5, t6
        lw t5, 0x0(t5)
        beqz t5, _use_target_position
        nop
        lw t5, 0x84(t5)
        slti at, t5, 0x3
        beqz at, _use_target_position
        nop
        _native:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j Global.native_entry.boss.target_position_native_resume
        nop
        _use_target_position:
        // Use the target position when valid; otherwise use the boss position.
        lw t6, 0x74(t2)
        bnez t6, _write_position
        nop
        _own_position:
        lw t6, 0x74(a0)
        beqz t6, _zero_position
        nop
        _write_position:
        // Write XYZ with the original +100 Y offset.
        lwc1 f4, 0x1c(t6)
        lwc1 f6, 0x20(t6)
        lui at, 0x42c8
        mtc1 at, f8
        add.s f6, f6, f8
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
    }
    if pc() - mh_target_position_ != 0x238 {
        error "K76 mh_target_position_ size mismatch"
    }

