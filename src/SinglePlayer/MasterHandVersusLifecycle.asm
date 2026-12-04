    // Reset existing match state and dispatch original mode setup.
    control_match_start_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        beqz v1, versus_match_start_resume
        nop
        lui t3, (SinglePlayerModes.mh_pending_elimination_port >> 16)
        ori t3, t3, (SinglePlayerModes.mh_pending_elimination_port & 0xFFFF)
        sb r0, 0x0(t3)
        lui t3, ((SinglePlayerModes.mh_pending_elimination_port + 1) >> 16)
        ori t3, t3, ((SinglePlayerModes.mh_pending_elimination_port + 1) & 0xFFFF)
        sb r0, 0x0(t3)
        lui t3, ((SinglePlayerModes.mh_pending_elimination_port + 2) >> 16)
        ori t3, t3, ((SinglePlayerModes.mh_pending_elimination_port + 2) & 0xFFFF)
        sb r0, 0x0(t3)
        lui t3, ((K76MasterHandState.vs_eliminated) >> 16)
        ori t3, t3, ((K76MasterHandState.vs_eliminated) & 0xFFFF)
        sw r0, 0x0(t3)
        sb r0, 0x4(t3)
        nop
        nop
        lui t3, ((SinglePlayerModes.mh_pending_elimination_port + 7) >> 16)
        ori t3, t3, ((SinglePlayerModes.mh_pending_elimination_port + 7) & 0xFFFF)
        sb r0, 0x0(t3)
        lui t3, ((SinglePlayerModes.mh_pending_elimination_port + 8) >> 16)
        ori t3, t3, ((SinglePlayerModes.mh_pending_elimination_port + 8) & 0xFFFF)
        sb r0, 0x0(t3)
        lui t3, ((SinglePlayerModes.mh_pending_elimination_port + 9) >> 16)
        ori t3, t3, ((SinglePlayerModes.mh_pending_elimination_port + 9) & 0xFFFF)
        sb r0, 0x0(t3)
        lui t3, ((SinglePlayerModes.mh_pending_elimination_port + 10) >> 16)
        ori t3, t3, ((SinglePlayerModes.mh_pending_elimination_port + 10) & 0xFFFF)
        sb r0, 0x0(t3)
        lui t3, ((K76MasterHandState.vs_owner) >> 16)
        ori t3, t3, ((K76MasterHandState.vs_owner) & 0xFFFF)
        sd r0, 0x0(t3)
        sd r0, 0x8(t3)
        sw r0, 0x10(t3)
        nop
        lui t4, ((Global.vs.stocks) >> 16)
        ori t4, t4, (Global.vs.stocks & 0xFFFF)
        lbu t4, 0x0(t4)
        lui t5, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t5, VsRemixMenu.vs_mode_flag & 0xFFFF(t5)
        ori t6, r0, 0x2
        bne t5, t6, versus_initialize_boss_reserves
        nop
        or t4, r0, r0
    versus_initialize_boss_reserves:
        lui t3, ((K76MasterHandState.vs_reserves) >> 16)
        ori t3, t3, ((K76MasterHandState.vs_reserves) & 0xFFFF)
        sb t4, 0x0(t3)
        sb t4, 0x1(t3)
        sb t4, 0x2(t3)
        sb t4, 0x3(t3)
        sb t4, 0x4(t3)
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        beq t0, t6, versus_check_tag_roster
        ori t3, r0, 0x4
        bne t0, t3, versus_match_start_resume
        nop
        jal Smashketball.css.prevent_start_unless_two_teams_
        nop
        b versus_match_start_resume
        nop
    versus_check_tag_roster:
        jal TagTeam.css.prevent_start_with_empty_slots_
        nop
    versus_match_start_resume:
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        j VsRemixMenu.control_match_start_._return
        or v0, v1, r0
    if pc() - control_match_start_ != 0x114 {
        error "control_match_start_ recovered size changed"
    }

    // Existing match initialization and state ownership callback.
    match_start_state_bridge_:
        lui at, (SinglePlayerModes.mh_pending_elimination_port >> 16)
        ori at, at, (SinglePlayerModes.mh_pending_elimination_port & 0xFFFF)
        lbu t3, 0x0(at)
        beqz t3, match_end_and_mode_continuations_
        nop
        sb r0, 0x0(at)
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 1) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 1) & 0xFFFF)
        sb t3, 0x0(t4)
        addiu t3, t3, -0x1
        lui t4, ((Global.match_info + 0x8000) >> 16)
        lw t4, Global.match_info & 0xFFFF(t4)
        sll t5, t3, 0x3
        subu t5, t5, t3
        sll t5, t5, 0x2
        addu t5, t5, t3
        sll t5, t5, 0x2
        addu t4, t4, t5
        addiu t5, r0, -0x1
        sb t5, 0x2b(t4)
        lui t5, ((Global.vs.stocks + 0x8000) >> 16)
        lb t5, Global.vs.stocks & 0xFFFF(t5)
        addiu t5, t5, 0x1
        sw t5, 0x30(t4)
        lui t4, ((Global.match_info + 0x8000) >> 16)
        lw t4, Global.match_info & 0xFFFF(t4)
        ori t5, r0, 0x0
        ori t6, r0, 0x0
        ori t7, r0, 0x0
        lui t8, ((Global.vs.teams + 0x8000) >> 16)
        lb t8, Global.vs.teams & 0xFFFF(t8)
    versus_count_start_active_port:
        beq t5, t3, versus_advance_start_port
        nop
        lbu t9, 0x22(t4)
        sltiu at, t9, 0x2
        beqz at, versus_advance_start_port
        nop
        lb t9, 0x2b(t4)
        bltz t9, versus_advance_start_port
        nop
        beqz t8, versus_increment_start_active_count
        nop
        lbu t9, 0x24(t4)
        ori at, r0, 0x1
        sllv at, at, t9
        and t9, t7, at
        bnez t9, versus_advance_start_port
        nop
        or t7, t7, at
    versus_increment_start_active_count:
        addiu t6, t6, 0x1
    versus_advance_start_port:
        addiu t5, t5, 0x1
        addiu t4, t4, 0x74
        slti at, t5, 0x4
        bnez at, versus_count_start_active_port
        nop
        addiu t6, t6, 0x1
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 2) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 2) & 0xFFFF)
        sb t6, 0x0(t4)
        lui t4, ((K76MasterHandState.vs_eliminated) >> 16)
        ori t4, t4, ((K76MasterHandState.vs_eliminated) & 0xFFFF)
        addu t4, t4, t3
        sb t6, 0x0(t4)
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 7) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 7) & 0xFFFF)
        ori t5, r0, 0x2
        sb t5, 0x0(t4)
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 8) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 8) & 0xFFFF)
        sb r0, 0x0(t4)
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
    if pc() - match_start_state_bridge_ != 0x200 {
        error "match_start_state_bridge_ recovered size changed"
    }

    // Existing match end and stock-state control paths and native continuations.
    match_end_and_mode_continuations_:
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 1) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 1) & 0xFFFF)
        lbu t3, 0x0(t4)
        beqz t3, check_match_end_
        nop
        addiu t3, t3, -0x1
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 8) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 8) & 0xFFFF)
        lbu t5, 0x0(t4)
        bnez t5, versus_reload_pending_fighter_list
        nop
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 7) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 7) & 0xFFFF)
        lbu t5, 0x0(t4)
        beqz t5, versus_load_elimination_fighter_list
        nop
        addiu t5, t5, -0x1
        sb t5, 0x0(t4)
        b versus_reload_pending_fighter_list
        nop
    versus_load_elimination_fighter_list:
        lui t4, ((Global.p_struct_head + 0x8000) >> 16)
        lw t4, Global.p_struct_head & 0xFFFF(t4)
    versus_scan_elimination_fighter_list:
        beqz t4, versus_reload_pending_fighter_list
        nop
        lbu t5, 0xd(t4)
        beq t5, t3, versus_set_pending_eliminated_fighter
        nop
        b versus_scan_elimination_fighter_list
        lw t4, 0x0(t4)
    versus_set_pending_eliminated_fighter:
        ori t5, r0, 0x5
        sb t5, 0x23(t4)
        lb t6, 0x2b(t4)
        addiu t7, r0, -0x1
        bne t6, t7, versus_configure_eliminated_state
        nop
        ori t5, r0, 0x2
        sb t5, 0x22(t4)
        ori t5, r0, 0x2
        sw t5, 0x24(t4)
    versus_configure_eliminated_state:
        ori t5, r0, 0x3
        sb t5, 0x5bb(t4)
        lui t5, 0x7fff
        ori t5, t5, 0xffff
        sw t5, 0x5a4(t4)
        lh t5, 0x18c(t4)
        ori t5, t5, 0x4
        sh t5, 0x18c(t4)
        sw r0, 0x48(t4)
        sw r0, 0x4c(t4)
        sw r0, 0x54(t4)
        sw r0, 0x58(t4)
        lw t5, 0x4(t4)
        beqz t5, versus_mark_elimination_processed
        nop
        ori t6, r0, 0x1
        sw t6, 0x7c(t5)
        or t7, t4, r0
        lui t6, ((Global.p_struct_head + 0x8000) >> 16)
        lw t6, Global.p_struct_head & 0xFFFF(t6)
    versus_scan_other_fighters:
        beqz t6, versus_hide_eliminated_fighter
        nop
        lbu t8, 0xd(t6)
        beq t8, t3, versus_advance_other_fighter
        nop
        lbu t8, 0x23(t6)
        ori t9, r0, 0x5
        beq t8, t9, versus_advance_other_fighter
        nop
        lw t8, 0x78(t6)
        beqz t8, versus_advance_other_fighter
        nop
        lw t9, 0x78(t7)
        beqz t9, versus_hide_eliminated_fighter
        nop
        lw at, 0x0(t8)
        sw at, 0x0(t9)
        lw at, 0x4(t8)
        sw at, 0x4(t9)
        lw at, 0x8(t8)
        sw at, 0x8(t9)
        b versus_hide_eliminated_fighter
        nop
    versus_advance_other_fighter:
        b versus_scan_other_fighters
        lw t6, 0x0(t6)
    versus_hide_eliminated_fighter:
        lbu t6, 0x191(t7)
        ori t6, t6, 0x1
        sb t6, 0x191(t7)
    versus_mark_elimination_processed:
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 8) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 8) & 0xFFFF)
        ori t5, r0, 0x1
        sb t5, 0x0(t4)
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 9) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 9) & 0xFFFF)
        ori t5, r0, 0x3c
        sb t5, 0x0(t4)
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 10) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 10) & 0xFFFF)
        sb r0, 0x0(t4)
    versus_reload_pending_fighter_list:
        lui t4, ((Global.p_struct_head + 0x8000) >> 16)
        lw t4, Global.p_struct_head & 0xFFFF(t4)
    versus_scan_pending_fighter_list:
        beqz t4, versus_check_removal_latch
        nop
        lbu t5, 0xd(t4)
        beq t5, t3, versus_check_pending_stock_count
        nop
        b versus_scan_pending_fighter_list
        lw t4, 0x0(t4)
    versus_check_pending_stock_count:
        lb t6, 0x2b(t4)
        addiu t7, r0, -0x1
        bne t6, t7, versus_configure_pending_fighter_state
        nop
        ori t5, r0, 0x2
        sb t5, 0x22(t4)
        ori t5, r0, 0x2
        sw t5, 0x24(t4)
    versus_configure_pending_fighter_state:
        ori t5, r0, 0x3
        sb t5, 0x5bb(t4)
        lui t5, 0x7fff
        ori t5, t5, 0xffff
        sw t5, 0x5a4(t4)
        sw r0, 0x7f0(t4)
        sw r0, 0x7e4(t4)
        sw r0, 0x7e8(t4)
        lh t5, 0x18c(t4)
        ori t5, t5, 0x4
        sh t5, 0x18c(t4)
    versus_check_removal_latch:
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 10) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 10) & 0xFFFF)
        lbu t5, 0x0(t4)
        bnez t5, versus_load_match_port_records
        nop
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 8) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 8) & 0xFFFF)
        lbu t5, 0x0(t4)
        beqz t5, versus_load_match_port_records
        nop
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 9) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 9) & 0xFFFF)
        lbu t5, 0x0(t4)
        beqz t5, versus_load_removal_fighter_list
        nop
        addiu t5, t5, -0x1
        sb t5, 0x0(t4)
        b versus_load_match_port_records
        nop
    versus_load_removal_fighter_list:
        lui t4, ((Global.p_struct_head + 0x8000) >> 16)
        lw t4, Global.p_struct_head & 0xFFFF(t4)
    versus_scan_removal_fighter_list:
        beqz t4, versus_mark_removal_complete
        nop
        lbu t5, 0xd(t4)
        beq t5, t3, versus_detach_pending_fighter
        nop
        b versus_scan_removal_fighter_list
        lw t4, 0x0(t4)
    versus_detach_pending_fighter:
        lw a0, 0x4(t4)
        beqz a0, versus_mark_removal_complete
        nop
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
        sw a0, 0x0(sp)
        jal Global.native_entry.fighter.pending_elimination_native_call
        nop
        lw a0, 0x0(sp)
        ori t0, r0, 0x20
        sb t0, 0xc(a0)
        or a1, r0, r0
        jal Global.native_entry.fighter.pending_elimination_detach_call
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
    versus_mark_removal_complete:
        lui t4, ((SinglePlayerModes.mh_pending_elimination_port + 10) >> 16)
        ori t4, t4, ((SinglePlayerModes.mh_pending_elimination_port + 10) & 0xFFFF)
        ori t5, r0, 0x1
        sb t5, 0x0(t4)
    versus_load_match_port_records:
        lui t4, ((Global.match_info + 0x8000) >> 16)
        lw t4, Global.match_info & 0xFFFF(t4)
        ori t5, r0, 0x0
        ori t6, r0, 0x0
        ori t7, r0, 0x0
        lui t8, ((Global.vs.teams + 0x8000) >> 16)
        lb t8, Global.vs.teams & 0xFFFF(t8)
    versus_count_end_active_port:
        beq t5, t3, versus_advance_end_port
        nop
        lbu t9, 0x22(t4)
        sltiu at, t9, 0x2
        beqz at, versus_advance_end_port
        nop
        lb t9, 0x2b(t4)
        bltz t9, versus_advance_end_port
        nop
        beqz t8, versus_increment_end_active_count
        nop
        lbu t9, 0x24(t4)
        ori at, r0, 0x1
        sllv at, at, t9
        and t9, t7, at
        bnez t9, versus_advance_end_port
        nop
        or t7, t7, at
    versus_increment_end_active_count:
        addiu t6, t6, 0x1
    versus_advance_end_port:
        addiu t5, t5, 0x1
        addiu t4, t4, 0x74
        slti at, t5, 0x4
        bnez at, versus_count_end_active_port
        nop
        if {defined MH_STANDALONE_VS} {
            sltiu at, t6, 0x2
            bnez at, versus_menu_resume_native_descriptor
            nop
            j Global.native_entry.hud.stockhead_port_adapter_resume
            nop
        } else {
            j K76NativeMatchHistory.private_stockhead_native_continuation_
            nop
        }
        nop
        j Global.native_entry.hud.stockhead_port_adapter_resume
        nop
        versus_menu_resume_native_descriptor:
        lui t9, 0x8011
        ori t9, t9, 0x4c80
        j Global.native.trigger_match_end_
        nop
    if !{defined MH_STANDALONE_VS} {
        if pc() - match_end_and_mode_continuations_ != 0x428 {
            error "match_end_and_mode_continuations_ recovered size changed"
        }
    }

