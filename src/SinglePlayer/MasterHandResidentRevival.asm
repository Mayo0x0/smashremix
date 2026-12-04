// Existing K76 resident source; emitted in the original layout order.
scope K76BossResidentRevival {
    // Existing Master Hand revival tick using per-port owner/timer state and native 1P progress continuation.
    fill 0x20, 0
    legacy_match_context_word: // existing K76 zero-filled storage
    fill 0x4, 0
    // a0 = fighter object; its +0x84 record supplies the port byte.
    // This routine runs only in the original 0x16/0x36 scene paths.
    // The legacy owner, counters and position arrays overlap other emitted code.
    // Do not reserve new storage here: that would no longer reproduce K76.
    boss_revival_tick_:
        lui t6, ((Global.current_screen + 0x8000) >> 16)
        lb t6, Global.current_screen & 0xFFFF(t6)
        ori t7, r0, 0x16
        beq t6, t7, check_revival_owner
        nop
        ori t7, r0, 0x36
        bne t6, t7, boss_revival_native_fallback
        or t7, r0, r0
    check_revival_owner:
        lw t0, 0x84(a0)
        bgez t0, return_revival_tick
        nop
        lbu t5, 0xd(t0)
        sltiu at, t5, 0x5
        beqz at, return_revival_tick
        sll t6, t5, 0x2
        lui t2, ((DKInitialStockBridge.call_ + 0x30) >> 16)
        ori t2, t2, ((DKInitialStockBridge.call_ + 0x30) & 0xFFFF)
        addu t2, t2, t6
        lui t3, ((DKInitialStockBridge.call_ + 0x44) >> 16)
        ori t3, t3, ((DKInitialStockBridge.call_ + 0x44) & 0xFFFF)
        addu t3, t3, t6
        lw t1, 0x74(a0)
        beqz t1, clear_revival_record_and_continue
        nop
        lui t8, ((DKInitialStockBridge._finish + 12) >> 16)
        ori t8, t8, ((DKInitialStockBridge._finish + 12) & 0xFFFF)
        addu t8, t8, t6
        lw t7, 0x0(t8)
        bne t7, a0, initialize_revival_record
        nop
        lui t9, ((DKInitialStockBridge._finish + 32) >> 16)
        ori t9, t9, ((DKInitialStockBridge._finish + 32) & 0xFFFF)
        addu t9, t9, t6
        lw t7, 0x0(t9)
        bnez t7, tick_revival_delay
        nop
    // Record a new owner, reset the two counters, and save its current Y coordinate.
    initialize_revival_record:
        sw a0, 0x0(t8)
        lui t9, ((DKInitialStockBridge._finish + 32) >> 16)
        ori t9, t9, ((DKInitialStockBridge._finish + 32) & 0xFFFF)
        addu t9, t9, t6
        ori t7, r0, 0x1
        sw t7, 0x0(t9)
        sw r0, 0x0(t2)
        sw r0, 0x0(t3)
        lui t8, ((DKInitialStockBridge.call_ + 0x58) >> 16)
        ori t8, t8, ((DKInitialStockBridge.call_ + 0x58) & 0xFFFF)
        addu t8, t8, t6
        lw t7, 0x20(t1)
        sw t7, 0x0(t8)
        lui t8, ((K76BossResidentRevival.legacy_match_context_word) >> 16)
        ori t8, t8, ((K76BossResidentRevival.legacy_match_context_word) & 0xFFFF)
        lw t7, 0x0(t8)
        addiu t7, t7, 0x1
        sw t7, 0x0(t8)
    // During the delay, clear the fighter field and count down to native continuation.
    tick_revival_delay:
        lw t4, 0x0(t2)
        blez t4, tick_revival_position_hold
        nop
        sw r0, 0x4c(t0)
        addiu t4, t4, -0x1
        sw t4, 0x0(t2)
        bnez t4, return_revival_tick
        nop
        sw r0, 0x0(t3)
        lui t8, ((DKInitialStockBridge._finish + 32) >> 16)
        ori t8, t8, ((DKInitialStockBridge._finish + 32) & 0xFFFF)
        addu t8, t8, t6
        sw r0, 0x0(t8)
        j Global.native_entry.boss.revival_record_initialized_resume
        nop
    // Maintain the original temporary field value until 14 callbacks have elapsed.
    // Restore the saved coordinate, call the existing callback and arm a four-tick delay.
    tick_revival_position_hold:
        lw t4, 0x0(t3)
        lui t7, 0xc3c8
        sw t7, 0x4c(t0)
        addiu t4, t4, 0x1
        sw t4, 0x0(t3)
        slti t7, t4, 0xe
        bnez t7, return_revival_tick
        nop
        lui t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x2C) >> 16)
        ori t7, t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x2C) & 0xFFFF)
        lw t5, 0x0(t7)
        addiu t5, t5, 0x1
        sw t5, 0x0(t7)
        lui t7, ((DKInitialStockBridge.call_ + 0x58) >> 16)
        ori t7, t7, ((DKInitialStockBridge.call_ + 0x58) & 0xFFFF)
        addu t7, t7, t6
        lw t8, 0x0(t7)
        sw t8, 0x20(t1)
        sw r0, 0x4c(t0)
        sw r0, 0x0(t3)
        addiu sp, sp, -0x10
        sw ra, 0xc(sp)
        jal SinglePlayerModes.one_player_boss_restore_object_state
        nop
        lw ra, 0xc(sp)
        addiu sp, sp, 0x10
        addiu t4, r0, 0x4
        sw t4, 0x0(t2)
        b return_revival_tick
        nop
        sw r0, 0x0(t2)
        sw r0, 0x0(t3)
        lui t8, ((DKInitialStockBridge._finish + 32) >> 16)
        ori t8, t8, ((DKInitialStockBridge._finish + 32) & 0xFFFF)
        addu t8, t8, t6
        sw r0, 0x0(t8)
    clear_revival_record_and_continue:
        lui t8, ((DKInitialStockBridge._finish + 32) >> 16)
        ori t8, t8, ((DKInitialStockBridge._finish + 32) & 0xFFFF)
        addu t8, t8, t6
        sw r0, 0x0(t8)
        sw r0, 0x4c(t0)
        j Global.native_entry.boss.revival_clear_resume
        nop
    return_revival_tick:
        jr ra
        nop
    boss_revival_native_fallback:
        j K76TagStockIcons.stock_icon_dispatch_
        nop
    if pc() - boss_revival_tick_ != 0x1D0 {
        error "boss_revival_tick_ recovered size changed"
    }

}
