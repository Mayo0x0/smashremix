    // Battle Royale flag and live logical-port checks in the original status callback.
    OS.align(64) // preserve verified original alignment
    private_match_status_dispatch_:
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, private_bridge_match_native_setup
        nop
        lbu t2, 0xd(a0)
        sltiu t3, t2, 0x6
        beqz t3, private_bridge_match_native_setup
        nop
        addiu t3, r0, -0x1
        sb t3, 0x14(a0)
        lui t4, ((K76PrivateFighterHistory.legacy_fighter_record_base) >> 16)
        ori t4, t4, ((K76PrivateFighterHistory.legacy_fighter_record_base) & 0xFFFF)
        lw t5, 0x0(t4)
        lbu t7, 0x9(t4)
        bne t5, t7, private_bridge_status_compute_port_bit
        nop
        lw t8, 0xc(t4)
        nop
        sw t8, 0x4(t4)
    private_bridge_status_compute_port_bit:
        addiu t6, r0, 0x1
        sllv t6, t6, t2
        and t7, t5, t6
        beqz t7, private_bridge_status_return
        nop
        j PrivateMatchResults.private_player_index_
        nor t7, t6, r0
        sw t5, 0x0(t4)
        private_bridge_status_begin_bit_count:
        or t7, t5, r0
        or t8, r0, r0
    private_bridge_status_count_active_bits:
        beqz t7, private_bridge_status_update_packed_slot
        nop
        andi t9, t7, 0x1
        addu t8, t8, t9
        srl t7, t7, 0x1
        b private_bridge_status_count_active_bits
        nop
    private_bridge_status_update_packed_slot:
        lw t7, 0x4(t4)
        sll t9, t2, 0x2
        addiu k0, r0, 0xf
        sllv k0, k0, t9
        nor k0, k0, r0
        and t7, t7, k0
        sllv t8, t8, t9
        or t7, t7, t8
        sw t7, 0x4(t4)
    private_bridge_status_return:
        jr ra
        nop
    private_bridge_match_native_setup:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        j Global.native_entry.fighter.match_setup_resume
        nop
    if pc() - private_match_status_dispatch_ != 0xCC {
        error "private_match_status_dispatch_ recovered size changed"
    }

    // Existing results state record consumed by the relocated A9 routines.
    // A9 reads the byte at +4 for the results draw call; meanings of the
    // other bytes are not yet established. Preserve the original values.
    fill 0x24, 0
    legacy_fighter_record_base: // existing K76 zero-filled storage
    fill 0x4, 0
    legacy_fighter_record_next_word: // existing K76 zero-filled storage
    fill 0x4, 0
    private_results_state_record:
        db 5, 0x3F
        dh 0
    private_results_draw_argument:
        db 0
    private_results_unknown_defaults:
        db 0xFF, 0xFF, 0xFF

