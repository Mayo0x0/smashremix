    // Native Master Hand stamina hook, with K76 playable-boss HP/stock handling.
    scope master_hand_: {
        OS.patch_start(0x61B8C, 0x800E638C)
        j       master_hand_
        addiu   at, r0, REMIX_1P_ID
        _return:
        OS.patch_end()

        li t5, singleplayer_mode_flag
        lw t5, 0x0(t5)
        bne t5, at, _check_boss
        lw t5, 0x8(s0)
        addiu at, r0, 0x35
        bne t5, at, _check_boss
        nop
        lbu t5, 0xc(s0)
        addiu at, r0, 0x3
        beq t5, at, _return_boss
        lw t5, 0x8(s0)
        _check_boss:
        addiu at, r0, 0xc
        bne t5, at, _return_normal
        nop
        _end:
        // Dispatch playable boss stamina by game screen; other screens retain the native boss routine.
        li at, Global.current_screen
        lbu at, 0x0(at)
        ori t5, r0, 0x16
        if {defined MH_1P_TRAINING_ONLY} {
            beq at, t5, _return_boss // standalone: retain master VS stamina
        } else {
            beq at, t5, _vs_hp
        }
        nop
        ori t5, r0, 0x36
        beq at, t5, _training_hp
        nop
        ori t5, r0, 0x1
        bne at, t5, _return_boss
        nop
        // The 1P playable boss path applies only to the human fighter.
        lbu t6, 0x23(s0)
        bnez t6, _return_boss
        nop
        // Check pending damage and the existing 300 HP threshold.
        lw at, 0x2c(s0)
        lw t6, 0x7f0(s0)
        blez t6, _return_boss
        nop
        addu at, at, t6
        slti t6, at, 0x12c
        bnez t6, _return_boss
        nop
        // Use the original match record stride (0x74) to locate the stock byte.
        OS.read_word(Global.match_info, t4)
        lbu t5, 0xd(s0)
        sll t6, t5, 0x3
        subu t6, t6, t5
        sll t6, t6, 0x2
        addu t6, t6, t5
        sll t6, t6, 0x2
        addu t6, t6, t4
        lb t4, 0x2b(t6)
        blez t4, _1p_no_reserve
        nop
        // Consume a reserve stock and clear damage; defer position restoration to the callback.
        addiu t4, t4, -0x1
        sb t4, 0x2b(t6)
        sw r0, 0x2c(s0)
        sw r0, 0x7f0(s0)
        sw r0, 0x7e4(s0)
        sw r0, 0x7e8(s0)
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        jal mh_queue_1p_revival_
        or a0, s0, r0
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        j _return_normal
        or at, r0, r0
        _1p_no_reserve:
        sw r0, 0x7f0(s0)
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        jal Global.native.ko_bottom_blastzone_
        lw a0, 0x4(s0)
        jal mh_queue_1p_revival_
        or a0, s0, r0
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        j _return_normal
        nop
        _training_hp:
        // Training uses the existing 310 threshold and clears accumulated damage.
        lw at, 0x2c(s0)
        lw t6, 0x7f0(s0)
        blez t6, _return_boss
        nop
        addu at, at, t6
        slti t6, at, 0x136
        bnez t6, _return_boss
        nop
        sw r0, 0x2c(s0)
        sw r0, 0x7f0(s0)
        sw r0, 0x7e4(s0)
        sw r0, 0x7e8(s0)
        j _return_boss
        nop
        if !{defined MH_1P_TRAINING_ONLY} {
        _vs_hp:
        // If this VS boss is already eliminated, suppress additional damage and retain its collision state.
        lbu t5, 0xd(s0)
        li at, K76_MH_VS_ELIMINATED
        addu at, at, t5
        lbu t6, 0x0(at)
        beqz t6, _vs_check_owner
        nop
        sw r0, 0x7f0(s0)
        sw r0, 0x7e4(s0)
        sw r0, 0x7e8(s0)
        ori t6, r0, 0x3
        sb t6, 0x5bb(s0)
        j _return_normal
        nop
        _vs_check_owner:
        // Detect a newly constructed boss owner and reset the pending elimination port.
        sll t6, t5, 0x2
        li at, K76_MH_VS_OWNER
        addu at, at, t6
        lw t6, 0x0(at)
        beq t6, s0, _vs_check_damage
        nop
        sw s0, 0x0(at)
        li t6, mh_pending_elimination_port
        sb r0, 0x0(t6)
        _vs_check_damage:
        // Wait until damage reaches the original VS threshold.
        lw at, 0x2c(s0)
        lw t6, 0x7f0(s0)
        blez t6, _return_boss
        nop
        addu at, at, t6
        slti t6, at, 0x136
        bnez t6, _return_boss
        nop
        // Use the existing Tag mode selector; preserve its original value test.
        lui t6, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t6, VsRemixMenu.vs_mode_flag & 0xFFFF(t6)
        ori at, r0, 0x2
        bne t6, at, _vs_stock_mode
        nop
        // Tag path: if a reserve remains, invoke the original roster transition helper.
        lbu t6, 0x14(s0)
        beqz t6, _vs_final_stock
        nop
        OS.save_registers()
        jal K76_TAG_ROSTER_TRANSITION
        or a0, s0, r0
        OS.restore_registers()
        // Preserve the original per-port state writes after roster transition.
        lui at, (Size.state_table >> 16)
        ori at, at, (Size.state_table & 0xFFFF)
        addu at, at, t5
        ori t6, r0, 0x1
        sb t6, 0x0(at)
        sw r0, 0x7f0(s0)
        sw r0, 0x7e4(s0)
        sw r0, 0x7e8(s0)
        ori t6, r0, 0x3
        sb t6, 0x5bb(s0)
        lbu t6, 0x23(s0)
        ori at, r0, 0x1
        bne t6, at, _vs_tag_finish
        nop
        lui at, ((Size.multiplier_table + 8) >> 16)
        ori at, at, ((Size.multiplier_table + 8) & 0xFFFF)
        addu at, at, t5
        sb r0, 0x0(at)
        lui at, ((Size.multiplier_table + 12) >> 16)
        ori at, at, ((Size.multiplier_table + 12) & 0xFFFF)
        addu at, at, t5
        sb r0, 0x0(at)
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        lw a0, 0x4(s0)
        beqz a0, _vs_restore_human_action
        nop
        jal mh_refresh_target_
        nop
        lw s0, 0x18(sp)
        jal K76_BOSS_WAIT
        lw a0, 0x4(s0)
        _vs_restore_human_action:
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        ori t6, r0, 0x3
        sb t6, 0x5bb(s0)
        _vs_tag_finish:
        j _return_normal
        nop
        _vs_stock_mode:
        // Ordinary stock path uses the boss-owned reserve count.
        li at, K76_MH_VS_RESERVES
        addu at, at, t5
        lbu t6, 0x0(at)
        beqz t6, _vs_final_stock
        nop
        OS.save_registers()
        jal K76_TAG_ROSTER_TRANSITION
        or a0, s0, r0
        OS.restore_registers()
        addiu t6, t6, -0x1
        sb t6, 0x0(at)
        sw r0, 0x2c(s0)
        sw r0, 0x7f0(s0)
        sw r0, 0x7e4(s0)
        sw r0, 0x7e8(s0)
        OS.read_word(Global.match_info, at)
        lbu t5, 0xd(s0)
        sll t6, t5, 0x3
        subu t6, t6, t5
        sll t6, t6, 0x2
        addu t6, t6, t5
        sll t6, t6, 0x2
        addu t6, t6, at
        li at, K76_MH_VS_RESERVES
        addu at, at, t5
        lbu at, 0x0(at)
        sb at, 0x2b(t6)
        j _return_boss
        nop
        _vs_final_stock:
        // Last reserve exhausted: mark the match stock byte and invoke the original death path.
        OS.read_word(Global.match_info, at)
        lbu t5, 0xd(s0)
        sll t6, t5, 0x3
        subu t6, t6, t5
        sll t6, t6, 0x2
        addu t6, t6, t5
        sll t6, t6, 0x2
        addu t6, t6, at
        addiu at, r0, -0x1
        sb at, 0x2b(t6)
        sw r0, 0x7f0(s0)
        li at, mh_pending_elimination_port
        lbu t6, 0xd(s0)
        addiu t6, t6, 0x1
        sb t6, 0x0(at)
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        lw a0, 0x4(s0)
        jal Global.native_entry.boss.final_stock_native_call
        nop
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        }
        _return_normal:
        j _return
        nop
        _return_boss:
        j Global.native_entry.boss.final_stock_boss_path
        nop
    }
    if !{defined MH_1P_TRAINING_ONLY} {
        if pc() - master_hand_ != 0x558 {
            error "K76 master_hand_ size mismatch"
        }
    }

