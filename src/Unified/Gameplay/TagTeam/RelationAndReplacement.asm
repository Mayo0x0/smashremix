// Existing K76 resident source; emitted in the original layout order.
scope K76TagReplacement {
    tag_team_relation_mask_:
        or v0, r0, r0
        or v1, r0, r0
        sltiu at, a1, 0x4
        beqz at, tag_relation_mask_return
        nop
        lui t0, ((Global.match_info) >> 16)
        ori t0, t0, (Global.match_info & 0xFFFF)
        lw t0, 0x0(t0)
        beqz t0, tag_relation_mask_return
        nop
        ori t1, r0, 0x74
        multu a1, t1
        mflo t1
        addu t0, t0, t1
        lbu t2, 0x22(t0)
        sltiu at, t2, 0x2
        beqz at, tag_relation_mask_return
        nop
        lb t2, 0x2b(t0)
        bltz t2, tag_relation_mask_return
        nop
        ori v1, r0, 0x1
        lui v0, (K76NativeMatchHistory.NATIVE_MATCH_PORTS >> 16)
        ori v0, v0, (K76NativeMatchHistory.NATIVE_MATCH_PORTS & 0xFFFF)
        addu v0, v0, t1
        lw v0, 0x58(v0)
    tag_relation_mask_return:
        jr ra
        nop
    if pc() - tag_team_relation_mask_ != 0x70 {
        error "tag_team_relation_mask_ recovered size changed"
    }

    // Existing constructor/owner bookkeeping and resource continuation adapters.
    tag_replacement_and_resource_hooks_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        jal tag_constructor_link_handoff_
        nop
        lw t0, 0xc4(sp)
        lw t1, 0x84(v0)
        sw t0, 0x0(t1)
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
    tag_replacement_check_guard:
        lui t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) >> 16)
        ori t0, t0, ((TagTeam.tag_setup_boss_resume_native_entry + 17) & 0xFFFF)
        lbu t1, 0x0(t0)
        ori t2, r0, 0x80
        bne t1, t2, tag_replacement_set_guard_countdown
        ori t1, r0, 0x1
        sb t1, 0x0(t0)
        jr ra
        nop
    tag_replacement_set_guard_countdown:
        ori t1, r0, 0x3
        sb t1, 0x0(t0)
        jr ra
        nop
        tag_replacement_check_last_hit_port:
        addu t2, a2, t9
        lb t4, 0x2b(t2)
        bltz t4, tag_replacement_resume_no_last_hit
        lw t1, 0x78(t2)
        lw t1, 0x84(t1)
        j K76TugMode.tug_increment_recipient_stock_check
        nop
    tag_replacement_resume_no_last_hit:
        j K76TugMode.tug_death_no_last_hit
        nop
        legacy_tug_dispatch_store_word: // original emitted word; overlapping legacy references preserved
        sd r0, 0x0(t8)
        tag_replacement_check_constructor_kind:
        lw t0, 0x0(a0)
        ori t1, r0, 0xc
        beq t0, t1, tag_replacement_call_native_constructor
        nop
        j Global.native.make_fighter_
        nop
    tag_replacement_call_native_constructor:
        lui t1, (((K76TagReplacement.legacy_tug_dispatch_store_word) + 0x8000) >> 16)
        jal Global.native.make_fighter_
        sb t0, K76TagReplacement.legacy_tug_dispatch_store_word & 0xFFFF(t1)
        lui t1, (((K76TagReplacement.legacy_tug_dispatch_store_word) + 0x8000) >> 16)
        ori t0, r0, 0xff
        sb t0, K76TagReplacement.legacy_tug_dispatch_store_word & 0xFFFF(t1)
        j K76TagTeamSwap.swap_constructor_resume
        nop
        nop
        nop
        lui t6, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t6, VsRemixMenu.vs_mode_flag & 0xFFFF(t6)
        ori t7, r0, 0x2
        beq t6, t7, tag_replacement_check_saved_dispatch
        nop
        lui t6, ((Global.current_screen + 0x8000) >> 16)
        lb t6, Global.current_screen & 0xFFFF(t6)
        ori t7, r0, 0x36
        bne t6, t7, tag_replacement_resume_tag_constructor
        nop
        b tag_replacement_check_master_hand
        nop
    tag_replacement_check_saved_dispatch:
        lui t6, ((K76TagReplacement.legacy_tug_dispatch_store_word) >> 16)
        ori t6, t6, ((K76TagReplacement.legacy_tug_dispatch_store_word) & 0xFFFF)
        lbu t6, 0x0(t6)
        ori t7, r0, 0xff
        beq t6, t7, tag_replacement_check_master_hand
        ori t7, r0, 0xc
        bne t6, t7, tag_replacement_resume_tag_constructor
        nop
        b tag_replacement_restore_saved_link
        nop
    tag_replacement_check_master_hand:
        lw v0, 0x84(a0)
        beqz v0, tag_replacement_resume_tag_constructor
        nop
        lw t6, 0x8(v0)
        ori t7, r0, 0xc
        bne t6, t7, tag_replacement_resume_tag_constructor
        nop
    tag_replacement_restore_saved_link:
        lui t6, ((K76TagReplacement.legacy_tag_link_storage) >> 16)
        ori t6, t6, ((K76TagReplacement.legacy_tag_link_storage) & 0xFFFF)
        lbu t6, 0x0(t6)
        beqz t6, tag_replacement_refresh_boss_target
        nop
        lw v0, 0x84(a0)
        beqz v0, tag_replacement_resume_boss_constructor
        nop
        lui t6, ((K76TagReplacement.legacy_tag_link_storage_next) >> 16)
        ori t6, t6, ((K76TagReplacement.legacy_tag_link_storage_next) & 0xFFFF)
        lw t6, 0x0(t6)
        sw t6, 0x0(v0)
    tag_replacement_refresh_boss_target:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw a0, 0x18(sp)
        jal SinglePlayerModes.mh_refresh_target_
        nop
        lw a0, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
    tag_replacement_resume_boss_constructor:
        j Global.native_entry.boss.revival_clear_resume
        nop
    tag_replacement_resume_tag_constructor:
        j TagTeam.tag_setup_boss_resume_native_entry
        nop
    if pc() - tag_team_relation_mask_ != 0x20C {
        error "tag_replacement_and_resource_hooks_ recovered size changed"
    }

    // Record original fighter link around construction and clear temporary owner state.
    legacy_tag_link_storage: // original emitted word; overlapping legacy references preserved
    nop // original zero word between recovered routines
    legacy_tag_link_storage_next: // original emitted word; overlapping legacy references preserved
    nop // original zero word between recovered routines
    tag_constructor_link_handoff_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        lw t0, 0xd4(sp)
        lui t2, ((K76TagReplacement.legacy_tag_link_storage_next) >> 16)
        ori t2, t2, ((K76TagReplacement.legacy_tag_link_storage_next) & 0xFFFF)
        sw t0, 0x0(t2)
        lui t2, ((K76TagReplacement.legacy_tag_link_storage) >> 16)
        ori t2, t2, ((K76TagReplacement.legacy_tag_link_storage) & 0xFFFF)
        ori t3, r0, 0x1
        sb t3, 0x0(t2)
        jal Global.native.make_fighter_
        nop
        lw t0, 0xd4(sp)
        lw t1, 0x84(v0)
        sw t0, 0x0(t1)
        lui t2, ((K76TagReplacement.legacy_tag_link_storage) >> 16)
        ori t2, t2, ((K76TagReplacement.legacy_tag_link_storage) & 0xFFFF)
        sb r0, 0x0(t2)
        lui t2, ((K76TagReplacement.legacy_tag_link_storage_next) >> 16)
        ori t2, t2, ((K76TagReplacement.legacy_tag_link_storage_next) & 0xFFFF)
        sw r0, 0x0(t2)
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
    if pc() - tag_constructor_link_handoff_ != 0x64 {
        error "tag_constructor_link_handoff_ recovered size changed"
    }

}
