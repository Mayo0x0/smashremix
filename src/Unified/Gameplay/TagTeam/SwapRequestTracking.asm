    // Existing per-port live-object lookup, stock and action tracking callback.
    // Iterate four native match records with t9 as the zero-based port.
    // Compare recorded damage and candidate roster state, then check fighter/action/geometry gates.
    // This is the existing request-state logic, not a new swap policy.
    track_port_stock_transitions_:
        or a3, ra, r0
        ori t9, r0, 0x0
    track_stock_scan_port_loop:
        lui t0, ((Global.vs.p1) >> 16)
        ori t0, t0, (Global.vs.p1 & 0xFFFF)
        ori t1, r0, Global.vs.P_DIFF
        multu t9, t1
        mflo t1
        addu t0, t0, t1
        jal K76TagPortState.tag_port_and_team_query_
        or a0, t0, r0
        or t2, v0, r0
        beqz t2, track_stock_clear_request_state
        nop
        lw t3, 0x84(t2)
        bgez t3, track_stock_clear_request_state
        nop
        ori t5, r0, 0x1
        bne v1, t5, track_stock_clear_request_state
        nop
        lbu t4, 0x14(t3)
        beqz t4, track_stock_clear_request_state
        nop
        lui t0, (K76TagSwapStorage.base_lanes >> 16)
        ori t0, t0, (K76TagSwapStorage.base_lanes & 0xFFFF)
        sll t1, t9, 0x2
        addu t0, t0, t1
        lw t4, 0x0(t0)
        beqz t4, track_stock_check_damage_threshold
        nop
        addiu t4, t4, -0x1
        sw t4, 0x0(t0)
        b track_stock_clear_request_state
        nop
    track_stock_check_damage_threshold:
        lw t5, 0x2c(t3)
        sltiu t6, t5, 0x64
        bnez t6, track_stock_clear_request_state
        nop
        lui t0, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.tag_tug_flag & 0xFFFF(t0)
        bnez t0, track_stock_read_long_queue_damage
        nop
        lui t0, (TagTeam.swap_cooldown >> 16)
        ori t0, t0, (TagTeam.swap_cooldown & 0xFFFF)
        addu t0, t0, t9
        lbu t6, 0x0(t0)
        lui t0, (TagTeam.hold_counter >> 16)
        ori t0, t0, (TagTeam.hold_counter & 0xFFFF)
        addu t0, t0, t9
        lbu t4, 0x0(t0)
        bnez t4, track_stock_read_short_queue_count
        nop
        ori t4, r0, 0x1
    track_stock_read_short_queue_count:
        lui t0, (StockMode.initial_stock_count_table >> 16)
        ori t0, t0, (StockMode.initial_stock_count_table & 0xFFFF)
        addu t0, t0, t9
        lbu t1, 0x0(t0)
        addiu t1, t1, 0x1
        sltu t1, t4, t1
        bnez t1, track_stock_wrap_fallback_slot
        nop
        lui t0, (TagTeam.saved_damage >> 16)
        ori t0, t0, (TagTeam.saved_damage & 0xFFFF)
        addu t0, t0, t9
        lbu t8, 0x0(t0)
        or t1, t4, r0
    track_stock_wrap_candidate_slot:
        sltu at, t6, t4
        bnez at, track_stock_check_eliminated_slot_mask
        nop
        or t6, r0, r0
    track_stock_check_eliminated_slot_mask:
        ori at, r0, 0x1
        sllv at, at, t6
        and at, t8, at
        beqz at, track_stock_read_short_queue_damage
        nop
        addiu t6, t6, 0x1
        addiu t1, t1, -0x1
        bnez t1, track_stock_wrap_candidate_slot
        nop
        b track_stock_clear_request_state
        nop
    track_stock_wrap_fallback_slot:
        sltu t1, t6, t4
        bnez t1, track_stock_read_short_queue_damage
        nop
        or t6, r0, r0
    track_stock_read_short_queue_damage:
        lui t0, (TagTeam.initial_slots >> 16)
        ori t0, t0, (TagTeam.initial_slots & 0xFFFF)
        ori t1, r0, 0x6
        multu t9, t1
        mflo t1
        addu t0, t0, t1
        addu t0, t0, t6
        lbu t6, 0x0(t0)
        sltiu t1, t6, 0x6
        beqz t1, track_stock_clear_request_state
        nop
        lui t0, (TagTeam.K76_SAVED_DAMAGE >> 16)
        ori t0, t0, (TagTeam.K76_SAVED_DAMAGE & 0xFFFF)
        ori t1, r0, 0x18
        multu t9, t1
        mflo t1
        addu t0, t0, t1
        sll t1, t6, 0x2
        addu t0, t0, t1
        lw t7, 0x0(t0)
        b track_stock_compare_saved_damage
        nop
    track_stock_read_long_queue_damage:
        lui t0, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t0, t0, t9
        lbu t6, 0x0(t0)
        addiu t6, t6, 0x1
        andi t6, t6, 0xff
        lui t0, (TagTeam.K76_LONG_QUEUE_DAMAGE >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_DAMAGE & 0xFFFF)
        sll t1, t9, 0xa
        addu t0, t0, t1
        sll t1, t6, 0x2
        addu t0, t0, t1
        lw t7, 0x0(t0)
    track_stock_compare_saved_damage:
        sltu t0, t7, t5
        beqz t0, track_stock_clear_request_state
        nop
        subu t0, t5, t7
        sltiu t1, t0, 0x1e
        bnez t1, track_stock_clear_request_state
        nop
        lw t0, 0x14c(t3)
        bnez t0, track_stock_clear_request_state
        nop
        lw t0, 0x24(t3)
        addiu t1, t0, -0xa
        sltiu t1, t1, 0x4
        bnez t1, track_stock_check_pending_fighter_fields
        nop
        addiu t1, t0, -0xf
        sltiu t1, t1, 0x5
        bnez t1, track_stock_check_pending_fighter_fields
        nop
        addiu t1, t0, -0x1c
        sltiu t1, t1, 0x5
        bnez t1, track_stock_check_pending_fighter_fields
        nop
        addiu t1, t0, -0x66
        sltiu t1, t1, 0x2
        bnez t1, track_stock_check_pending_fighter_fields
        nop
        addiu t1, t0, -0x23
        sltiu t1, t1, 0x2
        bnez t1, track_stock_check_pending_fighter_fields
        nop
        lw t7, 0x84c(t3)
        beqz t7, track_stock_clear_request_state
        nop
        addiu t1, t0, -0x7e
        sltiu t1, t1, 0x14
        beqz t1, track_stock_clear_request_state
        nop
        lw t1, 0x294(t3)
        bnez t1, track_stock_clear_request_state
        nop
        lw t1, 0x358(t3)
        bnez t1, track_stock_clear_request_state
        nop
        lw t1, 0x41c(t3)
        bnez t1, track_stock_clear_request_state
        nop
        lw t1, 0x4e0(t3)
        bnez t1, track_stock_clear_request_state
        nop
        lw t7, 0x84(t7)
        beqz t7, track_stock_clear_request_state
        nop
        lw t1, 0x10c(t7)
        bnez t1, track_stock_clear_request_state
        nop
    track_stock_check_pending_fighter_fields:
        lw t0, 0x840(t3)
        bnez t0, track_stock_clear_request_state
        nop
        lw t0, 0x844(t3)
        bnez t0, track_stock_clear_request_state
        nop
        lw t4, 0x1fc(t3)
        beqz t4, track_stock_read_fighter_position
        nop
        lui t0, ((Global.vs.p1) >> 16)
        ori t0, t0, (Global.vs.p1 & 0xFFFF)
        ori t5, r0, 0x4
    track_stock_scan_related_ports:
        jal K76TagPortState.tag_port_and_team_query_
        or a0, t0, r0
        or t6, v0, r0
        beq t6, t4, track_stock_validate_related_fighter
        nop
        addiu t5, t5, -0x1
        bnez t5, track_stock_scan_related_ports
        addiu t0, t0, 0x74
        b track_stock_read_fighter_position
        nop
    track_stock_validate_related_fighter:
        beq t6, t2, track_stock_read_fighter_position
        nop
        lw t1, 0x84(t6)
        bgez t1, track_stock_read_fighter_position
        nop
        lui t0, ((Global.vs.teams) >> 16)
        ori t0, t0, (Global.vs.teams & 0xFFFF)
        lbu t0, 0x0(t0)
        beqz t0, track_stock_check_target_action
        nop
        lbu t4, 0xc(t3)
        lbu t5, 0xc(t1)
        bne t4, t5, track_stock_check_target_action
        nop
    track_stock_read_fighter_position:
        lw t0, 0x74(t2)
        beqz t0, track_stock_clear_request_state
        nop
        lwc1 f0, 0x1c(t0)
        lwc1 f2, 0x20(t0)
        lui t0, 0x7f7f
        ori t0, t0, 0xffff
        mtc1 t0, f4
        or t1, r0, r0
        lui t0, ((Global.vs.p1) >> 16)
        ori t0, t0, (Global.vs.p1 & 0xFFFF)
        ori t4, r0, 0x4
    track_stock_scan_opponent_ports:
        jal K76TagPortState.tag_port_and_team_query_
        or a0, t0, r0
        or t5, v0, r0
        beqz t5, track_stock_next_opponent
        nop
        beq t5, t2, track_stock_next_opponent
        nop
        lw t6, 0x84(t5)
        bgez t6, track_stock_next_opponent
        nop
        lui t7, ((Global.vs.teams) >> 16)
        ori t7, t7, (Global.vs.teams & 0xFFFF)
        lbu t7, 0x0(t7)
        beqz t7, track_stock_compare_opponent_position
        nop
        lbu t7, 0xc(t6)
        lbu t8, 0xc(t3)
        beq t7, t8, track_stock_next_opponent
        nop
    track_stock_compare_opponent_position:
        lw t7, 0x74(t5)
        beqz t7, track_stock_next_opponent
        nop
        lwc1 f6, 0x1c(t7)
        lwc1 f8, 0x20(t7)
        sub.s f6, f6, f0
        abs.s f6, f6
        sub.s f8, f8, f2
        abs.s f8, f8
        add.s f10, f6, f8
        c.lt.s f10, f4
        bc1f track_stock_next_opponent
        nop
        mov.s f4, f10
        or t1, t6, r0
    track_stock_next_opponent:
        addiu t4, t4, -0x1
        bnez t4, track_stock_scan_opponent_ports
        addiu t0, t0, 0x74
        beqz t1, track_stock_clear_request_state
        nop
    track_stock_check_target_action:
        lw t0, 0x24(t1)
        or t8, t0, r0
        lw t4, 0x8(t1)
        ori t5, r0, 0xc
        beq t4, t5, track_stock_check_boss_action_range
        nop
        addiu t4, t0, -0x69
        sltiu t4, t4, 0x2f
        bnez t4, track_stock_clear_request_state
        nop
        addiu t4, t0, -0xa6
        sltiu t4, t4, 0x5
        bnez t4, track_stock_clear_request_state
        nop
        sltiu t4, t0, 0xbe
        beqz t4, track_stock_clear_request_state
        nop
        lw t4, 0x294(t1)
        bnez t4, track_stock_clear_request_state
        nop
        lw t4, 0x358(t1)
        bnez t4, track_stock_clear_request_state
        nop
        lw t4, 0x41c(t1)
        bnez t4, track_stock_clear_request_state
        nop
        lw t4, 0x4e0(t1)
        bnez t4, track_stock_clear_request_state
        nop
        b track_stock_read_target_geometry
        nop
    track_stock_check_boss_action_range:
        addiu t4, t0, -0xdc
        sltiu t4, t4, 0x3
        bnez t4, track_stock_read_target_geometry
        nop
        addiu t4, t0, -0xe4
        sltiu t4, t4, 0x3
        beqz t4, track_stock_clear_request_state
        nop
    track_stock_read_target_geometry:
        lw t0, 0x74(t2)
        beqz t0, track_stock_clear_request_state
        nop
        lw t4, 0x4(t1)
        beqz t4, track_stock_clear_request_state
        nop
        lw t4, 0x74(t4)
        beqz t4, track_stock_clear_request_state
        nop
        lwc1 f0, 0x1c(t0)
        lwc1 f2, 0x20(t0)
        lwc1 f4, 0x1c(t4)
        lwc1 f6, 0x20(t4)
        sub.s f8, f4, f0
        abs.s f8, f8
        sub.s f10, f6, f2
        abs.s f10, f10
        addiu t4, t8, -0xf
        sltiu t4, t4, 0x5
        bnez t4, track_stock_compare_distance_limits
        nop
        lui t0, 0x4290
        mtc1 t0, f12
        c.lt.s f8, f12
        bc1f track_stock_update_request_state
        nop
        lui t0, 0x4234
        mtc1 t0, f12
        c.lt.s f10, f12
        bc1f track_stock_update_request_state
        nop
        b track_stock_clear_request_state
        nop
    track_stock_compare_distance_limits:
        lui t0, 0x430c
        mtc1 t0, f12
        c.lt.s f8, f12
        bc1f track_stock_update_request_state
        nop
        lui t0, 0x42a0
        mtc1 t0, f12
        c.lt.s f10, f12
        bc1f track_stock_update_request_state
        nop
        b track_stock_clear_request_state
        nop
    track_stock_update_request_state:
        lui t0, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        addu t0, t0, t9
        lbu t1, 0x0(t0)
        ori t4, r0, 0x2
        sltu t5, t1, t4
        beqz t5, track_stock_next_port_and_return
        nop
        addiu t1, t1, 0x1
        sb t1, 0x0(t0)
        bne t1, t4, track_stock_next_port_and_return
        nop
        lui t0, (K76_SWAP_REQUEST_STATE >> 16)
        ori t0, t0, (K76_SWAP_REQUEST_STATE & 0xFFFF)
        addu t0, t0, t9
        ori t1, r0, 0x1
        sb t1, 0x0(t0)
        b track_stock_next_port_and_return
        nop
    track_stock_clear_request_state:
        lui t0, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        addu t0, t0, t9
        sb r0, 0x0(t0)
    track_stock_next_port_and_return:
        addiu t9, t9, 0x1
        sltiu t0, t9, 0x4
        bnez t0, track_stock_scan_port_loop
        nop
        jr a3
        nop
    if pc() - track_port_stock_transitions_ != 0x5DC {
        error "track_port_stock_transitions_ recovered size changed"
    }

