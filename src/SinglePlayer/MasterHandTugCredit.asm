    credit_stock_to_koer_:
        addiu sp, sp, -0x40
        sw ra, 0x3c(sp)
        sw s0, 0x38(sp)
        sw s1, 0x34(sp)
        sw s2, 0x30(sp)
        sw s3, 0x2c(sp)
        sw s4, 0x28(sp)
        sw s5, 0x24(sp)
        or s0, a0, r0
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x5
        beq t0, t1, tug_credit_check_koer
        nop
        if {defined MH_STANDALONE_VS} {
            b tug_credit_restore_frame
            nop
        } else {
            lui t0, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
            lw t0, VsRemixMenu.tag_tug_flag & 0xFFFF(t0)
            beqz t0, tug_credit_restore_frame
            nop
        }
    tug_credit_check_koer:
        lbu s1, 0xd(s0)
        lw s2, 0x80c(s0)
        sltiu t0, s2, 0x4
        beqz t0, tug_credit_restore_frame
        nop
        lui s4, ((Global.match_info + 0x8000) >> 16)
        lw s4, Global.match_info & 0xFFFF(s4)
        ori t0, r0, 0x74
        multu s2, t0
        mflo t0
        addu s4, s4, t0
        lw t1, 0x34(s4)
        addiu t1, t1, 0x1
        sw t1, 0x34(s4)
        sll t1, s1, 0x2
        addu t1, s4, t1
        lw t2, 0x38(t1)
        addiu t2, t2, 0x1
        sw t2, 0x38(t1)
        lui s3, ((Global.p_struct_head + 0x8000) >> 16)
        lw s3, Global.p_struct_head & 0xFFFF(s3)
    tug_credit_find_koer_loop:
        beqz s3, tug_credit_restore_frame
        nop
        lbu t0, 0xd(s3)
        beq t0, s2, tug_credit_check_opposing_team
        nop
        b tug_credit_find_koer_loop
        lw s3, 0x0(s3)
    tug_credit_check_opposing_team:
        lbu t1, 0xc(s3)
        lbu t2, 0xc(s0)
        beq t1, t2, tug_credit_restore_frame
        lb s5, 0x2b(s4)
        bltz s5, tug_credit_restore_frame
        addiu t0, s5, 0x1
        sb t0, 0x2b(s4)
        lb t1, 0x14(s3)
        addiu t1, t1, 0x1
        sb t1, 0x14(s3)
        lui t1, (StockMode.previous_stock_count_table >> 16)
        ori t1, t1, (StockMode.previous_stock_count_table & 0xFFFF)
        addu t1, t1, s2
        sb t0, 0x0(t1)
        if !{defined MH_STANDALONE_VS} {
        lui t1, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t1, VsRemixMenu.tag_tug_flag & 0xFFFF(t1)
        beqz t1, tug_credit_check_master_hand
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
        jal K76TagTeamSwap.advance_long_roster_on_ko_
        or a0, s3, r0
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
        }
    tug_credit_check_master_hand:
        lw t1, 0x8(s3)
        ori t2, r0, 0xc
        bne t1, t2, tug_credit_check_revive_koer
        lui s4, 0x8013
        lui t1, ((K76MasterHandState.vs_reserves) >> 16)
        ori t1, t1, ((K76MasterHandState.vs_reserves) & 0xFFFF)
        addu t1, t1, s2
        sb t0, 0x0(t1)
    tug_credit_check_revive_koer:
        addiu t0, r0, -0x1
        bne s5, t0, tug_credit_update_stock_record
        addu s4, s4, s2
        lw a0, 0x4(s3)
        beqz a0, tug_credit_update_stock_record
        nop
        jal Global.native_entry.fighter.rebirth_down_set_status
        nop
        if {defined MH_STANDALONE_VS} {
            jal TugOfWar.update_sIFCommonBattlePlace_
        } else {
            jal update_battle_place_
        }
        or a0, s3, r0
    tug_credit_update_stock_record:
        lui t0, ((TugOfWar.is_1v1 + 0x8000) >> 16)
        lw t0, TugOfWar.is_1v1 & 0xFFFF(t0)
        bnez t0, tug_credit_restore_frame
        sb r0, 0x17cc(s4)
        if {defined MH_STANDALONE_VS} {
            lui t0, (TugOfWar.last_hit_by_port >> 16)
            ori t0, t0, (TugOfWar.last_hit_by_port & 0xFFFF)
        } else {
            lui t0, (K76_LAST_HIT_BY >> 16)
            ori t0, t0, (K76_LAST_HIT_BY & 0xFFFF)
        }
        addu t0, t0, s1
        addiu t1, r0, -0x1
        sb t1, 0x0(t0)
    tug_credit_restore_frame:
        lw s5, 0x24(sp)
        lw s4, 0x28(sp)
        lw s3, 0x2c(sp)
        lw s2, 0x30(sp)
        lw s1, 0x34(sp)
        lw s0, 0x38(sp)
        lw ra, 0x3c(sp)
        jr ra
        addiu sp, sp, 0x40
    if !{defined MH_STANDALONE_VS} {
        if pc() - credit_stock_to_koer_ != 0x278 {
            error "credit_stock_to_koer_ recovered size changed"
        }
    }

