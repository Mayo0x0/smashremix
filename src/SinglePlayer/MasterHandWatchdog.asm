    // Track CPU boss action and position by owner and port; arm the original recovery flag after 360 stationary callbacks.
    scope mh_cpu_stall_watch_: {
        beqz a0, _done
        nop
        lw t0, 0x84(a0)
        bgez t0, _done
        nop
        lbu t1, 0x23(t0)
        ori t2, r0, 0x1
        bne t1, t2, _done
        nop
        lw t1, 0x8(t0)
        ori t2, r0, 0xc
        bne t1, t2, _done
        nop
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, _done
        sll t1, t1, 0x2
        // Monitor only the original boss action range, excluding action 0xE4.
        lw t2, 0x24(t0)
        sltiu at, t2, 0xdd
        bnez at, _reset_watch
        nop
        ori at, r0, 0xe4
        beq t2, at, _reset_watch
        nop
        lw t3, 0x74(a0)
        beqz t3, _reset_watch
        nop
        lwc1 f0, 0x1c(t3)
        lwc1 f2, 0x20(t3)
        li t4, K76_MH_WATCH_OWNER
        addu t4, t4, t1
        lw t5, 0x0(t4)
        // A different GObj resets the watch state for that port.
        beq t5, a0, _check_action
        nop
        sw a0, 0x0(t4)
        li t6, K76_MH_WATCH_ACTION
        addu t6, t6, t1
        sw r0, 0x0(t6)
        li t6, K76_MH_WATCH_TICKS
        addu t6, t6, t1
        sw r0, 0x0(t6)
        li t6, K76_MH_WATCH_PENDING
        addu t6, t6, t1
        sw r0, 0x0(t6)
        _check_action:
        // When action is unchanged, compare both position axes against the original eight-unit tolerance.
        li t4, K76_MH_WATCH_ACTION
        addu t4, t4, t1
        lw t5, 0x0(t4)
        bne t5, t2, _action_changed
        nop
        li t6, K76_MH_WATCH_PENDING
        addu t6, t6, t1
        lw t7, 0x0(t6)
        bnez t7, _done
        nop
        li t6, K76_MH_WATCH_X
        addu t6, t6, t1
        lwc1 f4, 0x0(t6)
        sub.s f4, f0, f4
        abs.s f4, f4
        li t7, K76_MH_WATCH_Y
        addu t7, t7, t1
        lwc1 f6, 0x0(t7)
        sub.s f6, f2, f6
        abs.s f6, f6
        lui t8, 0x4100
        mtc1 t8, f8
        c.lt.s f4, f8
        nop
        bc1f _moved
        nop
        c.lt.s f6, f8
        nop
        bc1f _moved
        nop
        // Increment the stall counter; at 360 callbacks set the recovery request.
        li t6, K76_MH_WATCH_TICKS
        addu t6, t6, t1
        lw t7, 0x0(t6)
        addiu t7, t7, 0x1
        sw t7, 0x0(t6)
        sltiu at, t7, 0x168
        bnez at, _done
        nop
        li t6, K76_MH_WATCH_PENDING
        addu t6, t6, t1
        ori t7, r0, 0x1
        sw t7, 0x0(t6)
        b _done
        nop
        _moved:
        // Movement refreshes both stored coordinates and clears the counter.
        li t6, K76_MH_WATCH_X
        addu t6, t6, t1
        swc1 f0, 0x0(t6)
        li t6, K76_MH_WATCH_Y
        addu t6, t6, t1
        swc1 f2, 0x0(t6)
        li t6, K76_MH_WATCH_TICKS
        addu t6, t6, t1
        sw r0, 0x0(t6)
        b _done
        nop
        _action_changed:
        // A new action refreshes the watch state.
        sw t2, 0x0(t4)
        li t6, K76_MH_WATCH_X
        addu t6, t6, t1
        swc1 f0, 0x0(t6)
        li t6, K76_MH_WATCH_Y
        addu t6, t6, t1
        swc1 f2, 0x0(t6)
        li t6, K76_MH_WATCH_TICKS
        addu t6, t6, t1
        sw r0, 0x0(t6)
        li t6, K76_MH_WATCH_PENDING
        addu t6, t6, t1
        sw r0, 0x0(t6)
        b _done
        nop
        _reset_watch:
        li t3, K76_MH_WATCH_ACTION
        addu t3, t3, t1
        sw r0, 0x0(t3)
        li t3, K76_MH_WATCH_TICKS
        addu t3, t3, t1
        sw r0, 0x0(t3)
        li t3, K76_MH_WATCH_PENDING
        addu t3, t3, t1
        sw r0, 0x0(t3)
        _done:
        jr ra
        nop
    }
    if pc() - mh_cpu_stall_watch_ != 0x244 {
        error "K76 mh_cpu_stall_watch_ size mismatch"
    }

    // Consume the pending CPU recovery for the current owner and call the original boss action routine.
    scope mh_cpu_stall_recover_: {
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        beqz a0, _done
        nop
        lw t0, 0x84(a0)
        bgez t0, _done
        nop
        lbu t1, 0x23(t0)
        ori t2, r0, 0x1
        bne t1, t2, _done
        nop
        lbu t1, 0xd(t0)
        sltiu at, t1, 0x5
        beqz at, _done
        sll t1, t1, 0x2
        li t2, K76_MH_WATCH_OWNER
        addu t2, t2, t1
        lw t3, 0x0(t2)
        beq t3, a0, _check_pending
        nop
        sw a0, 0x0(t2)
        li t2, K76_MH_WATCH_PENDING
        addu t2, t2, t1
        sw r0, 0x0(t2)
        b _done
        nop
        _check_pending:
        // Recover only when the recorded owner matches and the flag is set.
        li t2, K76_MH_WATCH_PENDING
        addu t2, t2, t1
        lw t3, 0x0(t2)
        beqz t3, _done
        nop
        sw r0, 0x0(t2)
        li t2, K76_MH_WATCH_ACTION
        addu t2, t2, t1
        sw r0, 0x0(t2)
        li t2, K76_MH_WATCH_TICKS
        addu t2, t2, t1
        sw r0, 0x0(t2)
        jal K76_BOSS_WAIT
        lw a0, 0x10(sp)
        _done:
        lw a0, 0x10(sp)
        lw ra, 0x14(sp)
        addiu sp, sp, 0x18
        jr ra
        nop
    }
    if pc() - mh_cpu_stall_recover_ != 0xCC {
        error "K76 mh_cpu_stall_recover_ size mismatch"
    }

    // Walk active fighters on VS, training and 1P screens; update the original boss watchdog and target state.
    scope mh_update_live_bosses_: {
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x16
        beq t0, t1, _begin_list
        nop
        ori t1, r0, 0x36
        beq t0, t1, _begin_list
        nop
        ori t1, r0, 0x1
        bne t0, t1, _done
        nop
        _begin_list:
        OS.read_word(Global.p_struct_head, s0)
        _fighter_loop:
        beqz s0, _done
        nop
        lbu t0, 0x23(s0)
        sltiu at, t0, 0x2
        beqz at, _next_fighter
        nop
        lw t0, 0x8(s0)
        ori t1, r0, 0xc
        bne t0, t1, _next_fighter
        nop
        lb t0, 0x2b(s0)
        addiu t1, r0, -0x1
        beq t0, t1, _next_fighter
        nop
        lw a0, 0x4(s0)
        beqz a0, _next_fighter
        nop
        jal mh_cpu_stall_watch_
        nop
        jal mh_refresh_target_
        nop
        _next_fighter:
        b _fighter_loop
        lw s0, 0x0(s0)
        _done:
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        jr ra
        nop
    }
    if pc() - mh_update_live_bosses_ != 0xB0 {
        error "K76 mh_update_live_bosses_ size mismatch"
    }

