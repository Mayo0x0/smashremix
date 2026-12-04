    // Original zero-initialized 1P boss state; preserve the existing gaps.
    fill 0x14
    mh_pending_elimination_port:
    dw 0
    fill 8
    mh_pending_revival_fighter:
    dw 0
    mh_pending_revival_ticks:
    dw 0
    mh_pending_revival_position:
    fill 3 * 4
    mh_restore_outro_flag:
    dw 0
    mh_1p_hud_resource:
    dw 0
    mh_1p_hud_original_sprite:
    dw 0
    mh_1p_hud_aux_sprite:
    dw 0

    // Save the pending human boss fighter and its position; delay the restore by two callbacks.
    scope mh_queue_1p_revival_: {
        li t0, mh_pending_revival_fighter
        sw a0, 0x0(t0)
        li t0, mh_pending_revival_ticks
        ori t1, r0, 0x2
        sw t1, 0x0(t0)
        lw t2, 0x4(a0)
        beqz t2, _done
        nop
        lw t2, 0x74(t2)
        beqz t2, _done
        nop
        li t0, mh_pending_revival_position
        lw t1, 0x1c(t2)
        sw t1, 0x0(t0)
        lw t1, 0x20(t2)
        sw t1, 0x4(t0)
        lw t1, 0x24(t2)
        sw t1, 0x8(t0)
        _done:
        jr ra
        nop
    }
    if pc() - mh_queue_1p_revival_ != 0x5C {
        error "K76 mh_queue_1p_revival_ size mismatch"
    }

    // Restore the queued human Master Hand in 1P after validating the live fighter and selected port.
    scope mh_1p_revival_tick_: {
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x1
        bne t0, t1, _done
        nop
        jal mh_1p_hp_hud_
        nop
        // Handle the original stage/selected-character gate before scanning the live list.
        li t0, STAGE_FLAG
        lbu t1, 0x0(t0)
        ori t2, r0, 0xd
        bne t1, t2, _pending_revival
        nop
        li t0, K76_1P_SELECTED_CHARACTER
        lbu t1, 0x0(t0)
        ori t2, r0, 0xc
        bne t1, t2, _pending_revival
        nop
        lbu t3, -0x1(t0)
        OS.read_word(Global.p_struct_head, s0)
        _find_human_boss:
        beqz s0, _pending_revival
        nop
        lw t1, 0x8(s0)
        bne t1, t2, _next_fighter
        nop
        lbu t1, 0x23(s0)
        bnez t1, _next_fighter
        nop
        lbu t1, 0xd(s0)
        bne t1, t3, _next_fighter
        nop
        lw t1, 0x24(s0)
        ori t4, r0, 0xa
        bne t1, t4, _pending_revival
        nop
        lw a0, 0x4(s0)
        beqz a0, _pending_revival
        nop
        jal mh_refresh_target_
        nop
        lw a0, 0x4(s0)
        jal K76_BOSS_WAIT
        nop
        b _pending_revival
        nop
        _next_fighter:
        b _find_human_boss
        lw s0, 0x0(s0)
        _pending_revival:
        // Pending revival is consumed once its two-tick delay expires.
        li t0, mh_pending_revival_fighter
        lw s0, 0x0(t0)
        beqz s0, _done
        nop
        li t0, mh_pending_revival_ticks
        lw t1, 0x0(t0)
        beqz t1, _restore_pending
        nop
        addiu t1, t1, -0x1
        sw t1, 0x0(t0)
        bnez t1, _done
        nop
        _restore_pending:
        li t0, mh_pending_revival_fighter
        sw r0, 0x0(t0)
        li t0, mh_pending_revival_ticks
        sw r0, 0x0(t0)
        lw t1, 0x8(s0)
        ori t2, r0, 0xc
        bne t1, t2, _done
        nop
        lbu t1, 0x23(s0)
        bnez t1, _done
        nop
        li t1, K76_1P_SELECTED_CHARACTER
        lbu t2, 0x0(t1)
        ori t3, r0, 0xc
        bne t2, t3, _done
        nop
        lbu t2, -0x1(t1)
        lbu t3, 0xd(s0)
        bne t2, t3, _done
        nop
        lw a0, 0x4(s0)
        beqz a0, _done
        nop
        // Clear damage and motion before initializing the boss action.
        sw r0, 0x2c(s0)
        sw r0, 0x7f0(s0)
        sw r0, 0x7e4(s0)
        sw r0, 0x7e8(s0)
        sw r0, 0x48(s0)
        sw r0, 0x4c(s0)
        sw r0, 0x54(s0)
        sw r0, 0x58(s0)
        lhu t0, 0x18c(s0)
        andi t0, t0, 0xfffb
        sh t0, 0x18c(s0)
        jal mh_refresh_target_
        nop
        lw a0, 0x4(s0)
        jal K76_BOSS_WAIT
        nop
        // Restore all three saved position components to the current DObj.
        lw t2, 0x4(s0)
        beqz t2, _clear_motion
        nop
        lw t2, 0x74(t2)
        beqz t2, _clear_motion
        nop
        li t0, mh_pending_revival_position
        lw t1, 0x0(t0)
        sw t1, 0x1c(t2)
        lw t1, 0x4(t0)
        sw t1, 0x20(t2)
        lw t1, 0x8(t0)
        sw t1, 0x24(t2)
        _clear_motion:
        // Repeat the original post-action damage/motion reset.
        sw r0, 0x2c(s0)
        sw r0, 0x7f0(s0)
        sw r0, 0x7e4(s0)
        sw r0, 0x7e8(s0)
        sw r0, 0x48(s0)
        sw r0, 0x4c(s0)
        sw r0, 0x54(s0)
        sw r0, 0x58(s0)
        lhu t0, 0x18c(s0)
        andi t0, t0, 0xfffb
        sh t0, 0x18c(s0)
        _done:
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        jr ra
        nop
    }
    if pc() - mh_1p_revival_tick_ != 0x228 {
        error "K76 mh_1p_revival_tick_ size mismatch"
    }

    // Restore the boss character ID to the match record on the outro screen if the flag is set.
    scope mh_restore_outro_identity_: {
        li t0, mh_restore_outro_flag
        lw t1, 0x0(t0)
        beqz t1, _done
        nop
        OS.read_byte(Global.current_screen, t1)
        ori t2, r0, 0x30
        bne t1, t2, _done
        nop
        li t1, Global.match_info
        lw t1, 0x0(t1)
        beqz t1, _done
        nop
        ori t2, r0, 0xc
        sb t2, 0x23(t1)
        sw r0, 0x0(t0)
        _done:
        jr ra
        nop
    }
    if pc() - mh_restore_outro_identity_ != 0x50 {
        error "K76 mh_restore_outro_identity_ size mismatch"
    }

    // Clear pending 1P revival and HUD state; install the original callback and allocate the original auxiliary resource when requested.
    scope mh_setup_1p_callbacks_: {
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x1
        bne t0, t1, _done
        nop
        li t0, K76_1P_SELECTED_CHARACTER
        lbu t1, 0x0(t0)
        ori t2, r0, 0xc
        bne t1, t2, _done
        nop
        li t0, mh_pending_revival_fighter
        sw r0, 0x0(t0)
        li t0, mh_pending_revival_ticks
        sw r0, 0x0(t0)
        li t0, mh_1p_hud_resource
        sw r0, 0x0(t0)
        li t0, mh_1p_hud_original_sprite
        sw r0, 0x0(t0)
        li t0, mh_1p_hud_aux_sprite
        sw r0, 0x0(t0)
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        li t0, STAGE_FLAG
        lbu t1, 0x0(t0)
        ori t2, r0, 0xd
        bne t1, t2, _install_callback
        nop
        li a1, mh_1p_hud_resource
        jal Render.load_file_
        ori a0, r0, 0xa06
        _install_callback:
        addiu a0, r0, 0x3fc
        li a1, mh_1p_revival_tick_
        addiu a2, r0, 0xb
        jal Render.CREATE_OBJECT_
        lui a3, 0x8000
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        _done:
        jr ra
        nop
    }
    if pc() - mh_setup_1p_callbacks_ != 0xC0 {
        error "K76 mh_setup_1p_callbacks_ size mismatch"
    }

