// Existing K76 resident source; emitted in the original layout order.
scope K76NativeRandom {
    native_random_context_and_retry_:
        lui a0, (K76NativeMatchHistory.RANDOM_PICKER_PORT >> 16)
        ori a0, a0, (K76NativeMatchHistory.RANDOM_PICKER_PORT & 0xFFFF)
        addiu t0, r0, -0x1
        sw t0, 0x0(a0)
        jr ra
        nop
    native_random_validator_entry:
        or a0, v0, r0
        jal br_native_unique_character_
        lw a1, 0x2c(sp)
        beqz v1, native_random_retry_character
        nop
        or t9, v0, r0
        sw v0, 0x34(sp)
        j CharacterSelect.save_random_char_.random_check_team_costume
        nop
    native_random_retry_character:
        j CharacterSelect.save_random_char_._vs_loop
        lw v1, 0x2c(sp)
    if pc() - native_random_context_and_retry_ != 0x44 {
        error "native_random_context_and_retry_ recovered size changed"
    }

    // Existing P1-P4 exact-identity validator for CSS and match-start random resolution.
    br_native_unique_character_:
        addiu sp, sp, -0x20
        sw ra, 0x4(sp)
        sw a0, 0x8(sp)
        sw a1, 0xc(sp)
        ori t0, r0, 0x0
    native_random_scan_port_loop:
        lw a1, 0xc(sp)
        beq t0, a1, native_random_next_port
        nop
        lui t1, 0x8013
        ori t1, t1, 0xba88
        ori t2, r0, 0xbc
        multu t0, t2
        mflo t2
        addu t1, t1, t2
        lw t2, 0x48(t1)
        ori t3, r0, 0x1c
        beq t2, t3, native_random_next_port
        ori t3, r0, 0x1b
        bne t2, t3, native_random_compare_character
        nop
        lw a1, 0xc(sp)
        sltu t3, t0, a1
        nop
        nop
        lui t1, (K76NativeMatchHistory.NATIVE_MATCH_PORTS >> 16)
        ori t1, t1, (K76NativeMatchHistory.NATIVE_MATCH_PORTS & 0xFFFF)
        sll t3, t0, 0x6
        sll t2, t0, 0x5
        addu t3, t3, t2
        sll t2, t0, 0x4
        addu t3, t3, t2
        sll t2, t0, 0x2
        addu t3, t3, t2
        addu t1, t1, t3
        lbu t2, 0x23(t1)
    native_random_compare_character:
        ori a0, t2, 0x0
        jal K76NativeMatchHistory.random_identity_and_retry_
        lw a1, 0x8(sp)
        bnez v0, native_random_reject_duplicate
    native_random_next_port:
        addiu t0, t0, 0x1
        sltiu t1, t0, 0x4
        bnez t1, native_random_scan_port_loop
        ori v1, r0, 0x1
        b native_random_restore_frame
        nop
    native_random_reject_duplicate:
        ori v1, r0, 0x0
    native_random_restore_frame:
        lw v0, 0x8(sp)
        lw ra, 0x4(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - native_random_context_and_retry_ != 0x10C {
        error "br_native_unique_character_ recovered size changed"
    }

}
