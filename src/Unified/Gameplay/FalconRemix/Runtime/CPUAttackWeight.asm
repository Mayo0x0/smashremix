// Existing typed attack data in the native Captain resident sequence.
scope K76HistoricalAIAttackTables {
    macro attack(input_id, start_frame, end_frame, min_x, max_x, min_y, max_y) {
        dw {input_id}, {start_frame}, {end_frame}
        float32 {min_x}, {max_x}, {min_y}, {max_y}
    }
    ground_attacks:
    attack(19, 3, 4, 110.0, 495.0, 35.0, 255.0)
    attack(5, 3, 4, 110.0, 495.0, 35.0, 255.0)
    attack(21, 10, 23, 215.0, 1115.0, 0.0, 330.0)
    attack(23, 4, 11, -230.0, 480.0, 80.0, 750.0)
    attack(25, 14, 23, -430.0, 480.0, 185.0, 880.0)
    attack(32, 4, 10, 105.0, 745.0, -115.0, 245.0)
    attack(34, 8, 27, -560.0, 565.0, -140.0, 190.0)
    attack(9, 25, 59, 45.0, 470.0, 80.0, 370.0)
    attack(13, 23, 56, 115.0, 600.0, 55.0, 2350.0)
    attack(27, 0, 0, 0.0, 0.0, 0.0, 0.0)
    attack(28, 7, 7, 175.0, 525.0, 95.0, 355.0)
    attack(66, 8, 0, 650.0, 1650.0, -100.0, 450.0)
    AI.END_ATTACKS()
    aerial_attacks:
    attack(19, 3, 30, -110.0, 425.0, -40.0, 238.0)
    attack(21, 6, 25, -416.0, 86.0, -49.0, 331.0)
    attack(25, 10, 37, -291.0, 291.0, -150.0, 309.0)
    attack(34, 5, 33, -124.0, 284.0, -303.0, 180.0)
    attack(9, 25, 59, 43.0, 474.0, 81.0, 371.0)
    attack(13, 23, 56, 125.0, 625.0, 25.0, 525.0)
    attack(27, 23, 30, -200.0, 200.0, -200.0, 200.0)
    dw 0xFFFFFFFF // Original end marker; subsequent source owns the following words.
    if pc() - aerial_attacks != 0xC8 {
        error "HistoricalAIAttackTables.asm size changed"
    }
}
fill 0x18, 0 // existing zero padding
// Existing Falcon AI entry and native dispatch.
scope K76ResidualRoutines {
    falcon_attack_weight_entry_:
        addiu sp, sp, -0x20
        sw ra, 0x14(sp)
        lw t0, 0x0(s2)
        ori at, r0, 0x42
        bne t0, at, cpu_attack_weight_check_cpu_level
        nop
        lw t0, 0x8(s0)
        ori at, r0, 0x7
        bne t0, at, cpu_attack_weight_return_zero
        nop
        sll t2, t0, 0x2
        lui t1, (K76Original12Multipliers.match_flags >> 16)
        ori t1, t1, (K76Original12Multipliers.match_flags & 0xFFFF)
        addu t1, t1, t2
        lw t1, 0x0(t1)
        if {defined FALCON_NATIVE_PORTS_ONLY} {
            lbu t2, 0xd(s0)
            sll t2, t2, 2
        } else {
        j K76NativeMatchHistory.private_port_table_index_hook_
        lbu t2, 0xd(s0)
        }
        falcon_cpu_read_port_attack_weight:
        addu t1, t1, t2
        lw t1, 0x0(t1)
        beqz t1, cpu_attack_weight_return_zero
        nop
        lw t4, 0x238(s0)
        beqz t4, cpu_attack_weight_return_zero
        nop
        lw t1, 0x14c(t4)
        bnez t1, cpu_attack_weight_return_zero
        nop
        lui at, 0x3fa0
        mtc1 at, f4
        b CaptainShared.cpu_attack_weight._end
        mul.s f2, f2, f4
    cpu_attack_weight_return_zero:
        b CaptainShared.cpu_attack_weight._end
        mtc1 r0, f2
    cpu_attack_weight_check_cpu_level:
        lbu t0, 0x13(s0)
        addiu t0, t0, -0xa
        bnez t0, CaptainShared.cpu_attack_weight._end
        nop
        lw t0, 0x0(s2)
        addiu at, r0, 0x19
        beq t0, at, CaptainShared.cpu_attack_weight._uair_upsmash
        addiu at, r0, 0x45
        beq t0, at, CaptainShared.cpu_attack_weight._uair_upsmash
        addiu at, r0, 0x46
        beq t0, at, CaptainShared.cpu_attack_weight._uair_upsmash
        addiu at, r0, 0xd
        beq t0, at, CaptainShared.cpu_attack_weight._usp
        nop
        b CaptainShared.cpu_attack_weight._end
        nop
    if pc() - falcon_attack_weight_entry_ != 0xC4 {
        error "falcon_attack_weight_entry_ recovered size changed"
    }

}
