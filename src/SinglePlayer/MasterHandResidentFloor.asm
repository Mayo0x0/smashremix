// Existing K76 resident source; emitted in the original layout order.
scope K76BossResidentFloor {
    // Master Hand floor-limit and constructor/callback dispatch paths; retains the original scene, fighter and port tests.
    OS.align(32) // preserve verified original alignment
    // a0 = fighter object; reject absent records, wrong fighter type, or wrong state.
    // For eligible bosses, compare the position Y with the native stage lower bound.
    boss_floor_and_constructor_hooks_:
        beqz a0, return_floor_hook
        nop
        lw t4, 0x84(a0)
        bgez t4, return_floor_hook
        nop
        lbu t5, 0x23(t4)
        ori t6, r0, 0x1
        bne t5, t6, return_floor_hook
        nop
        lw t5, 0x8(t4)
        ori t6, r0, 0xc
        bne t5, t6, return_floor_hook
        nop
        lw t5, 0x74(a0)
        beqz t5, return_floor_hook
        nop
        lui t6, 0x8013
        lw t6, 0x1300(t6)
        lh t7, 0x76(t6)
        mtc1 t7, f0
        cvt.s.w f0, f0
        lwc1 f2, 0x20(t5)
        c.le.s f2, f0
        nop
        bc1f return_floor_hook
        nop
        b boss_floor_owner_record
        nop
    // Replay the existing constructor prologue and refresh target/watchdog before resuming.
    boss_1p_constructor_entry:
        addiu sp, sp, -0x50
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        or s0, a0, r0
        jal SinglePlayerModes.mh_refresh_target_
        or a0, s0, r0
        jal SinglePlayerModes.mh_cpu_stall_recover_
        or a0, s0, r0
        lw a3, 0x84(s0)
        j Global.native_entry.boss.one_player_constructor_resume
        nop
    boss_1p_action_dispatch:
        lui t0, ((Global.current_screen + 0x8000) >> 16)
        lb t0, Global.current_screen & 0xFFFF(t0)
        ori t1, r0, 0x16
        bne t0, t1, continue_native_action_dispatch
        lw t0, 0x84(a0)
        beqz t0, continue_native_action_dispatch
        ori t2, r0, 0xc
        lw t1, 0x8(t0)
        bne t1, t2, continue_native_action_dispatch
        nop
        j Global.native_entry.boss.action_dispatch_boss_path
        nop
    continue_native_action_dispatch:
        j Global.native_entry.boss.action_dispatch_native_path
        nop
    // Record the eligible object in its existing five-port owner lane.
    boss_floor_owner_record:
        lbu t6, 0xd(t4)
        sltiu at, t6, 0x5
        beqz at, return_floor_hook
        sll t6, t6, 0x2
        lui t7, (SinglePlayerModes.K76_MH_WATCH_PENDING >> 16)
        ori t7, t7, (SinglePlayerModes.K76_MH_WATCH_PENDING & 0xFFFF)
        addu t7, t7, t6
        ori t8, r0, 0x1
        sw t8, 0x0(t7)
        lui t7, (SinglePlayerModes.K76_MH_WATCH_OWNER >> 16)
        ori t7, t7, (SinglePlayerModes.K76_MH_WATCH_OWNER & 0xFFFF)
        addu t7, t7, t6
        sw a0, 0x0(t7)
        nop
    return_floor_hook:
        jr ra
        nop
    if pc() - boss_floor_and_constructor_hooks_ != 0x114 {
        error "boss_floor_and_constructor_hooks_ recovered size changed"
    }

}
