    one_player_boss_and_match_continuations_:
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        sd ra, -0x1(ra)
        nop
        lui t6, ((Global.current_screen + 0x8000) >> 16)
        lb t6, Global.current_screen & 0xFFFF(t6)
        ori t7, r0, 0x16
        beq t6, t7, one_player_boss_check_fighter
        nop
        ori t7, r0, 0x36
        bne t6, t7, K76TagStockIcons.stock_icon_dispatch_
        or t7, r0, r0
    one_player_boss_check_fighter:
        lw t0, 0x84(a0)
        beqz t0, one_player_boss_return
        nop
        lw t1, 0x74(a0)
        beqz t1, one_player_boss_missing_object_resume
        nop
        lbu t6, 0xd(t0)
        sll t6, t6, 0x2
        lui t2, ((DKInitialStockBridge.call_ + 0x30) >> 16)
        ori t2, t2, ((DKInitialStockBridge.call_ + 0x30) & 0xFFFF)
        addu t2, t2, t6
        lui t3, ((DKInitialStockBridge.call_ + 0x44) >> 16)
        ori t3, t3, ((DKInitialStockBridge.call_ + 0x44) & 0xFFFF)
        addu t3, t3, t6
        lw t5, 0x1c(t0)
        bnez t5, one_player_boss_consume_reserve
        nop
        sw r0, 0x0(t2)
        sw r0, 0x0(t3)
        lui t8, ((DKInitialStockBridge.call_ + 0x58) >> 16)
        ori t8, t8, ((DKInitialStockBridge.call_ + 0x58) & 0xFFFF)
        addu t8, t8, t6
        lw t9, 0x20(t1)
        sw t9, 0x0(t8)
    one_player_boss_consume_reserve:
        lw t4, 0x0(t2)
        blez t4, one_player_boss_check_revival_state
        nop
        sw r0, 0x4c(t0)
        addiu t4, t4, -0x1
        sw t4, 0x0(t2)
        bnez t4, one_player_boss_return
        nop
        sw r0, 0x0(t3)
        j Global.native_entry.boss.revival_record_initialized_resume
        nop
    one_player_boss_check_revival_state:
        lw t4, 0x0(t3)
        bnez t4, one_player_boss_advance_revival_counter
        nop
        lui t8, ((DKInitialStockBridge.call_ + 0x58) >> 16)
        ori t8, t8, ((DKInitialStockBridge.call_ + 0x58) & 0xFFFF)
        addu t8, t8, t6
        lw t9, 0x20(t1)
        sw t9, 0x0(t8)
    one_player_boss_advance_revival_counter:
        lui t6, 0xc3c8
        sw t6, 0x4c(t0)
        addiu t4, t4, 0x1
        sw t4, 0x0(t3)
        slti t7, t4, 0xe
        bnez t7, one_player_boss_return
        nop
        b one_player_boss_advance_wait_counter
        nop
    one_player_boss_advance_wait_counter:
        lui t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x2C) >> 16)
        ori t7, t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x2C) & 0xFFFF)
        lw t6, 0x0(t7)
        addiu t6, t6, 0x1
        sw t6, 0x0(t7)
        lbu t6, 0xd(t0)
        sll t6, t6, 0x2
        lui t7, ((DKInitialStockBridge.call_ + 0x58) >> 16)
        ori t7, t7, ((DKInitialStockBridge.call_ + 0x58) & 0xFFFF)
        addu t7, t7, t6
        lw t8, 0x0(t7)
        sw t8, 0x20(t1)
        b one_player_boss_complete_revival
        nop
    one_player_boss_complete_revival:
        sw r0, 0x4c(t0)
        sw r0, 0x0(t3)
        addiu sp, sp, -0x10
        sw ra, 0xc(sp)
        jal one_player_boss_restore_object_state
        nop
        lw ra, 0xc(sp)
        addiu sp, sp, 0x10
        addiu t4, r0, 0x4
        sw t4, 0x0(t2)
        b one_player_boss_return
        nop
        sw r0, 0x0(t2)
        sw r0, 0x0(t3)
    one_player_boss_missing_object_resume:
        sw r0, 0x4c(t0)
        j Global.native_entry.boss.revival_clear_resume
        nop
    one_player_boss_return:
        jr ra
        nop
        lui t6, ((Global.current_screen + 0x8000) >> 16)
        lb t6, Global.current_screen & 0xFFFF(t6)
        ori t7, r0, 0x16
        beq t6, t7, one_player_boss_deferred_revival_entry
        nop
        ori t7, r0, 0x36
        bne t6, t7, K76TagStockIcons.stock_icon_dispatch_
        addiu t7, r0, 0x1
    one_player_boss_deferred_revival_entry:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw s0, 0x28(sp)
        sw s1, 0x24(sp)
        sw s2, 0x20(sp)
        or s0, a0, r0
        beqz s0, one_player_boss_restore_revival_frame
        nop
        lw s1, 0x84(s0)
        beqz s1, one_player_boss_restore_revival_frame
        nop
        lbu t6, 0xd(s1)
        sll t6, t6, 0x2
        lui s2, ((DKInitialStockBridge.call_ + 0x30) >> 16)
        ori s2, s2, ((DKInitialStockBridge.call_ + 0x30) & 0xFFFF)
        addu s2, s2, t6
        lw t7, 0x0(s2)
        bgtz t7, one_player_boss_restore_revival_frame
        nop
        or a0, s0, r0
        jal Global.native_entry.boss.deferred_revival_native_check
        nop
        beqz v0, one_player_boss_restore_revival_frame
        nop
        lui t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x28) >> 16)
        ori t7, t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x28) & 0xFFFF)
        lw t6, 0x0(t7)
        addiu t6, t6, 0x1
        sw t6, 0x0(t7)
        lui t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x30) >> 16)
        ori t7, t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x30) & 0xFFFF)
        lw t6, 0xec(s1)
        sw t6, 0x0(t7)
        lui t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x34) >> 16)
        ori t7, t7, ((SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x34) & 0xFFFF)
        lw t6, 0x74(s0)
        beqz t6, one_player_boss_reset_damage_and_revive
        nop
        lw t8, 0x20(t6)
        sw t8, 0x0(t7)
    one_player_boss_reset_damage_and_revive:
        sw r0, 0x4c(s1)
        or t0, s1, r0
        lw t1, 0x74(s0)
        jal one_player_boss_restore_object_state
        nop
        addiu t7, r0, 0x4
        sw t7, 0x0(s2)
    one_player_boss_restore_revival_frame:
        lw s2, 0x20(sp)
        lw s1, 0x24(sp)
        lw s0, 0x28(sp)
        lw ra, 0x2c(sp)
        jr ra
        addiu sp, sp, 0x30
        j Global.native_entry.boss.deferred_revival_resume
        nop
    one_player_boss_restore_object_state:
        addiu sp, sp, -0x10
        sw ra, 0xc(sp)
        beqz t0, one_player_boss_restore_object_return
        nop
        beqz t1, one_player_boss_restore_object_return
        nop
        lw t6, 0xadc(t0)
        beqz t6, one_player_boss_restore_object_return
        nop
        lw t7, 0x0(t6)
        beqz t7, one_player_boss_restore_object_return
        nop
        lw t8, 0x74(t7)
        beqz t8, one_player_boss_restore_object_return
        nop
        lw t9, 0x294(t0)
        beqz t9, one_player_boss_restore_object_return
        nop
        sw r0, 0x29c(t0)
        sw t1, 0x2a8(t0)
        lwc1 f0, 0x1c(t8)
        lwc1 f2, 0x1c(t1)
        sub.s f4, f0, f2
        swc1 f4, 0x2ac(t0)
        lwc1 f0, 0x20(t8)
        lui t9, 0x42c8
        mtc1 t9, f2
        add.s f4, f0, f2
        lwc1 f6, 0x20(t1)
        sub.s f8, f4, f6
        swc1 f8, 0x2b0(t0)
        sw r0, 0x2b4(t0)
        lui t9, 0x437a
        sw t9, 0x2b8(t0)
        addiu t9, r0, 0x1
        sw t9, 0x294(t0)
        lbu t5, 0x18c(t0)
        ori t5, t5, 0x80
        sb t5, 0x18c(t0)
    one_player_boss_restore_object_return:
        lw ra, 0xc(sp)
        jr ra
        addiu sp, sp, 0x10
    if pc() - one_player_boss_and_match_continuations_ != 0x350 {
        error "one_player_boss_and_match_continuations_ recovered size changed"
    }

