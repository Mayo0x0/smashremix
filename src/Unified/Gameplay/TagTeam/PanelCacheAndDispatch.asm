// Existing K76 resident source; emitted in the original layout order.
scope K76TagPanelCache {
    // Read character-select panel records, validate cached object and state words; retain existing return conventions.
    legacy_css_panel_cache_base: // existing K76 zero-filled storage
    fill 0x10, 0
    legacy_css_panel_cache_next: // existing K76 zero-filled storage
    fill 0x10, 0
    legacy_css_panel_cache_tail: // existing K76 zero-filled storage
    fill 0x10, 0
    css_cached_panel_validation_:
        sll t1, s0, 0x3
    css_cache_entry:
        sll t2, s0, 0x1
        addu t1, t1, t2
        lui t0, ((Joypad.struct) >> 16)
        ori t0, t0, (Joypad.struct & 0xFFFF)
        addu t0, t0, t1
        lb t1, 0x8(t0)
        slti t2, t1, -0x8
        bnez t2, css_cache_refresh
        nop
        slti t2, t1, 0x9
        beqz t2, css_cache_refresh
        nop
        lb t1, 0x9(t0)
        slti t2, t1, -0x8
        bnez t2, css_cache_refresh
        nop
        slti t2, t1, 0x9
        beqz t2, css_cache_refresh
        nop
        lw t2, 0x74(s1)
        beqz t2, css_cache_clear_invalid_panel
        sll t3, s0, 0x2
        lw t4, 0x1c(t2)
        lw t5, 0x20(t2)
        lui t6, ((K76TagPanelCache.legacy_css_panel_cache_base) >> 16)
        ori t6, t6, ((K76TagPanelCache.legacy_css_panel_cache_base) & 0xFFFF)
        addu t6, t6, t3
        lw t7, 0x0(t6)
        bne t7, s1, css_cache_store_panel_owner
        nop
        lui t7, ((K76TagPanelCache.legacy_css_panel_cache_next) >> 16)
        ori t7, t7, ((K76TagPanelCache.legacy_css_panel_cache_next) & 0xFFFF)
        addu t7, t7, t3
        lw t8, 0x0(t7)
        bne t8, t4, css_cache_store_panel_links
        nop
        lui t9, ((K76TagPanelCache.legacy_css_panel_cache_tail) >> 16)
        ori t9, t9, ((K76TagPanelCache.legacy_css_panel_cache_tail) & 0xFFFF)
        addu t9, t9, t3
        lw t8, 0x0(t9)
        bne t8, t5, css_cache_store_panel_links
        nop
        ori v0, r0, 0x1
        jr ra
        nop
    css_cache_refresh:
        lw t2, 0x74(s1)
        beqz t2, css_cache_clear_invalid_panel
        sll t3, s0, 0x2
        lw t4, 0x1c(t2)
        lw t5, 0x20(t2)
        lui t6, ((K76TagPanelCache.legacy_css_panel_cache_base) >> 16)
        ori t6, t6, ((K76TagPanelCache.legacy_css_panel_cache_base) & 0xFFFF)
        addu t6, t6, t3
        sw s1, 0x0(t6)
        b css_cache_store_panel_links
        nop
    css_cache_store_panel_owner:
        sw s1, 0x0(t6)
    css_cache_store_panel_links:
        lui t7, ((K76TagPanelCache.legacy_css_panel_cache_next) >> 16)
        ori t7, t7, ((K76TagPanelCache.legacy_css_panel_cache_next) & 0xFFFF)
        addu t7, t7, t3
        sw t4, 0x0(t7)
        lui t9, ((K76TagPanelCache.legacy_css_panel_cache_tail) >> 16)
        ori t9, t9, ((K76TagPanelCache.legacy_css_panel_cache_tail) & 0xFFFF)
        addu t9, t9, t3
        sw t5, 0x0(t9)
        or v0, r0, r0
        jr ra
        nop
    css_cache_clear_invalid_panel:
        sll t3, s0, 0x2
        lui t6, ((K76TagPanelCache.legacy_css_panel_cache_base) >> 16)
        ori t6, t6, ((K76TagPanelCache.legacy_css_panel_cache_base) & 0xFFFF)
        addu t6, t6, t3
        sw r0, 0x0(t6)
        or v0, r0, r0
        jr ra
        nop
    if pc() - css_cached_panel_validation_ != 0x134 {
        error "css_cached_panel_validation_ recovered size changed"
    }

    // Existing panel cache reset and per-port dispatch helpers.
    css_panel_cache_and_dispatch_:
        sll t2, s0, 0x2
        lui t3, ((K76TagPanelCache.legacy_css_panel_cache_base) >> 16)
        ori t3, t3, ((K76TagPanelCache.legacy_css_panel_cache_base) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        lui t0, ((K76TagSwapStorage.request_lanes + 4) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 4) & 0xFFFF)
        addu t0, t0, s0
        ori t1, r0, 0x1
        sb t1, 0x0(t0)
        lui t0, (K76TagSwapStorage.request_lanes >> 16)
        ori t0, t0, (K76TagSwapStorage.request_lanes & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
        j K76TagTeamSwap.next_swap_port
        nop
        tag_swap_dispatch_check_action:
        lw t4, 0x24(s2)
        sltiu t5, t4, 0xa
        bnez t5, swap_dispatch_clear_rejected_request
        lw t6, 0x8(s2)
        ori t7, r0, 0xc
        beq t6, t7, swap_dispatch_check_admission
        addiu t5, t4, -0x4f
        sltiu t5, t5, 0x2
        bnez t5, swap_dispatch_check_cpu
        addiu t5, t4, -0x5c
        sltiu t5, t5, 0x4
        bnez t5, swap_dispatch_check_cpu
        addiu t5, t4, -0x69
        sltiu t5, t5, 0x2f
        bnez t5, swap_dispatch_check_cpu
        addiu t5, t4, -0xa6
        sltiu t5, t5, 0x17
        bnez t5, swap_dispatch_check_cpu
        sltiu t5, t4, 0xbe
        beqz t5, swap_dispatch_check_cpu
        nop
        j swap_dispatch_resume_admission
        nop
    swap_dispatch_check_admission:
        lw t9, 0x68(sp)
        bnez t9, swap_dispatch_resume_admission
        nop
        ori t7, r0, 0xdd
        bne t4, t7, swap_dispatch_check_cpu
        nop
        jal css_cached_panel_validation_
        nop
        bnez v0, swap_dispatch_resume_admission
        nop
    swap_dispatch_check_cpu:
        j K76TagTeamSwap.check_cpu_swap
        nop
    swap_dispatch_clear_rejected_request:
        j K76TagTeamSwap.clear_rejected_request
        nop
    swap_dispatch_resume_admission:
        j K76TagTeamSwap.swap_admission_resume
        lw t3, 0x3c(sp)
        tag_panel_cache_lookup_port_entry:
        sll t2, s0, 0x2
        lui t3, ((K76TagPanelCache.legacy_css_panel_cache_base) >> 16)
        ori t3, t3, ((K76TagPanelCache.legacy_css_panel_cache_base) & 0xFFFF)
        addu t3, t3, t2
        sw r0, 0x0(t3)
        j K76TagTeamSwap.next_swap_port
        nop
        ori at, r0, 0xc
        bne t6, at, grab_immunity_resume_original
        nop
        lui t0, ((Global.current_screen + 0x8000) >> 16)
        lb t0, Global.current_screen & 0xFFFF(t0)
        ori t1, r0, 0x1
        bne t0, t1, grab_immunity_resume_native_skip
        nop
        lbu t0, 0x23(s0)
        bnez t0, grab_immunity_resume_original
        nop
    grab_immunity_resume_native_skip:
        j Hitbox.force_grab_immunity_._j_0x800E60A0
        nop
    grab_immunity_resume_original:
        j Hitbox.force_grab_immunity_._original
        nop
    if pc() - css_cached_panel_validation_ != 0x268 {
        error "css_panel_cache_and_dispatch_ recovered size changed"
    }

    // Existing team relationship mask used by the Tag Team CPU and port-selection paths.
}
