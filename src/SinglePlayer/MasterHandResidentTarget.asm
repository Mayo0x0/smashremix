// Existing K76 resident source; emitted in the original layout order.
scope K76BossResidentTarget {
    // Existing boss-only target selection, collision bounds and native continuation.
    // Hook context: s2 = fighter record, s0 = current port, t5 and f0/f2/f4 are live.
    // Non-boss path returns immediately; rejected scans set the historical swap markers.
    // The native match-port stride is 0x74; stage bounds are signed halfwords.
    boss_target_selection_hook_:
        lw t0, 0x8(s2)
        ori t1, r0, Character.id.BOSS
        bne t0, t1, return_non_boss
        lw t2, 0x68(sp)
        addiu sp, sp, -0x20
        sw t2, 0x4(sp)
        sw t5, 0x8(sp)
        swc1 f0, 0xc(sp)
        swc1 f2, 0x10(sp)
        swc1 f4, 0x14(sp)
        lui t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE >> 16)
        ori t0, t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE & 0xFFFF)
        lbu t1, 0x0(t0)
        bnez t1, set_swap_path_marker
        sw ra, 0x18(sp)
        lui a0, 0x8013
        ori a0, a0, 0x1300
        lw a0, 0x0(a0)
        beqz a0, mark_target_scan_rejected
        ori t6, r0, 0x4
        lui t7, (K76NativeMatchHistory.NATIVE_MATCH_PORTS >> 16)
        ori t7, t7, (K76NativeMatchHistory.NATIVE_MATCH_PORTS & 0xFFFF)
        or t8, r0, r0
    // Exclude the current port, then ask the existing team relation helper.
    scan_target_port:
        beq t8, s0, advance_target_port
        nop
        jal K76TagReplacement.tag_team_relation_mask_
        or a1, t8, r0
        beqz v1, advance_target_port
        or t2, v0, r0
        beqz t2, mark_target_scan_rejected
        nop
        beqz t2, mark_target_scan_rejected
        nop
        lw t3, 0x84(t2)
        bgez t3, mark_target_scan_rejected
        nop
        lw t4, 0x24(t3)
        sltiu t0, t4, 0xa
        bnez t0, mark_target_scan_rejected
        sltiu t0, t4, 0x7
        bnez t0, check_target_coordinates
        nop
        sltiu t0, t4, 0xa
        bnez t0, mark_target_scan_rejected
        nop
    // Reject missing coordinate records and positions outside any stage edge.
    check_target_coordinates:
        lw t4, 0x74(t2)
        beqz t4, mark_target_scan_rejected
        nop
        lwc1 f0, 0x1c(t4)
        lwc1 f2, 0x20(t4)
        lh t0, 0x74(a0)
        mtc1 t0, f4
        cvt.s.w f4, f4
        c.le.s f4, f2
        nop
        bc1t mark_target_scan_rejected
        nop
        lh t0, 0x76(a0)
        mtc1 t0, f4
        cvt.s.w f4, f4
        c.le.s f2, f4
        nop
        bc1t mark_target_scan_rejected
        nop
        lh t0, 0x7a(a0)
        mtc1 t0, f4
        cvt.s.w f4, f4
        c.le.s f0, f4
        nop
        bc1t mark_target_scan_rejected
        nop
        lh t0, 0x78(a0)
        mtc1 t0, f4
        cvt.s.w f4, f4
        c.le.s f4, f0
        nop
        bc1t mark_target_scan_rejected
        nop
    advance_target_port:
        addiu t8, t8, 0x1
        addiu t6, t6, -0x1
        bnez t6, scan_target_port
        addiu t7, t7, 0x74
        lwc1 f0, 0xc(sp)
        lwc1 f2, 0x10(sp)
        lwc1 f4, 0x14(sp)
        lw t5, 0x8(sp)
        lw ra, 0x18(sp)
        jr ra
        addiu sp, sp, 0x20
    mark_target_scan_rejected:
        lui t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) >> 16)
        ori t0, t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) & 0xFFFF)
        ori t1, r0, 0x3
        sb t1, 0x0(t0)
        lui t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE >> 16)
        ori t0, t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE & 0xFFFF)
        ori t1, r0, 0x3
        sb t1, 0x0(t0)
        b set_swap_path_marker
        nop
    // Preserve K76's two separate marker lanes selected by the saved stack context.
    // These address expressions deliberately refer to the existing historical storage.
    set_swap_path_marker:
        lw t2, 0x4(sp)
        bnez t2, mark_nonzero_context
        nop
        lui t0, ((Size.multiplier_table + 4) >> 16)
        ori t0, t0, ((Size.multiplier_table + 4) & 0xFFFF)
        addu t0, t0, s0
        ori t1, r0, 0x2
        sb t1, 0x0(t0)
        b restore_and_continue_swap
        nop
    mark_nonzero_context:
        lui t0, ((Size.multiplier_table + 8) >> 16)
        ori t0, t0, ((Size.multiplier_table + 8) & 0xFFFF)
        addu t0, t0, s0
        ori t1, r0, 0x2
        sb t1, 0x0(t0)
    restore_and_continue_swap:
        lwc1 f0, 0xc(sp)
        lwc1 f2, 0x10(sp)
        lwc1 f4, 0x14(sp)
        lw t5, 0x8(sp)
        addiu sp, sp, 0x20
        j K76TagTeamSwap.next_swap_port
        nop
    return_non_boss:
        jr ra
        nop
    if pc() - K76BossResidentFloor.boss_floor_and_constructor_hooks_ != 0x6D4 {
        error "boss_target_selection_hook_ recovered size changed"
    }

}
