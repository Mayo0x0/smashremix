scope K76NativeMatchHistory {
    p5_hud_setup_and_visibility_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, p5_hud_native_four_slot_setup
        nop
        lw t1, K76PrivateMatchStorage.p5_active & 0xFFFF(t0)
        beqz t1, p5_hud_call_native_setup
        nop
        lw t2, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t0)
        beqz t2, p5_hud_call_native_setup
        nop
        lb t3, 0x14(t2)
        bltz t3, p5_hud_call_native_setup
        nop
        lui t4, 0x8013
        addiu t4, t4, 0x1748
        lw t5, 0x60(t4)
        bnez t5, p5_hud_call_native_setup
        nop
        addiu t6, t0, ((K76BRResultsPositions.five_port_x) & 0xFFFF)
        lui t7, 0x8013
        sw t6, 0x1588(t7)
        jal K76PrivateFighterHistory.p6_hud_reset_callback
        nop
    p5_hud_call_native_setup:
        jal P5StockheadOwnershipK76.later_entry_
        nop
        lui t0, 0x8013
        addiu t0, t0, 0x1598
        lui t6, ((Global.match_info + 0x8000) >> 16)
        lw t6, Global.match_info & 0xFFFF(t6)
        addiu t1, r0, 0x0
        addiu t2, r0, 0x5
    p5_hud_layout_iterate_slot:
        lw t3, 0x60(t0)
        beqz t3, p5_hud_layout_next_slot
        nop
        lui t4, 0x3f1a
        sw t4, 0xc(t0)
        addiu t5, r0, 0x4
        beq t1, t5, p5_status_byte
        nop
        or a0, t1, r0
        jal native_port_stock_lookup_
        nop
        or t7, v0, r0
        j p5_hud_call_stockhead_visibility
        nop
        nop
        nop
        nop
    p5_status_byte:
        lui t7, (((K76PrivateMatchStorage.p5_match_record + 0x2B) + 0x8000) >> 16)
        lb t7, K76PrivateMatchStorage.p5_match_record + 0x2B & 0xFFFF(t7)
    p5_hud_call_stockhead_visibility:
        jal native_stockhead_visibility_adapter_
        nop
        j p5_hud_layout_next_slot
        nop
    p5_hud_layout_next_slot:
        addiu t0, t0, 0x6c
        addiu t1, t1, 0x1
        bne t1, t2, p5_hud_layout_iterate_slot
        nop
        b p5_hud_restore_frame
        nop
    p5_hud_native_four_slot_setup:
        lui t0, 0x8013
        addiu t0, t0, 0x1598
        addiu t1, r0, 0x4
    p5_hud_native_visibility_loop:
        lw t2, 0x60(t0)
        beqz t2, p5_hud_native_next_slot
        nop
        addiu t3, r0, 0x1
        sb t3, 0x69(t0)
    p5_hud_native_next_slot:
        addiu t0, t0, 0x6c
        addiu t1, t1, -0x1
        bnez t1, p5_hud_native_visibility_loop
        nop
    p5_hud_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    if pc() - p5_hud_setup_and_visibility_ != 0x134 {
        error "p5_hud_setup_and_visibility_ recovered size changed"
    }

    // Walk live fighter object list and return the signed stock byte for the requested port.
    native_port_stock_lookup_:
        lui t8, 0x8004
        lw t8, 0x66fc(t8)
    native_port_stock_scan_fighters:
        beqz t8, native_port_stock_return_missing
        nop
        lw t9, 0x84(t8)
        beqz t9, native_port_stock_next_fighter
        nop
        lbu v1, 0xd(t9)
        beq v1, a0, native_port_stock_return_count
        nop
    native_port_stock_next_fighter:
        b native_port_stock_scan_fighters
        lw t8, 0x4(t8)
    native_port_stock_return_count:
        lb v0, 0x14(t9)
        jr ra
        nop
    native_port_stock_return_missing:
        addiu v0, r0, -0x1
        jr ra
        nop
    if pc() - p5_hud_setup_and_visibility_ != 0x17C {
        error "native_port_stock_lookup_ recovered size changed"
    }

    // Apply original visibility and stockhead constructor callsite continuation.
    native_stockhead_visibility_adapter_:
        bltz t7, native_stockhead_check_private_port
        nop
        addiu t4, r0, 0x1
        sb t4, 0x69(t0)
        jr ra
        nop
    native_stockhead_check_private_port:
        addiu t5, r0, 0x4
        beq t1, t5, native_stockhead_visibility_return
        nop
        sb r0, 0x69(t0)
    native_stockhead_visibility_return:
        jr ra
    native_stockhead_callsite_resume:
        jal P5StockheadOwnershipK76.later_entry_
        nop
        lw ra, 0x54(sp)
        j Global.native_entry.hud.setup_native_resume
        nop
    if pc() - p5_hud_setup_and_visibility_ != 0x1BC {
        error "native_stockhead_visibility_adapter_ recovered size changed"
    }

    // Original private AI callback check and native table fallback.
}
