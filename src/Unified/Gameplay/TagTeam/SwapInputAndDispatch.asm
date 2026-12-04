    // Existing frame callback for manual/CPU swapping: validate current fighter, track hold and cooldown, save/restore slot state, reattach held item.
    // @ Frame callback: no caller arguments consumed. s0 = native port index.
    // Run reset/stock/roster maintenance before manual-input gating.
    // A/B/R suppress input; L+Z must both be held. Original cooldown
    // and callback order are preserved.
    check_swap_input_:
        // Save the frame callback registers before checking the existing mode and scene.
        addiu sp, sp, -0x70
        sw ra, 0x4(sp)
        sw s0, 0x8(sp)
        sw s1, 0xc(sp)
        sw s2, 0x10(sp)
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x2
        bne t0, t1, swap_callback_return
        nop
        jal K76TagPortState.tag_reset_closed_port_loop
        nop
        jal K76TagCPUState.tag_cpu_setup_and_scan_relations_
        nop
        jal tag_stock_transition_tick_
        nop
        jal init_long_roster_
        nop
        jal TagTeam.k76_restore_pending_damage_
        nop
        jal TagTeam.k76_bench_heal_tick_
        nop
        lui t0, (((Toggles.entry_tag_team_manual_swap + 4) + 0x8000) >> 16)
        lw t0, Toggles.entry_tag_team_manual_swap + 4 & 0xFFFF(t0)
        beqz t0, clear_swap_state
        nop
        lui t0, ((Global.vs.game_status + 0x8000) >> 16)
        lb t0, Global.vs.game_status & 0xFFFF(t0)
        ori t1, r0, 0x1
        bne t0, t1, swap_clear_hold_counter_on_mode_exit
        ori s0, r0, 0x0
        jal TagSwapCountdownK76.tick_
        nop
    swap_port_loop:
        jal K76TagPortState.tag_port_relation_dispatch_
        or a0, s0, r0
        beqz v0, next_swap_port
        nop
        sw r0, 0x68(sp)
    read_controller:
        lui t0, ((Joypad.struct) >> 16)
        ori t0, t0, (Joypad.struct & 0xFFFF)
        ori t1, r0, 0xa
        multu s0, t1
        mflo t1
        addu t0, t0, t1
        lhu t0, 0x0(t0)
        ori t1, r0, (Joypad.A | Joypad.B | Joypad.R)
        and t2, t0, t1
        bnez t2, swap_input_exclude_reset_combo
        nop
        b swap_input_check_lz_mask
        nop
    swap_input_exclude_reset_combo:
        or t0, r0, r0
    swap_input_check_lz_mask:
        ori t1, r0, (Joypad.L | Joypad.Z)
        and t9, t0, t1
        sw t1, 0x2c(sp)
        bne t9, t1, swap_input_reset_hold_count
        nop
        b swap_input_check_cooldown
        nop
    swap_input_reset_hold_count:
        lui t0, (K76_SWAP_HOLD_COUNT >> 16)
        ori t0, t0, (K76_SWAP_HOLD_COUNT & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
    swap_input_check_cooldown:
        lui t0, (K76_SWAP_COOLDOWN >> 16)
        ori t0, t0, (K76_SWAP_COOLDOWN & 0xFFFF)
        addu t1, t0, s0
        lbu t2, 0x0(t1)
        beqz t2, swap_input_check_pending_request
        nop
        addiu t2, t2, -0x1
        b next_swap_port
        sb t2, 0x0(t1)
    swap_input_check_pending_request:
        lui t0, (K76_SWAP_REQUEST >> 16)
        ori t0, t0, (K76_SWAP_REQUEST & 0xFFFF)
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        bnez t1, lookup_live_fighter
        nop
        jal K76TagCPUState.tag_cpu_advance_swap_state_
        nop
        beqz v0, swap_input_increment_manual_hold
        nop
        bltz v0, lookup_live_fighter
        nop
        b next_swap_port
        nop
    swap_input_increment_manual_hold:
        lw t1, 0x2c(sp)
        bne t9, t1, next_swap_port
        nop
        lui t0, (K76_SWAP_HOLD_COUNT >> 16)
        ori t0, t0, (K76_SWAP_HOLD_COUNT & 0xFFFF)
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        ori t2, r0, 0x1e
        sltu t3, t1, t2
        beqz t3, next_swap_port
        nop
        addiu t1, t1, 0x1
        sb t1, 0x0(t0)
        bne t1, t2, next_swap_port
        nop
        b cpu_swap_continuation
        nop
    lookup_live_fighter:
        lui t0, 0x8004
        ori t0, t0, 0x66fc
        lw s1, 0x0(t0)
    swap_lookup_scan_live_fighters:
        beqz s1, swap_lookup_read_native_match_record
        nop
        lw t0, 0x84(s1)
        bgez t0, swap_lookup_next_fighter
        nop
        lbu t1, 0xd(t0)
        beq t1, s0, check_lifecycle
        nop
    swap_lookup_next_fighter:
        b swap_lookup_scan_live_fighters
        lw s1, 0x4(s1)
    swap_lookup_read_native_match_record:
        lui t0, ((Global.vs.p1) >> 16)
        ori t0, t0, (Global.vs.p1 & 0xFFFF)
        ori t1, r0, Global.vs.P_DIFF
        multu s0, t1
        mflo t1
        addu t0, t0, t1
        lw s1, 0x58(t0)
        beqz s1, next_swap_port
        nop
        lw t0, 0x84(s1)
        bgez t0, next_swap_port
        nop
    check_lifecycle:
        // Reject the early death/entry/revival actions exactly as the accepted ROM does.
        or s2, t0, r0
        lw t4, 0x24(s2)
        sltiu t5, t4, 0xa
        bnez t5, clear_rejected_request
        nop
        sltiu t5, t4, 0x7
        bnez t5, swap_lifecycle_check_boss_cpu_request
        nop
        sltiu t5, t4, 0xa
        bnez t5, clear_rejected_request
        nop
    swap_lifecycle_check_boss_cpu_request:
        lw t6, 0x68(sp)
        bnez t6, swap_lifecycle_check_remaining_stock
        lw t6, 0x8(s2)
        ori t7, r0, 0xc
        bne t6, t7, swap_lifecycle_check_remaining_stock
        nop
        jal K76ResidualRoutines.cpu_swap_request_
        nop
    swap_lifecycle_check_remaining_stock:
        lbu t2, 0x14(s2)
        bnez t2, check_capture
        nop
        lui t0, (K76_SWAP_REQUEST >> 16)
        ori t0, t0, (K76_SWAP_REQUEST & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
        lui t0, (K76_SWAP_REQUEST_STATE >> 16)
        ori t0, t0, (K76_SWAP_REQUEST_STATE & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
        b next_swap_port
        nop
    check_capture:
        lw t4, 0x840(s2)
        bnez t4, check_cpu_swap
        nop
        lw t4, 0x844(s2)
        bnez t4, check_cpu_swap
        nop
        jal TagSwapCountdownK76.gate_
        nop
        beqz v0, next_swap_port
        nop
        lw t4, 0x24(s2)
        ori t5, r0, 0x3c
        beq t4, t5, check_cpu_swap
        ori t5, r0, 0x3d
        beq t4, t5, check_cpu_swap
        nop
        nop
        jal K76BossResidentTarget.boss_target_selection_hook_
        lui t5, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t5, VsRemixMenu.tag_tug_flag & 0xFFFF(t5)
        bnez t5, swap_admission_read_long_queue_head
        nop
        lui t0, (StockMode.initial_stock_count_table >> 16)
        ori t0, t0, (StockMode.initial_stock_count_table & 0xFFFF)
        addu t0, t0, s0
        lbu t5, 0x0(t0)
        addiu t5, t5, 0x1
        lui t4, (TagTeam.hold_counter >> 16)
        ori t4, t4, (TagTeam.hold_counter & 0xFFFF)
        addu t4, t4, s0
        lbu t4, 0x0(t4)
        bnez t4, swap_admission_check_short_queue_slot_range
        nop
        ori t4, r0, 0x1
    swap_admission_check_short_queue_slot_range:
        sltu t5, t4, t5
        bnez t5, swap_admission_read_short_queue_cooldown
        nop
        lui t0, (TagTeam.swap_cooldown >> 16)
        ori t0, t0, (TagTeam.swap_cooldown & 0xFFFF)
        addu t0, t0, s0
        lbu t3, 0x0(t0)
        lui t6, (TagTeam.saved_damage >> 16)
        ori t6, t6, (TagTeam.saved_damage & 0xFFFF)
        addu t6, t6, s0
        lbu t7, 0x0(t6)
        or t6, t4, r0
    swap_admission_wrap_short_queue_slot:
        sltu t5, t3, t4
        bnez t5, swap_admission_check_eliminated_mask
        nop
        or t3, r0, r0
    swap_admission_check_eliminated_mask:
        ori t5, r0, 0x1
        sllv t5, t5, t3
        and t5, t7, t5
        beqz t5, swap_admission_dispatch_cached_panel_check
        nop
        addiu t3, t3, 0x1
        addiu t6, t6, -0x1
        bnez t6, swap_admission_wrap_short_queue_slot
        nop
        or t3, r0, r0
        b swap_admission_dispatch_cached_panel_check
        nop
    swap_admission_read_long_queue_head:
        lui t0, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t0, t0, s0
        lbu t3, 0x0(t0)
        addiu t3, t3, 0x1
        andi t3, t3, 0xff
        lui t0, (K76_LONG_QUEUE_ROSTER >> 16)
        ori t0, t0, (K76_LONG_QUEUE_ROSTER & 0xFFFF)
        sll t5, s0, 0x8
        addu t0, t0, t5
        addu t0, t0, t3
        lbu t3, 0x0(t0)
        lui t4, (TagTeam.hold_counter >> 16)
        ori t4, t4, (TagTeam.hold_counter & 0xFFFF)
        addu t4, t4, s0
        lbu t4, 0x0(t4)
        bnez t4, swap_admission_wrap_long_queue_slot
        nop
        ori t4, r0, 0x1
    swap_admission_wrap_long_queue_slot:
        sltu t5, t3, t4
        bnez t5, swap_admission_dispatch_cached_panel_check
        nop
        or t3, r0, r0
        b swap_admission_dispatch_cached_panel_check
        nop
    swap_admission_read_short_queue_cooldown:
        lui t0, (TagTeam.swap_cooldown >> 16)
        ori t0, t0, (TagTeam.swap_cooldown & 0xFFFF)
        addu t0, t0, s0
        lbu t3, 0x0(t0)
        lui t4, (TagTeam.hold_counter >> 16)
        ori t4, t4, (TagTeam.hold_counter & 0xFFFF)
        addu t4, t4, s0
        lbu t4, 0x0(t4)
        bnez t4, swap_admission_wrap_fallback_slot
        nop
        ori t4, r0, 0x1
    swap_admission_wrap_fallback_slot:
        sltu t5, t3, t4
        bnez t5, swap_admission_dispatch_cached_panel_check
        nop
        or t3, r0, r0
    swap_admission_dispatch_cached_panel_check:
        j K76TagPanelCache.tag_swap_dispatch_check_action
        sw t3, 0x3c(sp)
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
    swap_admission_resume:
        lw t9, 0x68(sp)
        beqz t9, swap_admission_arm_countdown
        nop
        lui t0, (K76_SWAP_REQUEST_STATE >> 16)
        ori t0, t0, (K76_SWAP_REQUEST_STATE & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
    swap_admission_arm_countdown:
        j TagSwapCountdownK76.arm_
        lui t5, (((TagSwapCountdownK76.countdown_) + 0x8000) >> 16)
    // Resume after the native countdown gate. Save outgoing damage and charge before replacement.
    // The short and long queues have different addressing strides; keep their paths separate.
    // Save position, action and held-item fields for the existing constructor/restore path.
    swap_countdown_resume:
        bnez t5, swap_countdown_save_long_queue_damage_and_charge
        nop
        lui t0, (TagTeam.force_respawn >> 16)
        ori t0, t0, (TagTeam.force_respawn & 0xFFFF)
        addu t0, t0, s0
        sb t3, 0x0(t0)
        addiu t1, t3, 0x1
        lui t4, (TagTeam.hold_counter >> 16)
        ori t4, t4, (TagTeam.hold_counter & 0xFFFF)
        addu t4, t4, s0
        lbu t4, 0x0(t4)
        bnez t4, swap_countdown_wrap_roster_slot
        nop
        ori t4, r0, 0x1
    swap_countdown_wrap_roster_slot:
        sltu t5, t1, t4
        bnez t5, swap_countdown_store_roster_slot
        nop
        or t1, r0, r0
    swap_countdown_store_roster_slot:
        lui t0, (TagTeam.swap_cooldown >> 16)
        ori t0, t0, (TagTeam.swap_cooldown & 0xFFFF)
        addu t0, t0, s0
        sb t1, 0x0(t0)
        b swap_countdown_read_short_queue_slot
        nop
    swap_countdown_save_long_queue_damage_and_charge:
        lui t0, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t0, t0, s0
        lbu t6, 0x0(t0)
        lw t4, 0x2c(s2)
        lui t0, (TagTeam.K76_LONG_QUEUE_DAMAGE >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_DAMAGE & 0xFFFF)
        sll t5, s0, 0xa
        addu t0, t0, t5
        sll t5, t6, 0x2
        addu t0, t0, t5
        sw t4, 0x0(t0)
        lw t4, 0x8(s2)
        ori t5, r0, 0xc
        beq t4, t5, swap_countdown_rotate_long_queue_head
        nop
        lui t0, (K76_LONG_QUEUE_CHARGE >> 16)
        ori t0, t0, (K76_LONG_QUEUE_CHARGE & 0xFFFF)
        sll t5, s0, 0xc
        addu t0, t0, t5
        sll t5, t6, 0x4
        addu t0, t0, t5
        lw t4, 0xadc(s2)
        sw t4, 0x0(t0)
        lw t4, 0xae0(s2)
        sw t4, 0x4(t0)
        lw t4, 0xae4(s2)
        sw t4, 0x8(t0)
        lw t4, 0xae8(s2)
        sw t4, 0xc(t0)
    swap_countdown_rotate_long_queue_head:
        lbu t7, 0x14(s2)
        addiu t7, t7, 0x1
        addu t7, t7, t6
        andi t7, t7, 0xff
        lui t0, (K76_LONG_QUEUE_ROSTER >> 16)
        ori t0, t0, (K76_LONG_QUEUE_ROSTER & 0xFFFF)
        sll t5, s0, 0x8
        addu t0, t0, t5
        addu t1, t0, t6
        lbu t2, 0x0(t1)
        addu t1, t0, t7
        sb t2, 0x0(t1)
        lui t0, (TagTeam.K76_LONG_QUEUE_DAMAGE >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_DAMAGE & 0xFFFF)
        sll t5, s0, 0xa
        addu t0, t0, t5
        sll t1, t6, 0x2
        addu t1, t0, t1
        lw t2, 0x0(t1)
        sll t1, t7, 0x2
        addu t1, t0, t1
        sw t2, 0x0(t1)
        lui t0, (K76_LONG_QUEUE_CHARGE >> 16)
        ori t0, t0, (K76_LONG_QUEUE_CHARGE & 0xFFFF)
        sll t5, s0, 0xc
        addu t0, t0, t5
        sll t1, t6, 0x4
        addu t1, t0, t1
        sll t2, t7, 0x4
        addu t2, t0, t2
        lw t4, 0x0(t1)
        sw t4, 0x0(t2)
        lw t4, 0x4(t1)
        sw t4, 0x4(t2)
        lw t4, 0x8(t1)
        sw t4, 0x8(t2)
        lw t4, 0xc(t1)
        sw t4, 0xc(t2)
        addiu t6, t6, 0x1
        andi t6, t6, 0xff
        lui t0, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t0, t0, s0
        sb t6, 0x0(t0)
        lui t0, (TagTeam.force_respawn >> 16)
        ori t0, t0, (TagTeam.force_respawn & 0xFFFF)
        addu t0, t0, s0
        sb t3, 0x0(t0)
        lui t0, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t0, t0, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t0, t0, s0
        sb t3, 0x0(t0)
        b swap_countdown_resolve_incoming_character
        nop
    swap_countdown_read_short_queue_slot:
        lw t4, 0x2c(s2)
        lui t0, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t0, t0, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t0, t0, s0
        lbu t6, 0x0(t0)
        sltiu t5, t6, 0x6
        bnez t5, swap_countdown_save_short_queue_damage
        nop
        lui t0, (TagTeam.initial_slots >> 16)
        ori t0, t0, (TagTeam.initial_slots & 0xFFFF)
        ori t5, r0, 0x6
        multu s0, t5
        mflo t5
        addu t0, t0, t5
        addu t0, t0, t3
        lbu t6, 0x0(t0)
    swap_countdown_save_short_queue_damage:
        lui t0, (TagTeam.K76_SAVED_DAMAGE >> 16)
        ori t0, t0, (TagTeam.K76_SAVED_DAMAGE & 0xFFFF)
        ori t5, r0, 0x18
        multu s0, t5
        mflo t5
        sll t6, t6, 0x2
        addu t0, t0, t5
        addu t0, t0, t6
        sw t4, 0x0(t0)
        lw t4, 0x8(s2)
        ori t5, r0, 0xc
        beq t4, t5, swap_countdown_resolve_incoming_character
        nop
        lui t0, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t0, t0, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t0, t0, s0
        lbu t6, 0x0(t0)
        sltiu t5, t6, 0x6
        bnez t5, swap_countdown_save_short_queue_charge
        nop
        or t6, r0, r0
    swap_countdown_save_short_queue_charge:
        lui t0, ((K76TagRuntimeStorage.legacy_queue_storage) >> 16)
        ori t0, t0, ((K76TagRuntimeStorage.legacy_queue_storage) & 0xFFFF)
        ori t5, r0, 0x60
        multu s0, t5
        mflo t5
        sll t6, t6, 0x4
        addu t0, t0, t5
        addu t0, t0, t6
        lw t4, 0xadc(s2)
        sw t4, 0x0(t0)
        lw t4, 0xae0(s2)
        sw t4, 0x4(t0)
        lw t4, 0xae4(s2)
        sw t4, 0x8(t0)
        lw t4, 0xae8(s2)
        sw t4, 0xc(t0)
    swap_countdown_resolve_incoming_character:
        lui t0, (TagTeam.character_queues >> 16)
        ori t0, t0, (TagTeam.character_queues & 0xFFFF)
        sll t1, s0, 0x3
        sll t4, s0, 0x4
        addu t1, t1, t4
        addu t0, t0, t1
        sll t1, t3, 0x2
        addu t0, t0, t1
        lbu t6, 0x0(t0)
        ori t7, r0, 0x1b
        bne t6, t7, swap_countdown_set_cooldown_and_input_lock
        nop
        lbu t6, 0x3(t0)
    swap_countdown_set_cooldown_and_input_lock:
        sw t6, 0x6c(sp)
        lui t0, (K76_SWAP_COOLDOWN >> 16)
        ori t0, t0, (K76_SWAP_COOLDOWN & 0xFFFF)
        addu t0, t0, s0
        ori t1, r0, 0x3c
        sb t1, 0x0(t0)
        lw t2, 0x68(sp)
        beqz t2, swap_countdown_save_fighter_position
        nop
        lui t0, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
        lui t0, (K76TagSwapStorage.base_lanes >> 16)
        ori t0, t0, (K76TagSwapStorage.base_lanes & 0xFFFF)
        sll t1, s0, 0x2
        addu t0, t0, t1
        ori t1, r0, 0x258
        sw t1, 0x0(t0)
    swap_countdown_save_fighter_position:
        lw t0, 0x74(s1)
        lw t4, 0x1c(t0)
        lw t5, 0x20(t0)
        lw t6, 0x24(t0)
        sw t4, 0x1c(sp)
        sw t5, 0x20(sp)
        sw t6, 0x24(sp)
        sw r0, 0x28(sp)
        sw r0, 0x2c(sp)
        sw r0, 0x5c(sp)
        sw r0, 0x60(sp)
        sw r0, 0x64(sp)
        sw r0, 0x44(sp)
        sw r0, 0x48(sp)
        sw r0, 0x4c(sp)
        sw r0, 0x50(sp)
        sw r0, 0x54(sp)
        sw r0, 0x58(sp)
        lw t7, 0x44(s2)
        sw t7, 0x40(sp)
        lw t5, 0x8(s2)
        ori t7, r0, 0xc
        bne t5, t7, swap_countdown_save_airborne_state
        nop
        ori t5, r0, 0x1
        sw t5, 0x2c(sp)
        b swap_countdown_check_held_item
        nop
    swap_countdown_save_airborne_state:
        lw t5, 0x14c(s2)
        beqz t5, swap_countdown_check_held_item
        nop
        ori t5, r0, 0x1
        sw t5, 0x2c(sp)
        lw t5, 0x48(s2)
        sw t5, 0x44(sp)
        lw t5, 0x4c(s2)
        sw t5, 0x48(sp)
        lw t5, 0x50(s2)
        sw t5, 0x4c(sp)
        lw t5, 0x54(s2)
        sw t5, 0x50(sp)
        lw t5, 0x58(s2)
        sw t5, 0x54(sp)
        lw t5, 0x5c(s2)
        sw t5, 0x58(sp)
        lw t4, 0x24(s2)
        ori t7, r0, 0x39
        beq t4, t7, swap_countdown_save_action_id
        nop
        sltiu t7, t4, 0x33
        bnez t7, swap_countdown_check_held_item
        nop
        sltiu t7, t4, 0x38
        beqz t7, swap_countdown_check_held_item
        nop
        sw t4, 0x28(sp)
        lw t5, 0xb18(s2)
        sw t5, 0x5c(sp)
        lw t5, 0xb20(s2)
        sw t5, 0x60(sp)
        lw t5, 0xb1c(s2)
        sw t5, 0x64(sp)
        b swap_countdown_check_held_item
        nop
    swap_countdown_save_action_id:
        sw t4, 0x28(sp)
    swap_countdown_check_held_item:
        lw t5, 0x8(s2)
        ori t4, r0, 0xc
        beq t5, t4, swap_countdown_clear_boss_held_item
        nop
        lw t4, 0x84c(s2)
        b swap_countdown_save_port_and_roster_slot
        sw t4, 0x30(sp)
    swap_countdown_clear_boss_held_item:
        sw r0, 0x30(sp)
    swap_countdown_save_port_and_roster_slot:
        sw s0, 0x14(sp)
        lui t4, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t4, VsRemixMenu.tag_tug_flag & 0xFFFF(t4)
        beqz t4, swap_countdown_store_short_queue_slot
        nop
        lui t4, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t4, t4, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t4, t4, s0
        lbu t4, 0x0(t4)
        sw t4, 0x18(sp)
        b swap_countdown_set_constructor_guard
        nop
    swap_countdown_store_short_queue_slot:
        sw t3, 0x18(sp)
    swap_countdown_set_constructor_guard:
        lui t4, ((TagTeam.tag_setup_boss_resume_native_entry + 16) >> 16)
        ori t4, t4, ((TagTeam.tag_setup_boss_resume_native_entry + 16) & 0xFFFF)
        ori t5, r0, 0x1
        sb t5, 0x0(t4)
        lw t0, 0x30(sp)
        beqz t0, swap_countdown_check_boss_replacement
        lw t6, 0x6c(sp)
        addiu sp, sp, -0x40
        sw r0, 0x10(sp)
        sw r0, 0x28(sp)
        sw r0, 0x2c(sp)
        sw r0, 0x30(sp)
        or a0, t0, r0
        addiu a1, sp, 0x28
        or a2, r0, r0
        ori t7, r0, 0xc
        beq t6, t7, swap_countdown_call_native_item_handler
        nop
        jal Global.native_entry.item.release_from_fighter
        or a3, r0, r0
        b swap_countdown_discard_temporary_frame
        nop
    swap_countdown_call_native_item_handler:
        jal Global.native_entry.item.swap_countdown_native_handler
        nop
    swap_countdown_discard_temporary_frame:
        addiu sp, sp, 0x40
    swap_countdown_check_boss_replacement:
        lw t1, 0x8(s2)
        ori t2, r0, 0xc
        beq t1, t2, swap_countdown_save_constructor_fields
        lw t1, 0x6c(sp)
        beq t1, t2, swap_countdown_save_constructor_fields
        nop
        lui t3, ((TagTeam.tag_setup_boss_resume_native_entry + 17) >> 16)
        ori t3, t3, ((TagTeam.tag_setup_boss_resume_native_entry + 17) & 0xFFFF)
        ori t4, r0, 0x80
        sb t4, 0x0(t3)
    swap_countdown_save_constructor_fields:
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jal load_next_char_
        or a0, s1, r0
        lw t8, 0x14(sp)
        lw t9, 0x18(sp)
        lui t1, ((Global.vs.p1) >> 16)
        ori t1, t1, (Global.vs.p1 & 0xFFFF)
        ori t2, r0, Global.vs.P_DIFF
        multu t8, t2
        mflo t2
        addu t1, t1, t2
        lw t0, 0x58(t1)
        beqz t0, swap_callback_return
        nop
        lw t1, 0x84(t0)
        beqz t1, swap_callback_return
        nop
        lbu t2, 0xd(t1)
        bne t2, t8, swap_callback_return
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        sw t0, 0x38(sp)
        lw t2, 0x74(t0)
        beqz t2, swap_restore_fighter_field_and_check_boss
        nop
        lw t4, 0x1c(sp)
        lw t5, 0x20(sp)
        lw t6, 0x24(sp)
        sw t4, 0x1c(t2)
        sw t5, 0x20(t2)
        sw t6, 0x24(t2)
        lw t7, 0x8(t1)
        ori t3, r0, 0xc
        beq t7, t3, swap_restore_fighter_field_and_check_boss
        nop
        lw t3, 0x78(t1)
        beqz t3, swap_restore_fighter_field_and_check_boss
        nop
        sw t4, 0x0(t3)
        sw t5, 0x4(t3)
        sw t6, 0x8(t3)
    swap_restore_fighter_field_and_check_boss:
        lw t7, 0x40(sp)
        sw t7, 0x44(t1)
        lw t6, 0x8(t1)
        ori t7, r0, 0xc
        bne t6, t7, swap_restore_native_action_if_pending
        nop
        or a0, t0, r0
        jal SinglePlayerModes.mh_refresh_target_
        nop
        lw a0, 0x30(sp)
        beqz a0, swap_restore_boss_return
        nop
        jal Global.native_entry.item.swap_restore_native_handler
        addiu sp, sp, -0x30
        addiu sp, sp, 0x30
    swap_restore_boss_return:
        b swap_callback_return
        nop
    swap_restore_native_action_if_pending:
        lw t7, 0x2c(sp)
        beqz t7, swap_restore_select_charge_storage
        nop
        lw t6, 0x28(sp)
        bnez t6, swap_restore_change_action
        nop
        ori t6, r0, 0x1a
    swap_restore_change_action:
        addiu sp, sp, -0x20
        sw r0, 0x10(sp)
        or a0, t0, r0
        or a1, t6, r0
        or a2, r0, r0
        jal Global.native.change_action_
        lui a3, 0x3f80
        addiu sp, sp, 0x20
        lw t0, 0x38(sp)
        lw t1, 0x84(t0)
        lw t8, 0x14(sp)
        lw t9, 0x18(sp)
        ori t7, r0, 0x1
        sw t7, 0x14c(t1)
        lw t7, 0x44(sp)
        sw t7, 0x48(t1)
        lw t7, 0x48(sp)
        sw t7, 0x4c(t1)
        lw t7, 0x4c(sp)
        sw t7, 0x50(t1)
        lw t7, 0x50(sp)
        sw t7, 0x54(t1)
        lw t7, 0x54(sp)
        sw t7, 0x58(t1)
        lw t7, 0x58(sp)
        sw t7, 0x5c(t1)
        lw t7, 0x40(sp)
        sw t7, 0x44(t1)
        lw t5, 0x18c(t1)
        addiu t7, r0, -0x2
        and t5, t5, t7
        sw t5, 0x18c(t1)
        lw t6, 0x28(sp)
        sltiu t7, t6, 0x33
        bnez t7, swap_restore_select_charge_storage
        nop
        sltiu t7, t6, 0x38
        beqz t7, swap_restore_select_charge_storage
        nop
        lw t7, 0x5c(sp)
        sw t7, 0xb18(t1)
        lw t5, 0x64(sp)
        sw t5, 0xb1c(t1)
        lw t5, 0x60(sp)
        sw t5, 0xb20(t1)
        sh r0, 0xb24(t1)
        beqz t7, swap_restore_check_action_37
        nop
        lw t5, 0x18c(t1)
        ori t5, t5, 0x1
        sw t5, 0x18c(t1)
    swap_restore_check_action_37:
        ori t7, r0, 0x37
        bne t6, t7, swap_restore_select_charge_storage
        nop
        or a0, t0, r0
        jal Global.native.update_damage_fly_roll_
        nop
        lw t0, 0x38(sp)
        lw t1, 0x84(t0)
        lw t8, 0x14(sp)
        lw t9, 0x18(sp)
    swap_restore_select_charge_storage:
        lui t2, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.tag_tug_flag & 0xFFFF(t2)
        bnez t2, swap_restore_read_long_queue_charge
        nop
        lui t2, ((K76TagRuntimeStorage.legacy_queue_storage) >> 16)
        ori t2, t2, ((K76TagRuntimeStorage.legacy_queue_storage) & 0xFFFF)
        ori t3, r0, 0x60
        multu t8, t3
        mflo t3
        sll t4, t9, 0x4
        addu t2, t2, t3
        addu t2, t2, t4
        b restore_charge_words
        nop
    swap_restore_read_long_queue_charge:
        lui t2, (K76_LONG_QUEUE_CHARGE >> 16)
        ori t2, t2, (K76_LONG_QUEUE_CHARGE & 0xFFFF)
        sll t3, t8, 0xc
        addu t2, t2, t3
        sll t4, t9, 0x4
        addu t2, t2, t4
    restore_charge_words:
        // The four existing charge-state words are copied as-is. Do not add corrections in this exact reconstruction.
        lw t3, 0x0(t2)
        sw t3, 0xadc(t1)
        lw t5, 0x4(t2)
        sw t5, 0xae0(t1)
        lw t5, 0x8(t2)
        sw t5, 0xae4(t1)
        lw t5, 0xc(t2)
        sw t5, 0xae8(t1)
        lw t4, 0x8(t1)
        ori t5, r0, 0x8
        beq t4, t5, restore_kirby_copy
        ori t5, r0, 0x30
        beq t4, t5, restore_kirby_copy
        nop
        b swap_restore_reattach_item
        nop
    restore_kirby_copy:
        ori t5, r0, 0x8
        beq t3, t5, swap_restore_reattach_item
        nop
        sw t0, 0x34(sp)
        lui t5, (Character.kirby_inhale_struct.table >> 16)
        ori t5, t5, (Character.kirby_inhale_struct.table & 0xFFFF)
        sll t6, t3, 0x2
        subu t6, t6, t3
        sll t6, t6, 0x2
        addu t5, t5, t6
        lh a2, 0x2(t5)
        or a0, t0, r0
        jal Global.native.set_model_part_
        ori a1, r0, 0x6
        lw a0, 0x34(sp)
        jal Global.native.swap_model_part_
        nop
        lw t0, 0x34(sp)
        lw t1, 0x84(t0)
        lw t8, 0x14(sp)
        lw t9, 0x18(sp)
    swap_restore_reattach_item:
        b reattach_held_item
        nop
    reattach_held_item:
        // Re-hold the original item on the replacement fighter and clear the original active collision field.
        lw a0, 0x30(sp)
        beqz a0, swap_callback_return
        lw a1, 0x38(sp)
        beqz a1, swap_callback_return
        nop
        jal Global.native.initiate_item_pickup_
        addiu sp, sp, -0x30
        addiu sp, sp, 0x30
        lw a0, 0x30(sp)
        lw t0, 0x84(a0)
        sw r0, 0x10c(t0)
        b swap_callback_return
        nop
    check_cpu_swap:
        lw t9, 0x68(sp)
        bnez t9, next_swap_port
        nop
    cpu_swap_continuation:
        j K76TagPanelCache.css_panel_cache_and_dispatch_
        nop
    if pc() - cpu_swap_continuation != 0x8 {
        error "check_swap_input_ recovered size changed"
    }

    // Manual swap constructor: seed position/facing only for an eligible grounded fighter.
    // Preserve the original fallthrough for incoming Master Hand.
    check_outgoing_seed_:
        lw t6, 0x0008(a1)             // outgoing kind
        beq t6, t7, seed_bypass       // outgoing Master Hand
        lw t6, 0x005C(sp)             // restore incoming kind
        lw t6, 0x014C(a1)             // kinetic state
        beq t6, r0, seed_position_and_facing
        lw t6, 0x005C(sp)             // restore incoming kind
        j seed_bypass                 // airborne/unknown
        nop
    if pc() - check_outgoing_seed_ != 0x20 {
        error "grounded seed helper size changed"
    }
    nop // original zero word between the helper and next callback

    // Shared swap callback continuation: reset request on rejection, advance port and restore registers.
    clear_rejected_request:
        lw t9, 0x68(sp)
        bnez t9, next_swap_port
        nop
        lui t0, (K76_SWAP_REQUEST >> 16)
        ori t0, t0, (K76_SWAP_REQUEST & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
        lui t0, (K76_SWAP_HOLD_COUNT >> 16)
        ori t0, t0, (K76_SWAP_HOLD_COUNT & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
    next_swap_port:
        addiu s0, s0, 0x1
        ori t0, r0, 0x4
        bne s0, t0, swap_port_loop
        nop
        b swap_callback_return
        nop
    clear_swap_state:
        lui t0, (K76_SWAP_REQUEST >> 16)
        ori t0, t0, (K76_SWAP_REQUEST & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (K76_SWAP_REQUEST_STATE >> 16)
        ori t0, t0, (K76_SWAP_REQUEST_STATE & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        sw r0, 0x0(t0)
    swap_clear_hold_counter_on_mode_exit:
        lui t0, (K76_SWAP_HOLD_COUNT >> 16)
        ori t0, t0, (K76_SWAP_HOLD_COUNT & 0xFFFF)
        sw r0, 0x0(t0)
    swap_callback_return:
        lw ra, 0x4(sp)
        lw s0, 0x8(sp)
        lw s1, 0xc(sp)
        lw s2, 0x10(sp)
        j K76ResidualRoutines.retired_swap_callback_2
        addiu sp, sp, 0x70
    if pc() - swap_callback_return != 0x18 {
        error "swap_finish_and_port_loop_ recovered size changed"
    }
