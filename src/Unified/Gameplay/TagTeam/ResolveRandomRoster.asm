// Six-slot, four-port Tag Team random roster selection.
// Exact integration preserves its historical scratch address; the independent
// branch binds RANDOM_CONTEXT to the upstream random-picker context word.
scope K76TagRosterSelection {
    constant native_get_team_costume_(0x800EC104)
    if {defined TAG_ROSTER_NATIVE_CONTEXT} {
        constant RANDOM_CONTEXT(CharacterSelect._recent_randoms_lookup.placeholder_port)
    } else {
        constant RANDOM_CONTEXT(Tripping.tripping + 0x4C)
    }
    // Copy existing character-specific selection state into match-owned state.
    sync_remix_match_state_:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        sw s1, 0x14(sp)
        sw s2, 0x10(sp)
        sw s4, 0x8(sp)
        lui s4, (TagTeam.character_queues >> 16)
        ori s4, s4, (TagTeam.character_queues & 0xFFFF)
        or s0, r0, r0
    sync_remix_reset_port_index:
        or s1, r0, r0
    sync_remix_resolve_roster_slot:
        sll t0, s1, 0x3
        sll t1, s1, 0x4
        addu t0, t0, t1
        addu s2, s4, t0
        sll t0, s0, 0x2
        addu s2, s2, t0
        lbu t0, 0x0(s2)
        ori t1, r0, Character.id.PLACEHOLDER
        bne t0, t1, sync_remix_advance_roster_iteration
        nop
    sync_remix_retry_random_character:
        lui t0, (((RANDOM_CONTEXT) + 0x8000) >> 16)
        addiu t1, r0, -0x1
        sw t1, RANDOM_CONTEXT & 0xFFFF(t0)
        jal CharacterSelect.get_random_char_id_
        nop
        sb v0, 0x3(s2)
        or t4, r0, r0
    sync_remix_scan_match_port:
        or a0, t4, r0
        or a1, s0, r0
        jal match_port_record_
        or t7, v0, r0
        bltz v1, sync_remix_next_match_port
        nop
        beq v1, t7, sync_remix_retry_random_character
        lui t0, (Character.variants_with_same_model.table >> 16)
        ori t0, t0, (Character.variants_with_same_model.table & 0xFFFF)
        sll t1, v1, 0x2
        addu t0, t0, t1
        ori t1, r0, 0x4
    sync_remix_scan_four_character_bytes:
        lbu t2, 0x0(t0)
        beq t2, t7, sync_remix_retry_random_character
        addiu t0, t0, 0x1
        addiu t1, t1, -0x1
        bnez t1, sync_remix_scan_four_character_bytes
        nop
    sync_remix_next_match_port:
        addiu t4, t4, 0x1
        sltiu t0, t4, 0x4
        bnez t0, sync_remix_scan_match_port
        nop
        beqz s0, sync_remix_check_roster_slot_limit
        or t4, r0, r0
    sync_remix_scan_previous_slot:
        or a0, t4, r0
        addiu a1, s0, -0x1
        jal match_port_record_
        nop
        beq v1, t7, sync_remix_retry_random_character
        addiu t4, t4, 0x1
        sltiu t0, t4, 0x4
        bnez t0, sync_remix_scan_previous_slot
        nop
    sync_remix_check_roster_slot_limit:
        sltiu t0, s0, 0x2
        bnez t0, sync_remix_advance_roster_iteration
        or t5, r0, r0
        or t6, r0, r0
    sync_remix_reset_candidate_port:
        or t4, r0, r0
    sync_remix_count_previous_matches:
        or a0, t4, r0
        or a1, t6, r0
        jal match_port_record_
        nop
        bne v1, t7, sync_remix_next_previous_candidate
        addiu t4, t4, 0x1
        addiu t5, t5, 0x1
    sync_remix_next_previous_candidate:
        sltiu t0, t4, 0x4
        bnez t0, sync_remix_count_previous_matches
        nop
        addiu t6, t6, 0x1
        addiu t1, s0, -0x1
        sltu t0, t6, t1
        bnez t0, sync_remix_reset_candidate_port
        nop
        beqz t5, sync_remix_advance_roster_iteration
        addiu a0, t5, 0x1
        jal Global.get_random_int_safe_
        nop
        bnez v0, sync_remix_retry_random_character
        nop
    sync_remix_advance_roster_iteration:
        addiu s1, s1, 0x1
        sltiu t0, s1, 0x4
        bnez t0, sync_remix_resolve_roster_slot
        nop
        addiu s0, s0, 0x1
        sltiu t0, s0, 0x6
        bnez t0, sync_remix_reset_port_index
        nop
        addiu t8, s4, 0x60
        lw s4, 0x8(sp)
        lw s2, 0x10(sp)
        lw s1, 0x14(sp)
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - sync_remix_match_state_ != 0x198 {
        error "sync_remix_match_state_ recovered size changed"
    }

    // Resolve native match information using the existing 0x74-byte port stride.
    match_port_record_:
        ori t1, r0, 0x74
        multu a0, t1
        mflo t0
        lui t1, 0x800a
        addu t0, t0, t1
        lbu t1, 0x4d4a(t0)
        ori t2, r0, 0x2
        beq t1, t2, match_port_record_return_missing
        sll t0, a0, 0x3
        sll t1, a0, 0x4
        addu t0, t0, t1
        addu t0, s4, t0
        sll t1, a1, 0x2
        addu t0, t0, t1
        lbu v1, 0x0(t0)
        ori t1, r0, 0x1c
        beq v1, t1, match_port_record_return_missing
        ori t1, r0, Character.id.PLACEHOLDER
        bne v1, t1, match_port_record_return
        nop
        bne a1, s0, match_port_record_read_queued_character
        sltu t1, a0, s1
        beqz t1, match_port_record_return_missing
        nop
    match_port_record_read_queued_character:
        lbu v1, 0x3(t0)
    match_port_record_return:
        jr ra
        nop
    match_port_record_return_missing:
        jr ra
        addiu v1, r0, -0x1
    if pc() - match_port_record_ != 0x74 {
        error "match_port_record_ recovered size changed"
    }

}
