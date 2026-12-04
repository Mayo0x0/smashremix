    // Initialize existing match port and team state.
    // Copy the native stock/team setup into Tag Team state before resolving queue entries.
    // Keep the six-slot scan and original random-character retry order.
    start_match_setup_:
        addiu sp, sp, -0x20
        sw ra, 0x4(sp)
        lui at, 0x8013
        ori at, at, 0xbd80
        lui t0, (TagTeam.stocks >> 16)
        ori t0, t0, (TagTeam.stocks & 0xFFFF)
        lw t1, 0x0(at)
        sw t1, 0x0(t0)
        lui at, 0x8013
        ori at, at, 0xbda8
        lui t0, (TagTeam.teams >> 16)
        ori t0, t0, (TagTeam.teams & 0xFFFF)
        lw t1, 0x0(at)
        sw t1, 0x0(t0)
        lui at, 0x8013
        ori at, at, 0xbdac
        ori t0, r0, 0x3
        sw t0, 0x0(at)
        lui at, (StockMode.stockmode_table >> 16)
        ori at, at, (StockMode.stockmode_table & 0xFFFF)
        lui t1, (TagTeam.stockmode_table >> 16)
        ori t1, t1, (TagTeam.stockmode_table & 0xFFFF)
        lw t0, 0x0(at)
        sw t0, 0x0(t1)
        lw t0, 0x4(at)
        sw t0, 0x4(t1)
        lw t0, 0x8(at)
        sw t0, 0x8(t1)
        lw t0, 0xc(at)
        sw t0, 0xc(t1)
        lui t0, ((StockMode.stock_count_table + 0x8000) >> 16)
        lw t0, StockMode.stock_count_table & 0xFFFF(t0)
        lui t1, (TagTeam.stock_count_table >> 16)
        ori t1, t1, (TagTeam.stock_count_table & 0xFFFF)
        sw t0, 0x0(t1)
        lui t0, ((StockMode.previous_stock_count_table + 0x8000) >> 16)
        lw t0, StockMode.previous_stock_count_table & 0xFFFF(t0)
        lui t1, (TagTeam.previous_stock_count_table >> 16)
        ori t1, t1, (TagTeam.previous_stock_count_table & 0xFFFF)
        sw t0, 0x0(t1)
        jal K76TagRosterSelection.sync_remix_match_state_
        nop
        lui at, (TagTeam.character_queues >> 16)
        ori at, at, (TagTeam.character_queues & 0xFFFF)
        sw t8, 0x8(sp)
        ori t1, r0, 0x1b
        ori t7, r0, 0x0
        ori t6, r0, 0x0
        lui t5, 0x8013
        ori t5, t5, 0xba88
    match_setup_scan_roster_entry:
        sw t7, 0x10(sp)
        sw t6, 0x14(sp)
        sw t5, 0x18(sp)
        lbu t0, 0x0(at)
        bne t0, t1, match_setup_next_roster_entry
        sw at, 0xc(sp)
        lui a0, (CharacterSelect._recent_randoms_lookup.placeholder_port >> 16)
        ori a0, a0, (CharacterSelect._recent_randoms_lookup.placeholder_port & 0xFFFF)
        sw t6, 0x0(a0)
        addiu v0, r0, -0x1
        sw v0, 0x0(a0)
        lw at, 0xc(sp)
        lbu v0, 0x3(at)
        jal Costumes.get_random_legal_costume_
        or a0, v0, r0
        lw at, 0xc(sp)
        sb v0, 0x1(at)
        lw t6, 0x14(sp)
        lui t0, ((TagTeam.teams + 0x8000) >> 16)
        lw t0, TagTeam.teams & 0xFFFF(t0)
        beqz t0, match_setup_next_roster_entry
        lw t5, 0x18(sp)
        lb a0, 0x3(at)
        jal K76TagRosterSelection.native_get_team_costume_
        lw a1, 0x40(t5)
        lw at, 0xc(sp)
        sb v0, 0x1(at)
        lw t6, 0x14(sp)
        lw t5, 0x18(sp)
        ori a0, r0, 0x0
        ori t1, r0, 0x0
        or a1, at, r0
        lw v0, 0x40(t5)
        lbu t0, 0x3(at)
    match_setup_scan_prior_randoms:
        beql a0, t6, match_setup_next_roster_entry
        sb t1, 0x2(at)
        lbu t4, -0x18(a1)
        ori t7, r0, 0x1b
        beql t4, t7, match_setup_compare_prior_character
        lbu t4, -0x15(a1)
    match_setup_compare_prior_character:
        addiu a0, a0, 0x1
        bne t4, t0, match_setup_advance_prior_port
        addiu t5, t5, -0xbc
        lw t4, 0x40(t5)
        beql t4, v0, match_setup_advance_prior_port
        addiu t1, t1, 0x1
    match_setup_advance_prior_port:
        b match_setup_scan_prior_randoms
        addiu a1, a1, -0x18
    match_setup_next_roster_entry:
        lw t8, 0x8(sp)
        lw t7, 0x10(sp)
        lw t5, 0x18(sp)
        addiu t7, t7, 0x1
        sltiu t1, t7, 0x6
        bnez t1, match_setup_check_roster_loop_end
        addiu at, at, 0x4
        addiu t5, t5, 0xbc
        addiu t6, t6, 0x1
        ori t7, r0, 0x0
    match_setup_check_roster_loop_end:
        bne at, t8, match_setup_scan_roster_entry
        ori t1, r0, 0x1b
        lw ra, 0x4(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - start_match_setup_ != 0x1C4 {
        error "start_match_setup_ recovered size changed"
    }

