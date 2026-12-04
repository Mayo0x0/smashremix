scope K76ResidualRoutines {
    // Existing stock icon position adjustment when sprite scale is 0.625.
// Existing implementation emitted in sequential recovered resident source.
    result_place_override_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        jal Global.native_entry.results.place_override_native_call
        nop
        lui t0, ((K76MasterHandState.vs_eliminated) >> 16)
        ori t0, t0, ((K76MasterHandState.vs_eliminated) & 0xFFFF)
        addu t0, t0, s0
        lbu t0, 0x0(t0)
        beqz t0, result_place_restore_frame
        nop
        or v0, t0, r0
    result_place_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    if pc() - result_place_override_ != 0x38 {
        error "result_place_override_ recovered size changed"
    }

    // Adjust native four-port result ordering with the existing overrides.
    recalculate_result_places_:
        lui t0, ((K76MasterHandState.vs_eliminated) >> 16)
        ori t0, t0, ((K76MasterHandState.vs_eliminated) & 0xFFFF)
        ori t1, r0, 0x0
    result_places_scan_eliminated_bosses:
        lbu t2, 0x0(t0)
        beqz t2, result_places_next_boss_port
        nop
        lui t3, 0x8013
        ori t3, t3, 0x9bb0
        lui t4, 0x8013
        ori t4, t4, 0x9bd0
        lui t5, ((K76MasterHandState.vs_eliminated) >> 16)
        ori t5, t5, ((K76MasterHandState.vs_eliminated) & 0xFFFF)
        ori t6, r0, 0x0
    result_places_scan_other_ports:
        lw t7, 0x0(t4)
        beqz t7, result_places_next_other_port
        nop
        beq t6, t1, result_places_next_other_port
        nop
        addu at, t5, t6
        lbu at, 0x0(at)
        bnez at, result_places_next_other_port
        nop
        lw t7, 0x0(t3)
        beqz t7, result_places_next_other_port
        nop
        sltu at, t7, t2
        beqz at, result_places_next_other_port
        nop
        addiu t7, t7, -0x1
        sw t7, 0x0(t3)
    result_places_next_other_port:
        addiu t3, t3, 0x4
        addiu t4, t4, 0x4
        addiu t6, t6, 0x1
        sltiu at, t6, 0x4
        bnez at, result_places_scan_other_ports
        nop
    result_places_next_boss_port:
        addiu t0, t0, 0x1
        addiu t1, t1, 0x1
        sltiu at, t1, 0x4
        bnez at, result_places_scan_eliminated_bosses
        nop
        lui t0, ((K76MasterHandState.vs_eliminated) >> 16)
        ori t0, t0, ((K76MasterHandState.vs_eliminated) & 0xFFFF)
        lui t3, 0x8013
        ori t3, t3, 0x9bb0
        ori t1, r0, 0x0
    result_places_write_boss_placement_loop:
        lbu t2, 0x0(t0)
        beqz t2, result_places_next_final_port
        nop
        addiu t2, t2, -0x1
        sw t2, 0x0(t3)
    result_places_next_final_port:
        addiu t0, t0, 0x1
        addiu t3, t3, 0x4
        addiu t1, t1, 0x1
        sltiu at, t1, 0x4
        bnez at, result_places_write_boss_placement_loop
        nop
        j Global.native_entry.results.recalculate_places_resume
        nop
    if pc() - recalculate_result_places_ != 0xEC {
        error "recalculate_result_places_ recovered size changed"
    }

}

