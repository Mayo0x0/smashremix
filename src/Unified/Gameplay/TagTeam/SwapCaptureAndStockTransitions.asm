    // Walk the fighter list and replace matching capture/target references.
    // a0 = previous fighter reference; a1 = replacement fighter reference.
    // Walk the native fighter list, updating matching links; preserve s0-s2 and ra.
    restore_capture_references_:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw s0, 0x28(sp)
        sw s1, 0x24(sp)
        sw s2, 0x20(sp)
        or s1, a0, r0
        or s2, a1, r0
        beqz s1, capture_reference_restore_frame
        nop
        beqz s2, capture_reference_restore_frame
        nop
        lui s0, ((Global.p_struct_head + 0x8000) >> 16)
        lw s0, Global.p_struct_head & 0xFFFF(s0)
    capture_reference_scan_fighter_loop:
        beqz s0, capture_reference_restore_frame
        nop
        lbu t0, 0x23(s0)
        sltiu t1, t0, 0x2
        beqz t1, capture_reference_next_fighter
        nop
        lw t0, 0x8(s0)
        ori t1, r0, 0xc
        bne t0, t1, capture_reference_next_fighter
        nop
        lb t0, 0x2b(s0)
        addiu t1, r0, -0x1
        beq t0, t1, capture_reference_next_fighter
        nop
        lw t0, 0xadc(s0)
        beqz t0, capture_reference_next_fighter
        nop
        lw t1, 0x0(t0)
        bne t1, s1, capture_reference_next_fighter
        nop
        sw s2, 0x0(t0)
        lw a0, 0x4(s0)
        beqz a0, capture_reference_next_fighter
        nop
        jal SinglePlayerModes.mh_refresh_target_
        nop
    capture_reference_next_fighter:
        b capture_reference_scan_fighter_loop
        lw s0, 0x0(s0)
    capture_reference_restore_frame:
        lw s2, 0x20(sp)
        lw s1, 0x24(sp)
        lw s0, 0x28(sp)
        lw ra, 0x2c(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - restore_capture_references_ != 0xBC {
        error "restore_capture_references_ recovered size changed"
    }

    // Per-port stock transition callback; consume pending replacement and re-enter the native stock path.
    // Gate on Tag Team mode and active match state before scanning the four native ports.
    // s0 is the current port. Invalid pending transitions clear only that port flag.
    tag_stock_transition_tick_:
        addiu sp, sp, -0x30
        sw ra, 0x4(sp)
        sw s0, 0x8(sp)
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x2
        bne t0, t1, stock_transition_restore_frame
        nop
        lui t0, ((Global.vs.game_status + 0x8000) >> 16)
        lb t0, Global.vs.game_status & 0xFFFF(t0)
        ori t1, r0, 0x1
        bne t0, t1, stock_transition_restore_frame
        ori s0, r0, 0x0
    stock_transition_scan_swap_flag:
        lui t0, (K76_SWAP_PORT_FLAG >> 16)
        ori t0, t0, (K76_SWAP_PORT_FLAG & 0xFFFF)
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        beqz t1, stock_transition_next_port
        nop
        lui t2, ((Global.vs.p1) >> 16)
        ori t2, t2, (Global.vs.p1 & 0xFFFF)
        ori t3, r0, Global.vs.P_DIFF
        multu s0, t3
        mflo t3
        addu t2, t2, t3
        lw a0, 0x58(t2)
        beqz a0, stock_transition_clear_invalid_swap_flag
        nop
        lw a1, 0x84(a0)
        beqz a1, stock_transition_clear_invalid_swap_flag
        nop
        lbu t4, 0xd(a1)
        bne t4, s0, stock_transition_clear_invalid_swap_flag
        nop
        lw t4, 0x8(a1)
        ori t5, r0, 0xc
        bne t4, t5, stock_transition_clear_invalid_swap_flag
        nop
        lbu t6, 0x14(a1)
        beqz t6, stock_transition_clear_invalid_swap_flag
        nop
        addiu t6, t6, -0x1
        sb t6, 0x14(a1)
        lui t7, ((Global.match_info + 0x8000) >> 16)
        lw t7, Global.match_info & 0xFFFF(t7)
        sll t8, s0, 0x3
        subu t8, t8, s0
        sll t8, t8, 0x2
        addu t8, t8, s0
        sll t8, t8, 0x2
        addu t7, t7, t8
        sb t6, 0x2b(t7)
        lw t8, 0x30(t7)
        addiu t8, t8, 0x1
        sw t8, 0x30(t7)
        lui t4, (K76_SWAP_REQUEST >> 16)
        ori t4, t4, (K76_SWAP_REQUEST & 0xFFFF)
        addu t4, t4, s0
        sb r0, 0x0(t4)
        lui t4, (K76_SWAP_HOLD_COUNT >> 16)
        ori t4, t4, (K76_SWAP_HOLD_COUNT & 0xFFFF)
        addu t4, t4, s0
        sb r0, 0x0(t4)
        lui t4, (K76_SWAP_COOLDOWN >> 16)
        ori t4, t4, (K76_SWAP_COOLDOWN & 0xFFFF)
        addu t4, t4, s0
        ori t5, r0, 0x3c
        sb t5, 0x0(t4)
        lui t4, (K76_SWAP_PORT_FLAG >> 16)
        ori t4, t4, (K76_SWAP_PORT_FLAG & 0xFFFF)
        addu t4, t4, s0
        sb r0, 0x0(t4)
        lui t4, ((TagTeam.tag_setup_boss_resume_native_entry + 16) >> 16)
        ori t4, t4, ((TagTeam.tag_setup_boss_resume_native_entry + 16) & 0xFFFF)
        ori t5, r0, 0x1
        sb t5, 0x0(t4)
        lui t4, ((K76TagSwapStorage.relation_lanes + 4) >> 16)
        ori t4, t4, ((K76TagSwapStorage.relation_lanes + 4) & 0xFFFF)
        addu t4, t4, s0
        ori t5, r0, 0x1
        sb t5, 0x0(t4)
        addiu sp, sp, -0x70
        sw at, 0x4(sp)
        sw v0, 0x8(sp)
        sw v1, 0xc(sp)
        sw a0, 0x10(sp)
        sw a1, 0x14(sp)
        sw a2, 0x18(sp)
        sw a3, 0x1c(sp)
        sw t0, 0x20(sp)
        sw t1, 0x24(sp)
        sw t2, 0x28(sp)
        sw t3, 0x2c(sp)
        sw t4, 0x30(sp)
        sw t5, 0x34(sp)
        sw t6, 0x38(sp)
        sw t7, 0x3c(sp)
        sw t8, 0x40(sp)
        sw t9, 0x44(sp)
        sw s0, 0x48(sp)
        sw s1, 0x4c(sp)
        sw s2, 0x50(sp)
        sw s3, 0x54(sp)
        sw s4, 0x58(sp)
        sw s5, 0x5c(sp)
        sw s6, 0x60(sp)
        sw s7, 0x64(sp)
        sw s8, 0x68(sp)
        sw ra, 0x6c(sp)
        jal Global.native_entry.camera.boss_camera_expanded_update
        nop
        lw at, 0x4(sp)
        lw v0, 0x8(sp)
        lw v1, 0xc(sp)
        lw a0, 0x10(sp)
        lw a1, 0x14(sp)
        lw a2, 0x18(sp)
        lw a3, 0x1c(sp)
        lw t0, 0x20(sp)
        lw t1, 0x24(sp)
        lw t2, 0x28(sp)
        lw t3, 0x2c(sp)
        lw t4, 0x30(sp)
        lw t5, 0x34(sp)
        lw t6, 0x38(sp)
        lw t7, 0x3c(sp)
        lw t8, 0x40(sp)
        lw t9, 0x44(sp)
        lw s0, 0x48(sp)
        lw s1, 0x4c(sp)
        lw s2, 0x50(sp)
        lw s3, 0x54(sp)
        lw s4, 0x58(sp)
        lw s5, 0x5c(sp)
        lw s6, 0x60(sp)
        lw s7, 0x64(sp)
        lw s8, 0x68(sp)
        lw ra, 0x6c(sp)
        addiu sp, sp, 0x70
        jal Global.native_entry.fighter.rebirth_down_set_status
        nop
        b stock_transition_restore_frame
        nop
    stock_transition_clear_invalid_swap_flag:
        lui t0, (K76_SWAP_PORT_FLAG >> 16)
        ori t0, t0, (K76_SWAP_PORT_FLAG & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
    stock_transition_next_port:
        addiu s0, s0, 0x1
        sltiu t0, s0, 0x4
        bnez t0, stock_transition_scan_swap_flag
        nop
    stock_transition_restore_frame:
        lw ra, 0x4(sp)
        lw s0, 0x8(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - tag_stock_transition_tick_ != 0x26C {
        error "tag_stock_transition_tick_ recovered size changed"
    }

