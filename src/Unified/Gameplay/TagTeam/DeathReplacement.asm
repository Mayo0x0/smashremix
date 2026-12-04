    // Existing Tag Team death replacement: queue selection, damage/charge ownership, fighter construction and object reference repair.
    // a0 = outgoing fighter object. The native fighter record is at object + 0x84.
    // Resolve short or long queue state first, then use the original constructor.
    // The constructor tail updates item/projectile references and restores the HUD.
    // Do not combine this path with the manual swap frame: their saved slots differ.
    load_next_char_on_death_:
        // The death replacement path has a distinct stack frame and pending-damage ownership.
        addiu sp, sp, -0xb8
        sw a0, 0xac(sp)
        sw a0, 0x8(sp)
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x2
        bne t0, t1, death_constructor_clear_guard_and_return
        sw ra, 0xb0(sp)
        lw a1, 0x84(a0)
        lbu t0, 0xd(a1)
        lui t4, (TagTeam.K76_PENDING_DAMAGE_TICKS >> 16)
        ori t4, t4, (TagTeam.K76_PENDING_DAMAGE_TICKS & 0xFFFF)
        addu t4, t4, t0
        sb r0, 0x0(t4)
        lui t4, (TagTeam.K76_PENDING_DAMAGE_SLOT >> 16)
        ori t4, t4, (TagTeam.K76_PENDING_DAMAGE_SLOT & 0xFFFF)
        addu t4, t4, t0
        ori t6, r0, 0xff
        sb t6, 0x0(t4)
        lui at, (StockMode.initial_stock_count_table >> 16)
        ori at, at, (StockMode.initial_stock_count_table & 0xFFFF)
        addu at, at, t0
        lbu at, 0x0(at)
        sll t1, t0, 0x3
        sll t2, t0, 0x4
        addu t1, t1, t2
        lui t8, (TagTeam.character_queues >> 16)
        ori t8, t8, (TagTeam.character_queues & 0xFFFF)
        addu t8, t8, t1
        lbu s0, 0x14(a1)
        lui t3, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t3, VsRemixMenu.tag_tug_flag & 0xFFFF(t3)
        bnez t3, death_load_check_long_queue_initialized
        nop
        jal K76TagCPUState.tag_cpu_clear_port_state_bytes_
        nop
        nop
        nop
        lui t2, (TagTeam.hold_counter >> 16)
        ori t2, t2, (TagTeam.hold_counter & 0xFFFF)
        addu t2, t2, t0
        lbu t2, 0x0(t2)
        bnez t2, death_load_validate_short_roster_count
        nop
        ori t2, r0, 0x1
    death_load_validate_short_roster_count:
        addiu t3, at, 0x1
        sltu t1, t2, t3
        bnez t1, death_load_read_short_queue_fallback
        nop
        lui t4, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t4, t4, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t4, t4, t0
        lbu t5, 0x0(t4)
        sltiu t6, t5, 0x6
        beqz t6, death_load_read_short_queue_cooldown
        nop
        lui t6, (TagTeam.saved_damage >> 16)
        ori t6, t6, (TagTeam.saved_damage & 0xFFFF)
        addu t6, t6, t0
        lbu t7, 0x0(t6)
        ori t1, r0, 0x1
        sllv t1, t1, t5
        or t7, t7, t1
        sb t7, 0x0(t6)
    death_load_read_short_queue_cooldown:
        lui t4, (TagTeam.swap_cooldown >> 16)
        ori t4, t4, (TagTeam.swap_cooldown & 0xFFFF)
        addu t4, t4, t0
        lbu at, 0x0(t4)
        lui t6, (TagTeam.saved_damage >> 16)
        ori t6, t6, (TagTeam.saved_damage & 0xFFFF)
        addu t6, t6, t0
        lbu t7, 0x0(t6)
        or t3, t2, r0
    death_load_wrap_short_queue_index:
        sltu t1, at, t2
        bnez t1, death_load_check_eliminated_slot_mask
        nop
        or at, r0, r0
    death_load_check_eliminated_slot_mask:
        ori t1, r0, 0x1
        sllv t1, t1, at
        and t1, t7, t1
        beqz t1, death_load_advance_short_queue_index
        nop
        addiu at, at, 0x1
        addiu t3, t3, -0x1
        bnez t3, death_load_wrap_short_queue_index
        nop
        or at, r0, r0
    death_load_advance_short_queue_index:
        addiu t1, at, 0x1
        sltu t3, t1, t2
        bnez t3, death_load_store_short_queue_cooldown
        nop
        or t1, r0, r0
    death_load_store_short_queue_cooldown:
        sb t1, 0x0(t4)
        b death_load_check_selected_slot_range
        nop
    death_load_check_long_queue_initialized:
        lui t4, (K76_LONG_QUEUE_INITIALIZED >> 16)
        ori t4, t4, (K76_LONG_QUEUE_INITIALIZED & 0xFFFF)
        addu t4, t4, t0
        lbu t5, 0x0(t4)
        beqz t5, death_load_read_fallback_slot_count
        nop
        lui t4, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t4, t4, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t4, t4, t0
        lbu t5, 0x0(t4)
        lui t6, (K76_LONG_QUEUE_ELIMINATED >> 16)
        ori t6, t6, (K76_LONG_QUEUE_ELIMINATED & 0xFFFF)
        addu t6, t6, t0
        lbu t7, 0x0(t6)
        beqz t7, death_load_advance_long_queue_head
        nop
        sb r0, 0x0(t6)
        b death_load_read_long_queue_character
        nop
    death_load_advance_long_queue_head:
        addiu t5, t5, 0x1
        andi t5, t5, 0xff
        sb t5, 0x0(t4)
    death_load_read_long_queue_character:
        lui t6, (K76_LONG_QUEUE_ROSTER >> 16)
        ori t6, t6, (K76_LONG_QUEUE_ROSTER & 0xFFFF)
        sll t7, t0, 0x8
        addu t6, t6, t7
        addu t6, t6, t5
        lbu at, 0x0(t6)
        lui t6, (TagTeam.hold_counter >> 16)
        ori t6, t6, (TagTeam.hold_counter & 0xFFFF)
        addu t6, t6, t0
        lbu t7, 0x0(t6)
        bnez t7, death_load_wrap_long_queue_active_slot
        nop
        ori t7, r0, 0x1
    death_load_wrap_long_queue_active_slot:
        sltu t6, at, t7
        bnez t6, death_load_store_long_queue_active_slot
        nop
        or at, r0, r0
    death_load_store_long_queue_active_slot:
        lui t6, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t6, t6, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t6, t6, t0
        sb at, 0x0(t6)
        b death_load_check_selected_slot_range
        nop
    death_load_read_fallback_slot_count:
        lui t6, (TagTeam.hold_counter >> 16)
        ori t6, t6, (TagTeam.hold_counter & 0xFFFF)
        addu t6, t6, t0
        lbu t7, 0x0(t6)
        bnez t7, death_load_advance_fallback_slot
        nop
        ori t7, r0, 0x1
    death_load_advance_fallback_slot:
        lui t6, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t6, t6, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t6, t6, t0
        lbu at, 0x0(t6)
        addiu at, at, 0x1
        sltu t5, at, t7
        bnez t5, death_load_store_fallback_slot
        nop
        or at, r0, r0
    death_load_store_fallback_slot:
        sb at, 0x0(t6)
        b death_load_check_selected_slot_range
        nop
    death_load_read_short_queue_fallback:
        lui t4, (TagTeam.swap_cooldown >> 16)
        ori t4, t4, (TagTeam.swap_cooldown & 0xFFFF)
        addu t4, t4, t0
        lbu at, 0x0(t4)
        lui t2, (TagTeam.hold_counter >> 16)
        ori t2, t2, (TagTeam.hold_counter & 0xFFFF)
        addu t2, t2, t0
        lbu t2, 0x0(t2)
        bnez t2, death_load_wrap_fallback_index
        nop
        ori t2, r0, 0x1
    death_load_wrap_fallback_index:
        sltu t1, at, t2
        bnez t1, death_load_store_fallback_active_slot
        nop
        or at, r0, r0
    death_load_store_fallback_active_slot:
        lui t6, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t6, t6, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t6, t6, t0
        sb at, 0x0(t6)
        addiu t1, at, 0x1
        sltu t3, t1, t2
        bnez t3, death_load_store_fallback_cooldown
        nop
        or t1, r0, r0
    death_load_store_fallback_cooldown:
        sb t1, 0x0(t4)
    death_load_check_selected_slot_range:
        sltiu t4, at, 0x6
        beqz t4, death_constructor_clear_guard_and_return
        nop
        or t5, at, r0
        lui t6, (TagTeam.initial_slots >> 16)
        ori t6, t6, (TagTeam.initial_slots & 0xFFFF)
        ori t7, r0, 0x6
        multu t0, t7
        mflo t7
        addu t6, t6, t7
        addu t6, t6, t5
        lbu t5, 0x0(t6)
        lui t6, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t6, t6, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t6, t6, t0
        sb t5, 0x0(t6)
        sll at, at, 0x2
        addu t8, t8, at
        b death_constructor_read_character_id
        nop
    death_constructor_resume:
        sw ra, 0xa8(sp)
        lw t0, 0xb4(sp)
        lw t1, 0x84(v0)
        sw t0, 0x0(t1)
        b K76TagStockIcons.stock_icon_render_resume_
        sw v0, 0xac(sp)
    death_constructor_read_character_id:
        lbu t1, 0x0(t8)
        ori t2, r0, 0x1b
        beql t1, t2, death_constructor_check_sonic_variant
        lbu t1, 0x3(t8)
    death_constructor_check_sonic_variant:
        lbu t3, 0x2(t8)
        ori t7, r0, 0x3b
        bne t1, t7, death_constructor_check_forced_reload
        lbu t7, 0x3(t8)
        ori t4, r0, 0x1
        bnel t7, t4, death_constructor_store_sonic_variant
        ori t4, r0, 0x0
    death_constructor_store_sonic_variant:
        lui t9, (Sonic.classic_table >> 16)
        ori t9, t9, (Sonic.classic_table & 0xFFFF)
        addu t9, t9, t0
        lbu t7, 0x0(t9)
        sb t4, 0x0(t9)
        bne t4, t7, death_constructor_reset_display_lists
        lbu t2, 0x1(t8)
    death_constructor_check_forced_reload:
        lui t9, ((TagTeam.tag_setup_boss_resume_native_entry + 16) >> 16)
        ori t9, t9, ((TagTeam.tag_setup_boss_resume_native_entry + 16) & 0xFFFF)
        lbu t9, 0x0(t9)
        bnez t9, death_constructor_reset_display_lists
        lbu t2, 0x1(t8)
        lw t2, 0x8(a1)
        beq t1, t2, death_constructor_update_costume
        lbu t2, 0x1(t8)
    death_constructor_reset_display_lists:
        lui t9, ((TagTeam.tag_setup_boss_resume_native_entry + 16) >> 16)
        ori t9, t9, ((TagTeam.tag_setup_boss_resume_native_entry + 16) & 0xFFFF)
        sb r0, 0x0(t9)
        jal CharEnvColor.reset_custom_display_lists_
        lw a0, 0x8(a1)
        lw a0, 0xac(sp)
        lw a1, 0x84(a0)
        addiu t8, sp, 0x5c
        lui t5, 0x8011
        ori t5, t5, 0x6dd0
        addiu t9, t5, 0x3c
    death_constructor_copy_native_record_loop:
        lw t7, 0x0(t5)
        addiu t5, t5, 0xc
        addiu t8, t8, 0xc
        sw t7, -0xc(t8)
        lw t6, -0x8(t5)
        sw t6, -0x8(t8)
        lw t7, -0x4(t5)
        bne t5, t9, death_constructor_copy_native_record_loop
        sw t7, -0x4(t8)
        lw t7, 0x0(t5)
        sw t7, 0x0(t8)
        sw t1, 0x5c(sp)
        lbu t7, 0xc(a1)
        sb t7, 0x70(sp)
        sb t0, 0x71(sp)
        lbu t7, 0xe(a1)
        sb t7, 0x72(sp)
        sb t2, 0x73(sp)
        sb t3, 0x74(sp)
        lbu t7, 0x12(a1)
        sb t7, 0x75(sp)
        lbu t7, 0x13(a1)
        sb t7, 0x76(sp)
        sb s0, 0x77(sp)
        ori t7, r0, 0xc0
        sb t7, 0x7b(sp)
        sw r0, 0x80(sp)
        lw t7, 0x20(a1)
        sw t7, 0x84(sp)
        lw t7, 0x1b0(a1)
        sw t7, 0x88(sp)
        lw t7, 0x9d0(a1)
        sw t7, 0x94(sp)
        lw t7, 0x0(a1)
        lbu t0, 0xd(a1)
        sw t0, 0x18(sp)
        jal Global.native_entry.fighter.destroy_fighter
        sw t7, 0xb4(sp)
        nop
        nop
        jal CharacterSelect.get_heap_slot_for_char_id_
        lw a0, 0x5c(sp)
        bltz v0, death_constructor_prepare_heap_search
        sltiu t4, v0, 0x4
        bnez t4, death_constructor_call_replacement_hook
        nop
    death_constructor_prepare_heap_search:
        lw t0, 0x18(sp)
        nop
        nop
        lui t6, ((Global.vs.p1) >> 16)
        ori t6, t6, (Global.vs.p1 & 0xFFFF)
        ori t8, r0, Global.vs.P_DIFF
        multu t0, t8
        mflo t7
        addu t6, t6, t7
        lw t1, 0x5c(sp)
        sb t1, 0x3(t6)
        lui at, (CharacterSelect.dynamic_css.heap_slot_0.heap_pointer >> 16)
        ori at, at, (CharacterSelect.dynamic_css.heap_slot_0.heap_pointer & 0xFFFF)
        ori t0, r0, 0x1c
        ori t5, r0, 0x0
        lui t1, 0x800a
        lb t1, 0x4d2b(t1)
        lui t2, 0x800a
        lb t2, 0x4d9f(t2)
        lui t3, 0x800a
        lb t3, 0x4e13(t3)
        lui t4, 0x800a
        lb t4, 0x4e87(t4)
    death_constructor_scan_heap_slot:
        lw t6, 0x4(at)
        addiu t7, at, 0x8
        ori t8, r0, 0x4
        beql t0, t6, death_constructor_publish_selected_heap
        or v0, at, r0
    death_constructor_check_reserved_heap_characters:
        beq t6, t1, death_constructor_next_heap_slot
        nop
        beq t6, t2, death_constructor_next_heap_slot
        nop
        beq t6, t3, death_constructor_next_heap_slot
        nop
        beq t6, t4, death_constructor_next_heap_slot
        nop
        addiu t8, t8, -0x1
        bltz t8, death_constructor_reset_heap_slot
        lb t6, 0x0(t7)
        bne t0, t6, death_constructor_check_reserved_heap_characters
        addiu t7, t7, 0x1
    death_constructor_reset_heap_slot:
        jal CharacterSelect.reset_heap_slot_
        or a0, t5, r0
        lui t3, 0x800d
        ori t3, t3, 0x62e0
        lw t6, 0x18(t3)
        sll t5, t6, 0x3
        lui t0, ((file_table) >> 16)
        ori t0, t0, ((file_table) & 0xFFFF)
        addu t5, t0, t5
        lw at, 0x0(v0)
        lw t1, 0x4(at)
        addiu t2, r0, -0x10
        addiu t1, t1, 0xf
        and t1, t1, t2
        lw t2, 0x8(at)
        ori t7, r0, 0x0
        lw t8, 0xc(v0)
        subu t6, t6, t8
        sw t6, 0x18(t3)
    death_constructor_scan_loaded_files:
        beq t0, t5, death_constructor_compact_loaded_files
        lw t3, 0x4(t0)
        beql t3, t1, death_constructor_compact_loaded_files
        or t7, t0, r0
        b death_constructor_scan_loaded_files
        addiu t0, t0, 0x8
    death_constructor_compact_loaded_files:
        sll t1, t8, 0x3
        addu a0, t7, t1
        subu a2, t5, a0
        beqz a2, death_constructor_publish_selected_heap
        or at, v0, r0
        sw v0, 0x4(sp)
        jal Global.native.copy_bytes_
        or a1, t7, r0
        b death_constructor_publish_selected_heap
        lw at, 0x4(sp)
    death_constructor_next_heap_slot:
        addiu at, at, 0x10
        addiu t5, t5, 0x1
        bnez t5, death_constructor_scan_heap_slot
        nop
    death_constructor_publish_selected_heap:
        lui t0, (CharacterSelect.dynamic_css.alt_heap_pointer >> 16)
        ori t0, t0, (CharacterSelect.dynamic_css.alt_heap_pointer & 0xFFFF)
        lw t1, 0x0(at)
        sw t1, 0x0(t0)
        lw a0, 0x5c(sp)
        sw a0, 0x4(at)
        lui t0, (TagTeam.load_all_files_.always_load >> 16)
        ori t0, t0, (TagTeam.load_all_files_.always_load & 0xFFFF)
        ori t1, r0, 0x1
        sw t1, 0x0(t0)
        lui t1, 0x800d
        ori t1, t1, 0x62e0
        lw t6, 0x18(t1)
        sw t6, 0xc(at)
        sw at, 0x4(sp)
        jal Global.native.setup_fighter_kind_files_
        lw a0, 0x5c(sp)
        jal TagTeam.load_variants_in_same_slot_
        lw a0, 0x4(sp)
        lui t0, (CharacterSelect.dynamic_css.alt_heap_pointer >> 16)
        ori t0, t0, (CharacterSelect.dynamic_css.alt_heap_pointer & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (TagTeam.load_all_files_.always_load >> 16)
        ori t0, t0, (TagTeam.load_all_files_.always_load & 0xFFFF)
        sw r0, 0x0(t0)
        lw at, 0x4(sp)
        lui t1, 0x800d
        ori t1, t1, 0x62e0
        lw t6, 0x18(t1)
        lw t5, 0xc(at)
        subu t6, t6, t5
        sw t6, 0xc(at)
        jal Global.native.setup_all_playable_fighter_files_
        nop
    death_constructor_call_replacement_hook:
        jal K76TagReplacement.tag_replacement_and_resource_hooks_
        addiu a0, sp, 0x5c
        or a0, v0, r0
        jal Global.native.enable_fighter_control_
        sw a0, 0xac(sp)
        lw a0, 0xac(sp)
        lw a1, 0x84(a0)
        lw t0, 0x8(a1)
        ori t9, r0, 0xc
        beq t0, t9, death_constructor_refresh_master_hand_target
        nop
        ori t9, r0, 0x8
        beq t0, t9, death_constructor_set_character_specific_word
        ori t9, r0, 0x30
        beql t0, t9, death_constructor_set_character_specific_word
        nop
        b death_constructor_check_tag_tug_mode
        sw r0, 0xadc(a1)
    death_constructor_set_character_specific_word:
        ori t9, r0, 0x8
        sw t9, 0xadc(a1)
        b death_constructor_check_tag_tug_mode
        nop
    death_constructor_refresh_master_hand_target:
        jal SinglePlayerModes.mh_refresh_target_
        or a0, a0, r0
        lw a0, 0xac(sp)
        lw a1, 0x84(a0)
    death_constructor_check_tag_tug_mode:
        lbu t0, 0xd(a1)
        lui t9, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t9, VsRemixMenu.tag_tug_flag & 0xFFFF(t9)
        beqz t9, death_constructor_check_master_hand_hud
        nop
        lui t4, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t4, t4, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t4, t4, t0
        lbu t5, 0x0(t4)
        lui t6, (TagTeam.K76_LONG_QUEUE_DAMAGE >> 16)
        ori t6, t6, (TagTeam.K76_LONG_QUEUE_DAMAGE & 0xFFFF)
        sll t7, t0, 0xa
        addu t6, t6, t7
        sll t7, t5, 0x2
        addu t6, t6, t7
        lw t6, 0x0(t6)
        lw t7, 0x2c(a1)
        subu t8, t6, t7
        beqz t8, death_constructor_record_pending_damage_slot
        nop
        or a0, a1, r0
        jal Character.add_percent_
        or a1, t8, r0
        lw a0, 0xac(sp)
        lw a1, 0x84(a0)
        lbu t0, 0xd(a1)
    death_constructor_record_pending_damage_slot:
        lui t4, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t4, t4, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t4, t4, t0
        lbu t5, 0x0(t4)
        lui t4, (TagTeam.K76_PENDING_DAMAGE_SLOT >> 16)
        ori t4, t4, (TagTeam.K76_PENDING_DAMAGE_SLOT & 0xFFFF)
        addu t4, t4, t0
        sb t5, 0x0(t4)
        lui t4, (TagTeam.K76_PENDING_DAMAGE_TICKS >> 16)
        ori t4, t4, (TagTeam.K76_PENDING_DAMAGE_TICKS & 0xFFFF)
        addu t4, t4, t0
        ori t5, r0, 0x3
        sb t5, 0x0(t4)
    death_constructor_check_master_hand_hud:
        lui t7, ((K76TagSwapStorage.relation_lanes + 8) >> 16)
        ori t7, t7, ((K76TagSwapStorage.relation_lanes + 8) & 0xFFFF)
        addu t7, t7, t0
        lw t9, 0x8(a1)
        ori t8, r0, 0xc
        bne t9, t8, death_constructor_restore_native_hud_fields
        nop
        ori t9, r0, 0x2
        sb t9, 0x0(t7)
        b death_constructor_restore_match_hud_and_links
        nop
    death_constructor_restore_native_hud_fields:
        sb r0, 0x0(t7)
        lui t7, 0x8013
        ori t7, t7, 0x1598
        ori t8, r0, 0x6c
        multu t0, t8
        mflo t0
        addu t7, t7, t0
        lw t7, 0x60(t7)
        lw t7, 0x74(t7)
        lw t0, 0x9c8(a1)
        lw t0, 0x340(t0)
        lw t8, 0x8(t0)
        lw t0, 0x34(t8)
        sw t0, 0x44(t7)
        lh t1, 0x14(t7)
        mtc1 t1, f2
        cvt.s.w f2, f2
        lh t0, 0x16(t7)
        mtc1 t0, f4
        cvt.s.w f4, f4
        lh t0, 0x4(t8)
        bnezl t1, death_constructor_check_hud_halfword
        sh t0, 0x14(t7)
    death_constructor_check_hud_halfword:
        beqzl t1, death_constructor_restore_hud_position
        sw r0, 0x18(t7)
    death_constructor_restore_hud_position:
        mtc1 t0, f12
        cvt.s.w f12, f12
        lh t0, 0x6(t8)
        sh t0, 0x16(t7)
        mtc1 t0, f14
        cvt.s.w f14, f14
        lui t0, 0x3f00
        mtc1 t0, f6
        sub.s f2, f2, f12
        sub.s f4, f4, f14
        mul.s f2, f2, f6
        mul.s f4, f4, f6
        lwc1 f12, 0x58(t7)
        lwc1 f14, 0x5c(t7)
        add.s f2, f12, f2
        add.s f4, f14, f4
        swc1 f2, 0x58(t7)
        swc1 f4, 0x5c(t7)
        lw t0, 0x2c(t8)
        sw t0, 0x3c(t7)
    death_constructor_restore_match_hud_and_links:
        lui t7, 0x8013
        ori t7, t7, 0x17cc
        lw a0, 0xac(sp)
        lw a1, 0x84(a0)
        lbu t0, 0xd(a1)
        addu t7, t7, t0
        sb r0, 0x0(t7)
        lui t6, ((Global.vs.p1) >> 16)
        ori t6, t6, (Global.vs.p1 & 0xFFFF)
        ori t8, r0, Global.vs.P_DIFF
        multu t0, t8
        mflo t7
        addu t6, t6, t7
        sw a0, 0x58(t6)
        lw t1, 0x5c(sp)
        sb t1, 0x3(t6)
        lbu t2, 0x73(sp)
        sb t2, 0x6(t6)
        lbu t3, 0x74(sp)
        sb t3, 0x7(t6)
        lw a0, 0x8(sp)
        jal K76TagCPUState.tag_cpu_restore_capture_and_check_guard_
        lw a1, 0xac(sp)
        lw a0, 0xac(sp)
        lw a1, 0x84(a0)
        jal refresh_boss_hud_after_replacement_
        nop
        lw a0, 0xac(sp)
        lw a1, 0x84(a0)
        lw t0, 0x8(sp)
        lui at, 0x8004
        lw at, 0x6700(at)
    death_constructor_scan_item_owners:
        beqz at, death_constructor_load_projectile_list
        nop
        lw t1, 0x84(at)
        beqz t1, death_constructor_next_item
        nop
        lw t2, 0x8(t1)
        beql t2, t0, death_constructor_rebind_item_secondary_owner
        sw a0, 0x8(t1)
    death_constructor_rebind_item_secondary_owner:
        lw t2, 0x180(t1)
        beql t2, t0, death_constructor_rebind_item_tertiary_owner
        sw a0, 0x180(t1)
    death_constructor_rebind_item_tertiary_owner:
        lw t2, 0x1c4(t1)
        beql t2, t0, death_constructor_next_item
        sw a0, 0x1c4(t1)
    death_constructor_next_item:
        b death_constructor_scan_item_owners
        lw at, 0x4(at)
    death_constructor_load_projectile_list:
        lui at, 0x8004
        lw at, 0x6838(at)
    death_constructor_scan_projectile_owners:
        beqz at, death_constructor_clear_guard_and_return
        nop
        lw t1, 0x84(at)
        beqz t1, death_constructor_next_projectile
        nop
        lw t2, 0x8(t1)
        beql t2, t0, death_constructor_next_projectile
        sw a0, 0x8(t1)
    death_constructor_next_projectile:
        b death_constructor_scan_projectile_owners
        lw at, 0x20(at)
    death_constructor_clear_guard_and_return:
        lui t9, ((TagTeam.tag_setup_boss_resume_native_entry + 16) >> 16)
        ori t9, t9, ((TagTeam.tag_setup_boss_resume_native_entry + 16) & 0xFFFF)
        sb r0, 0x0(t9)
        lw ra, 0xb0(sp)
        addiu sp, sp, 0xb8
        jr ra
        lui t7, 0x8011
    death_constructor_update_costume:
        sw t1, 0x5c(sp)
        sb t2, 0x73(sp)
        sb t3, 0x74(sp)
        sw a0, 0xac(sp)
        or a1, t2, r0
        jal Global.native.apply_fighter_costume_and_shade_
        or a2, t3, r0
        b death_constructor_restore_match_hud_and_links
        nop
    if pc() - death_constructor_resume != 0x640 {
        error "load_next_char_on_death_ recovered size changed"
    }

    // Master Hand-specific port HUD state refresh after replacement.
    refresh_boss_hud_after_replacement_:
        addiu sp, sp, -0x20
        sw ra, 0x4(sp)
        sw a0, 0x8(sp)
        sw t0, 0xc(sp)
        sw t1, 0x10(sp)
        sw t2, 0x14(sp)
        sw t3, 0x18(sp)
        beqz a0, refresh_boss_hud_restore_frame
        nop
        lw t0, 0x84(a0)
        bgez t0, refresh_boss_hud_restore_frame
        nop
        lw t1, 0x8(t0)
        ori t2, r0, 0xc
        bne t1, t2, refresh_boss_hud_restore_frame
        nop
        lbu t1, 0xd(t0)
        ori t2, r0, 0x6c
        multu t1, t2
        mflo t1
        lui t2, 0x8013
        ori t2, t2, 0x1598
        addu t2, t2, t1
        sb r0, 0x65(t2)
        lui t3, 0x3f85
        ori t3, t3, 0x1eb8
        sw t3, 0xc(t2)
        ori t3, r0, 0x1
        sb t3, 0x69(t2)
        lw a0, 0x60(t2)
        beqz a0, refresh_boss_hud_restore_frame
        nop
        jal Global.native_entry.hud.refresh_boss_after_replacement
        nop
    refresh_boss_hud_restore_frame:
        lw t3, 0x18(sp)
        lw t2, 0x14(sp)
        lw t1, 0x10(sp)
        lw t0, 0xc(sp)
        lw a0, 0x8(sp)
        lw ra, 0x4(sp)
        addiu sp, sp, 0x20
        jr ra
        nop
    if pc() - refresh_boss_hud_after_replacement_ != 0xAC {
        error "refresh_boss_hud_after_replacement_ recovered size changed"
    }

    // Call the existing death constructor and route boss or normal death continuation.
    death_load_wrapper_:
        addiu sp, sp, -0x90
        sw ra, 0x24(sp)
        jal load_next_char_
        sw s0, 0x1c(sp)
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x2
        bne t0, t1, death_load_wrapper_resume_native
        nop
        beqz a0, death_load_wrapper_resume_native
        nop
        lw t0, 0x84(a0)
        beqz t0, death_load_wrapper_resume_native
        nop
        lw t0, 0x8(t0)
        ori t1, r0, 0xc
        bne t0, t1, death_load_wrapper_resume_native
        nop
        lw s0, 0x1c(sp)
        lw ra, 0x24(sp)
        addiu sp, sp, 0x90
        jr ra
        nop
    death_load_wrapper_resume_native:
        j Global.native_entry.tag.death_load_wrapper_resume
        nop
    if pc() - death_load_wrapper_ != 0x64 {
        error "death_load_wrapper_ recovered size changed"
    }

