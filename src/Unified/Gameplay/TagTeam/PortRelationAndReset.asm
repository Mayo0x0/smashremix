// Existing K76 resident source; emitted in the original layout order.
scope K76TagPortState {
    // Resolve controller port/team relation and use the existing target-mask predicate.
    tag_port_and_team_query_:
        addiu a1, a0, -0x4d04
        andi a1, a1, 0xffff
        srl a1, a1, 0x7
        lbu a0, 0x2(a0)
        sltiu at, a0, 0x2
        xori at, at, 0x1
        sll at, at, 0x2
        or a1, a1, at
        j tag_target_mask_entry
        nop
        tag_port_relation_dispatch_:
        j K76TagReplacement.tag_team_relation_mask_
        or a1, a0, r0
    tag_target_mask_entry:
        addiu sp, sp, -0x10
        sw ra, 0x0(sp)
        sw t0, 0x4(sp)
        sw t1, 0x8(sp)
        jal K76TagReplacement.tag_team_relation_mask_
        sw t2, 0xc(sp)
        and v1, v1, a0
        lw t2, 0xc(sp)
        lw t1, 0x8(sp)
        lw t0, 0x4(sp)
        lw ra, 0x0(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
    if pc() - K76BossResidentRevival.boss_revival_tick_ != 0x238 {
        error "tag_port_and_team_query_ recovered size changed"
    }

    // Native start callback then clear accepted swap/roster/charge state for closed ports.
    tag_reset_closed_port_state_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        jal Global.native.save_match_info_
        nop
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x2
        bne t0, t1, tag_reset_closed_ports_restore_frame
        nop
        jal tag_reset_closed_port_loop
        nop
    tag_reset_closed_ports_restore_frame:
        lw ra, 0x4(sp)
        jr ra
        addiu sp, sp, 0x10
    tag_reset_closed_port_loop:
        lui t0, (K76NativeMatchHistory.NATIVE_MATCH_PORTS >> 16)
        ori t0, t0, (K76NativeMatchHistory.NATIVE_MATCH_PORTS & 0xFFFF)
        ori t1, r0, 0x0
    tag_reset_closed_ports_scan_loop:
        lbu t2, 0x2(t0)
        sltiu t3, t2, 0x2
        bnez t3, tag_reset_closed_ports_next
        nop
        lui t4, (K76TagSwapStorage.request_lanes >> 16)
        ori t4, t4, (K76TagSwapStorage.request_lanes & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, ((K76TagSwapStorage.cooldown) >> 16)
        ori t4, t4, ((K76TagSwapStorage.cooldown) & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, ((K76TagSwapStorage.request_lanes + 4) >> 16)
        ori t4, t4, ((K76TagSwapStorage.request_lanes + 4) & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, ((K76TagSwapStorage.request_lanes + 8) >> 16)
        ori t4, t4, ((K76TagSwapStorage.request_lanes + 8) & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t4, t4, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, (K76TagSwapStorage.relation_lanes >> 16)
        ori t4, t4, (K76TagSwapStorage.relation_lanes & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, ((K76TagSwapStorage.relation_lanes + 4) >> 16)
        ori t4, t4, ((K76TagSwapStorage.relation_lanes + 4) & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, ((K76TagSwapStorage.relation_lanes + 8) >> 16)
        ori t4, t4, ((K76TagSwapStorage.relation_lanes + 8) & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, (TagTeam.K76_PENDING_DAMAGE_TICKS >> 16)
        ori t4, t4, (TagTeam.K76_PENDING_DAMAGE_TICKS & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, (TagTeam.K76_PENDING_DAMAGE_SLOT >> 16)
        ori t4, t4, (TagTeam.K76_PENDING_DAMAGE_SLOT & 0xFFFF)
        addu t4, t4, t1
        ori t5, r0, 0xff
        sb t5, 0x0(t4)
        lui t4, (TagTeam.force_respawn >> 16)
        ori t4, t4, (TagTeam.force_respawn & 0xFFFF)
        addu t4, t4, t1
        sb t5, 0x0(t4)
        lui t4, (TagTeam.K76_LONG_QUEUE_ELIMINATED >> 16)
        ori t4, t4, (TagTeam.K76_LONG_QUEUE_ELIMINATED & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
        lui t4, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t4, t4, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t4, t4, t1
        sb t5, 0x0(t4)
        lui t4, (TagTeam.K76_LONG_QUEUE_INITIALIZED >> 16)
        ori t4, t4, (TagTeam.K76_LONG_QUEUE_INITIALIZED & 0xFFFF)
        addu t4, t4, t1
        ori t5, r0, 0x1
        sb t5, 0x0(t4)
        lui t4, (K76TagSwapStorage.base_lanes >> 16)
        ori t4, t4, (K76TagSwapStorage.base_lanes & 0xFFFF)
        sll t5, t1, 0x2
        addu t4, t4, t5
        sw r0, 0x0(t4)
        lui t4, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS >> 16)
        ori t4, t4, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS & 0xFFFF)
        addu t4, t4, t5
        sw r0, 0x0(t4)
        lui t4, ((K76TagRandomRoster.tag_cpu_target_words + 16) >> 16)
        ori t4, t4, ((K76TagRandomRoster.tag_cpu_target_words + 16) & 0xFFFF)
        addu t4, t4, t1
        sb r0, 0x0(t4)
    tag_reset_closed_ports_next:
        addiu t1, t1, 0x1
        sltiu t2, t1, 0x4
        bnez t2, tag_reset_closed_ports_scan_loop
        addiu t0, t0, 0x74
        jr ra
        nop
    if pc() - K76BossResidentRevival.boss_revival_tick_ != 0x3C0 {
        error "tag_reset_closed_port_state_ recovered size changed"
    }

}
