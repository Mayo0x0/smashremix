        // Existing K76 Master Hand progression and outro state.
        _check_mh_progress:
        li      t3, K76_1P_SELECTED_CHARACTER
        lbu     t3, 0x0000(t3)
        lli     t2, 0x000C
        bne     t3, t2, _normal
        nop
        lli     t2, 0x0003
        beq     t9, t2, _advance_mh_stage
        nop
        lli     t2, 0x0007
        beq     t9, t2, _advance_mh_stage
        nop
        lli     t2, 0x000B
        bne     t9, t2, _check_mh_outro
        nop
        _advance_mh_stage:
        addiu   t9, t9, 1
        _check_mh_outro:
        lli     t2, 0x000E
        bne     t9, t2, _normal
        nop
        li      t3, singleplayer_mode_flag
        lw      t3, 0x0000(t3)
        bnez    t3, _normal
        nop
        li      t3, Global.match_info
        lw      t3, 0x0000(t3)
        beqz    t3, _normal
        nop
        lli     t2, 0x0005
        sb      t2, 0x0023(t3)
        li      t3, mh_restore_outro_flag
        lli     t2, 1
        sw      t2, 0x0000(t3)

