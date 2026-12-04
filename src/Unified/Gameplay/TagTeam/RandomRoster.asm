// Existing K76 resident source; emitted in the original layout order.
scope K76TagRandomRoster {
    // Walk six queue slots across four native ports and resolve the random entries using their existing duplicate policy.
    tag_resolve_roster_randoms_:
        addiu sp, sp, -0x40
        sw ra, 0x4(sp)
        sw s0, 0x8(sp)
        sw s1, 0xc(sp)
        sw s2, 0x10(sp)
        sw s3, 0x14(sp)
        sw s4, 0x18(sp)
        ori s2, r0, 0x0
    tag_random_roster_reset_port_index:
        ori s1, r0, 0x0
    tag_random_roster_resolve_port:
        lui s3, (K76NativeMatchHistory.TAG_ROSTER_QUEUE >> 16)
        ori s3, s3, (K76NativeMatchHistory.TAG_ROSTER_QUEUE & 0xFFFF)
        sll t0, s1, 0x4
        sll t1, s1, 0x3
        addu t0, t0, t1
        addu s3, s3, t0
        sll t0, s2, 0x2
        addu s3, s3, t0
        lbu t0, 0x0(s3)
        ori t1, r0, Character.id.PLACEHOLDER
        bne t0, t1, tag_random_roster_next_port
        nop
        lui s0, 0x8013
        ori s0, s0, 0xba88
        ori t0, r0, 0xbc
        multu s1, t0
        mflo t0
        addu s0, s0, t0
    tag_random_roster_retry_selection:
        lui t0, (K76NativeMatchHistory.RANDOM_PICKER_PORT >> 16)
        ori t0, t0, (K76NativeMatchHistory.RANDOM_PICKER_PORT & 0xFFFF)
        addiu t1, r0, -0x1
        sw t1, 0x0(t0)
        jal CharacterSelect.get_random_char_id_
        nop
        or a0, v0, r0
        or a1, s1, r0
        jal tag_roster_unique_candidate_
        or a2, s2, r0
        beqz v1, tag_random_roster_retry_selection
        nop
        sb v0, 0x3(s3)
    tag_random_roster_next_port:
        addiu s1, s1, 0x1
        sltiu t0, s1, 0x4
        bnez t0, tag_random_roster_resolve_port
        nop
        addiu s2, s2, 0x1
        sltiu t0, s2, 0x6
        bnez t0, tag_random_roster_reset_port_index
        nop
        lui t0, (K76NativeMatchHistory.RANDOM_PICKER_PORT >> 16)
        ori t0, t0, (K76NativeMatchHistory.RANDOM_PICKER_PORT & 0xFFFF)
        addiu t1, r0, -0x1
        sw t1, 0x0(t0)
        lw s4, 0x18(sp)
        lw s3, 0x14(sp)
        lw s2, 0x10(sp)
        lw s1, 0xc(sp)
        lw s0, 0x8(sp)
        lw ra, 0x4(sp)
        addiu sp, sp, 0x40
        lui at, (K76NativeMatchHistory.TAG_ROSTER_QUEUE >> 16)
        ori at, at, (K76NativeMatchHistory.TAG_ROSTER_QUEUE & 0xFFFF)
        lui t8, (K76NativeMatchHistory.TAG_CURRENT_SLOT >> 16)
        ori t8, t8, (K76NativeMatchHistory.TAG_CURRENT_SLOT & 0xFFFF)
        jr ra
        nop
    if pc() - K76NativeRandom.native_random_context_and_retry_ != 0x210 {
        error "tag_resolve_roster_randoms_ recovered size changed"
    }

    // Reset picker context and return existing resolved character.
    native_picker_context_clear_:
        lui a0, (K76NativeMatchHistory.RANDOM_PICKER_PORT >> 16)
        ori a0, a0, (K76NativeMatchHistory.RANDOM_PICKER_PORT & 0xFFFF)
        addiu v0, r0, -0x1
        sw v0, 0x0(a0)
        lw v0, 0xc(sp)
        lbu v0, 0x3(v0)
        jr ra
        nop
    if pc() - K76NativeRandom.native_random_context_and_retry_ != 0x230 {
        error "native_picker_context_clear_ recovered size changed"
    }

    // Compare earlier roster entries, count existing occurrences and use the accepted probabilistic rejection rule.
    tag_roster_unique_candidate_:
        addiu sp, sp, -0x30
        sw ra, 0x4(sp)
        sw a0, 0x8(sp)
        sw a1, 0xc(sp)
        sw a2, 0x10(sp)
        ori t0, r0, 0x0
    tag_unique_scan_other_ports:
        lw a1, 0xc(sp)
        beq t0, a1, tag_unique_next_other_port
        nop
        jal tag_roster_character_lookup_
        lw a2, 0x10(sp)
        bltz v1, tag_unique_next_other_port
        ori a0, v1, 0x0
        jal K76NativeMatchHistory.random_identity_and_retry_
        lw a1, 0x8(sp)
        bnez v0, tag_unique_reject_candidate
    tag_unique_next_other_port:
        addiu t0, t0, 0x1
        sltiu t1, t0, 0x4
        bnez t1, tag_unique_scan_other_ports
        lw t1, 0x10(sp)
        beqz t1, tag_unique_accept_candidate
        nop
        addiu a2, t1, -0x1
        ori t0, r0, 0x0
    tag_unique_scan_previous_slot:
        jal tag_roster_character_lookup_
        nop
        bltz v1, tag_unique_next_previous_port
        lw t2, 0x8(sp)
        beq v1, t2, tag_unique_reject_candidate
        nop
    tag_unique_next_previous_port:
        addiu t0, t0, 0x1
        sltiu t1, t0, 0x4
        bnez t1, tag_unique_scan_previous_slot
        nop
        lw t1, 0x10(sp)
        sltiu t2, t1, 0x2
        bnez t2, tag_unique_accept_candidate
        nop
        ori t6, r0, 0x0
        ori t7, r0, 0x0
        addiu t5, t1, -0x1
    tag_unique_reset_scan_port_index:
        ori t0, r0, 0x0
    tag_unique_scan_roster_slot:
        or a2, t6, r0
        jal tag_roster_character_lookup_
        nop
        bltz v1, tag_unique_next_scan_port
        lw t2, 0x8(sp)
        beql v1, t2, tag_unique_next_scan_port
        addiu t7, t7, 0x1
    tag_unique_next_scan_port:
        addiu t0, t0, 0x1
        sltiu t2, t0, 0x4
        bnez t2, tag_unique_scan_roster_slot
        nop
        addiu t6, t6, 0x1
        sltu t2, t6, t5
        bnez t2, tag_unique_reset_scan_port_index
        nop
        beqz t7, tag_unique_accept_candidate
        nop
        addiu a0, t7, 0x1
        jal Global.get_random_int_safe_
        nop
        bnez v0, tag_unique_reject_candidate
        nop
    tag_unique_accept_candidate:
        ori v1, r0, 0x1
        b tag_unique_restore_frame
        nop
    tag_unique_reject_candidate:
        ori v1, r0, 0x0
    tag_unique_restore_frame:
        lw v0, 0x8(sp)
        lw ra, 0x4(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - K76NativeRandom.native_random_context_and_retry_ != 0x350 {
        error "tag_roster_unique_candidate_ recovered size changed"
    }

    // Read existing per-port roster entries with special Random and closed-port handling.
    tag_roster_character_lookup_:
        lui t1, (K76NativeMatchHistory.NATIVE_MATCH_PORTS >> 16)
        ori t1, t1, (K76NativeMatchHistory.NATIVE_MATCH_PORTS & 0xFFFF)
        sll t2, t0, 0x6
        sll t3, t0, 0x5
        addu t2, t2, t3
        sll t3, t0, 0x4
        addu t2, t2, t3
        sll t3, t0, 0x2
        addu t2, t2, t3
        addu t1, t1, t2
        lbu t2, 0x22(t1)
        ori t3, r0, 0x2
        beq t2, t3, tag_roster_return_missing_character
        nop
        lui t1, (K76NativeMatchHistory.TAG_ROSTER_QUEUE >> 16)
        ori t1, t1, (K76NativeMatchHistory.TAG_ROSTER_QUEUE & 0xFFFF)
        sll t2, t0, 0x4
        sll t3, t0, 0x3
        addu t2, t2, t3
        addu t1, t1, t2
        sll t2, a2, 0x2
        addu t1, t1, t2
        lbu v1, 0x0(t1)
        ori t2, r0, 0x1c
        beq v1, t2, tag_roster_return_missing_character
        ori t2, r0, 0x1b
        bne v1, t2, tag_roster_lookup_return
        nop
        lw t2, 0x10(sp)
        bne a2, t2, tag_roster_read_random_character
        lw t3, 0xc(sp)
        sltu t2, t0, t3
        beqz t2, tag_roster_return_missing_character
        nop
    tag_roster_read_random_character:
        lbu v1, 0x3(t1)
        b tag_roster_lookup_return
        nop
    tag_roster_return_missing_character:
        addiu v1, r0, -0x1
    tag_roster_lookup_return:
        jr ra
        nop
    if pc() - K76NativeRandom.native_random_context_and_retry_ != 0x3F0 {
        error "tag_roster_character_lookup_ recovered size changed"
    }

    // Existing five-word Tag CPU target array and guard byte.
    tag_cpu_target_words:; fill 5 * 4, 0
    tag_cpu_guard_byte:; db 0
}
