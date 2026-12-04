scope K76NativeMatchHistory {
    // a0 = zero-based port to retain; clear the other taunt-mask words for ports 0..4.
    // Branch-likely delay slots are intentional: stores execute only for nonmatching lanes.
    // Preserve t0 and t1; out-of-range inputs clear all five words.
    clear_port_record_a_:
        addiu sp, sp, -0x10
        sw t0, 0x4(sp)
        sw t1, 0x8(sp)
        lui t0, (K76RecoveredState.taunt_mask >> 16)
        ori t0, t0, (K76RecoveredState.taunt_mask & 0xFFFF)
        bnezl a0, check_taunt_port_2
        sw r0, 0x0(t0)
    check_taunt_port_2:
        ori t1, r0, 0x1
        bnel a0, t1, check_taunt_port_3
        sw r0, 0x4(t0)
    check_taunt_port_3:
        ori t1, r0, 0x2
        bnel a0, t1, check_taunt_port_4
        sw r0, 0x8(t0)
    check_taunt_port_4:
        ori t1, r0, 0x3
        bnel a0, t1, check_taunt_port_5
        sw r0, 0xc(t0)
    check_taunt_port_5:
        ori t1, r0, 0x4
        bnel a0, t1, restore_taunt_clear_frame
        sw r0, 0x10(t0)
    restore_taunt_clear_frame:
        lw t0, 0x4(sp)
        lw t1, 0x8(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
    if pc() - clear_port_record_a_ != 0x60 {
        error "clear_port_record_a_ recovered size changed"
    }

    // Clear the selected one of five existing indexed word records in the second table.
}
