// Existing K76 resident source; emitted in the original layout order.
scope K76TagCPUState {
    // Existing Tag Team CPU swap-state setup, cleanup, per-port request/target logic and decision paths.
    tag_cpu_state_and_reset_:
        lui t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) >> 16)
        ori t0, t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) & 0xFFFF)
        sb r0, 0x0(t0)
        lui t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE >> 16)
        ori t0, t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE & 0xFFFF)
        sb r0, 0x0(t0)
        lui t0, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS >> 16)
        ori t0, t0, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS & 0xFFFF)
        sw r0, 0x0(t0)
        sw r0, 0x4(t0)
        sw r0, 0x8(t0)
        sw r0, 0xc(t0)
        sw r0, 0x10(t0)
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        jal Render.CREATE_OBJECT_
        nop
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
        // Restore capture references before checking the native replacement guard.
        // No arguments are rewritten; ra is preserved across both calls.
        tag_cpu_restore_capture_and_check_guard_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        jal K76TagTeamSwap.restore_capture_references_
        nop
        jal K76TagReplacement.tag_replacement_check_guard
        nop
        nop
        nop
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
        // @ Arguments: t0 = byte port index. Clear four historical swap-state
        // lanes at K76TagSwapStorage.request_lanes + {0,4,8,12}. These are shared storage,
        // not an independent allocation.
        tag_cpu_clear_port_state_bytes_:
        lui t4, ((K76TagSwapStorage.request_lanes + 4) >> 16)
        ori t4, t4, ((K76TagSwapStorage.request_lanes + 4) & 0xFFFF)
        addu t4, t4, t0
        sb r0, 0x0(t4)
        lui t4, ((K76TagSwapStorage.request_lanes + 8) >> 16)
        ori t4, t4, ((K76TagSwapStorage.request_lanes + 8) & 0xFFFF)
        addu t4, t4, t0
        sb r0, 0x0(t4)
        lui t4, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t4, t4, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        addu t4, t4, t0
        sb r0, 0x0(t4)
        lui t4, (K76TagSwapStorage.request_lanes >> 16)
        ori t4, t4, (K76TagSwapStorage.request_lanes & 0xFFFF)
        addu t4, t4, t0
        sb r0, 0x0(t4)
        jr ra
        nop
        // @ Context: s0 = port index, caller frame at sp.
        // v0 = 0 blocked, 1 allowed, -1 pending path (also writes caller sp+0x68).
        tag_cpu_advance_swap_state_:
        lui t0, ((K76TagSwapStorage.request_lanes + 8) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 8) & 0xFFFF)
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        beqz t1, tag_cpu_return_swap_blocked
        nop
        lui t2, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t2, t2, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        addu t2, t2, s0
        lbu t3, 0x0(t2)
        sltiu t4, t3, 0x2
        bnez t4, tag_cpu_check_counter_range
        nop
        ori t2, r0, 0x1
        bne t1, t2, tag_cpu_check_swap_state_two
        nop
        lui t2, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t2, t2, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        addu t2, t2, s0
        lbu t3, 0x0(t2)
        ori t4, r0, 0x2
        beq t3, t4, tag_cpu_advance_swap_counter
        nop
        ori t1, r0, 0x2
        sb t1, 0x0(t0)
        ori v0, r0, 0x1
        jr ra
        nop
    tag_cpu_advance_swap_counter:
        addiu t3, t3, 0x1
        sb t3, 0x0(t2)
        ori v0, r0, 0x1
        jr ra
        nop
    tag_cpu_check_swap_state_two:
        ori t2, r0, 0x2
        bne t1, t2, tag_cpu_set_swap_pending
        ori t2, r0, 0x3
        sb t2, 0x0(t0)
        ori v0, r0, 0x1
        jr ra
        nop
    tag_cpu_set_swap_pending:
        ori t2, r0, 0x1
        sw t2, 0x68(sp)
        addiu v0, r0, -0x1
        jr ra
        nop
    tag_cpu_check_counter_range:
        sltiu t2, t1, 0x3
        bnez t2, tag_cpu_return_swap_allowed
        ori t2, r0, 0x2
        sb t2, 0x0(t0)
    tag_cpu_return_swap_allowed:
        ori v0, r0, 0x1
        jr ra
        nop
    tag_cpu_return_swap_blocked:
        or v0, r0, r0
        jr ra
        nop
        tag_cpu_check_pending_stack_flag:
        lw t9, 0x68(sp)
        bnez t9, tag_cpu_check_shared_guard_byte
        nop
        lui t0, ((K76TagSwapStorage.request_lanes + 4) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 4) & 0xFFFF)
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        beqz t1, tag_cpu_return_guard_blocked
        ori t2, r0, 0x1
        bne t1, t2, tag_cpu_check_shared_guard_byte
        nop
        ori t1, r0, 0x2
        sb t1, 0x0(t0)
        b tag_cpu_return_guard_blocked
        nop
    tag_cpu_check_shared_guard_byte:
        lui t2, ((TagTeam.tag_setup_boss_resume_native_entry + 17) >> 16)
        ori t2, t2, ((TagTeam.tag_setup_boss_resume_native_entry + 17) & 0xFFFF)
        lbu t3, 0x0(t2)
        bnez t3, tag_cpu_return_guard_blocked
        nop
        bnez t9, tag_cpu_return_guard_allowed
        nop
        sb r0, 0x0(t0)
    tag_cpu_return_guard_allowed:
        ori v0, r0, 0x1
        jr ra
        nop
    tag_cpu_return_guard_blocked:
        or v0, r0, r0
        jr ra
        nop
        tag_cpu_setup_and_scan_relations_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        jal TagTeam.tag_setup_helper_
        sw s0, 0x8(sp)
        lui t0, ((Global.vs.game_status + 0x8000) >> 16)
        lb t0, Global.vs.game_status & 0xFFFF(t0)
        ori t1, r0, 0x1
        bne t0, t1, tag_cpu_restore_cpu_registers
        ori s0, r0, 0x4
        nop
        or t8, r0, r0
    tag_cpu_scan_team_relation:
        jal K76TagReplacement.tag_team_relation_mask_
        or a1, t8, r0
        beqz v1, tag_cpu_clear_cpu_target_word
        or t2, v0, r0
        beqz t2, tag_cpu_update_swap_guard_state
        nop
        lw t3, 0x84(t2)
        bgez t3, tag_cpu_store_cpu_target_word
        sw t8, 0xc(sp)
        sll t4, t8, 0x2
        lui t9, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS >> 16)
        ori t9, t9, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS & 0xFFFF)
        addu t9, t9, t4
        sw r0, 0x0(t9)
        lui t9, ((K76TagRandomRoster.tag_cpu_target_words + 16) >> 16)
        ori t9, t9, ((K76TagRandomRoster.tag_cpu_target_words + 16) & 0xFFFF)
        addu t9, t9, t8
        sb r0, 0x0(t9)
        jal K76BossResidentFloor.boss_floor_and_constructor_hooks_
        or a0, t2, r0
        lw t3, 0x84(t2)
        bgez t3, tag_cpu_store_cpu_target_word
        lw t8, 0xc(sp)
        lw t4, 0x24(t3)
        sltiu t5, t4, 0xa
        bnez t5, tag_cpu_update_swap_guard_state
        nop
        sltiu t5, t4, 0x7
        bnez t5, tag_cpu_advance_team_port
        nop
        sltiu t5, t4, 0xa
        bnez t5, tag_cpu_update_swap_guard_state
        nop
        b tag_cpu_advance_team_port
        nop
    tag_cpu_store_cpu_target_word:
        sll t4, t8, 0x2
        lui t9, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS >> 16)
        ori t9, t9, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS & 0xFFFF)
        addu t9, t9, t4
        lw t5, 0x0(t9)
        beq t5, t2, tag_cpu_store_cpu_target_byte
        nop
        sw t2, 0x0(t9)
        lui t9, ((K76TagRandomRoster.tag_cpu_target_words + 16) >> 16)
        ori t9, t9, ((K76TagRandomRoster.tag_cpu_target_words + 16) & 0xFFFF)
        addu t9, t9, t8
        sb r0, 0x0(t9)
    tag_cpu_store_cpu_target_byte:
        lui t9, ((K76TagRandomRoster.tag_cpu_target_words + 16) >> 16)
        ori t9, t9, ((K76TagRandomRoster.tag_cpu_target_words + 16) & 0xFFFF)
        addu t9, t9, t8
        lbu t4, 0x0(t9)
        sltiu t5, t4, 0xc
        beqz t5, tag_cpu_advance_team_port
        nop
        addiu t4, t4, 0x1
        sb t4, 0x0(t9)
        b tag_cpu_update_swap_guard_state
        nop
    tag_cpu_clear_cpu_target_word:
        sll t4, t8, 0x2
        lui t9, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS >> 16)
        ori t9, t9, (K76NativeMatchHistory.TAG_CPU_TARGET_WORDS & 0xFFFF)
        addu t9, t9, t4
        sw r0, 0x0(t9)
        lui t9, ((K76TagRandomRoster.tag_cpu_target_words + 16) >> 16)
        ori t9, t9, ((K76TagRandomRoster.tag_cpu_target_words + 16) & 0xFFFF)
        addu t9, t9, t8
        sb r0, 0x0(t9)
    tag_cpu_advance_team_port:
        addiu t8, t8, 0x1
        addiu s0, s0, -0x1
        bnez s0, tag_cpu_scan_team_relation
        addiu t7, t7, 0x74
        lui t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) >> 16)
        ori t0, t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) & 0xFFFF)
        lbu t1, 0x0(t0)
        beqz t1, tag_cpu_check_cpu_guard_byte
        nop
        addiu t1, t1, -0x1
        sb t1, 0x0(t0)
    tag_cpu_check_cpu_guard_byte:
        lui t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE >> 16)
        ori t0, t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE & 0xFFFF)
        lbu t1, 0x0(t0)
        beqz t1, tag_cpu_restore_cpu_registers
        nop
        addiu t1, t1, -0x1
        sb t1, 0x0(t0)
        b tag_cpu_restore_cpu_registers
        nop
    tag_cpu_update_swap_guard_state:
        lui t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) >> 16)
        ori t0, t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) & 0xFFFF)
        ori t1, r0, 0x3
        sb t1, 0x0(t0)
        lui t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE >> 16)
        ori t0, t0, (K76NativeMatchHistory.TAG_CPU_GUARD_BYTE & 0xFFFF)
        ori t1, r0, 0x3
        sb t1, 0x0(t0)
    tag_cpu_restore_cpu_registers:
        lw ra, 0x4(sp)
        lw s0, 0x8(sp)
        jr ra
        addiu sp, sp, 0x10
    if pc() - K76BossResidentFloor.boss_floor_and_constructor_hooks_ != 0x4E8 {
        error "tag_cpu_state_and_reset_ recovered size changed"
    }

}
