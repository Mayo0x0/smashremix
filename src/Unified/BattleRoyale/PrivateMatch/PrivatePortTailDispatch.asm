scope K76PrivateFighterHistory {
    // a0 = charge-table address; a2 = zero-based port / native byte offset.
    // For private ports, translate the record index into the existing history tail.
    // Native ports retain the original address-plus-offset result in a2.
    private_port_tail_dispatch_:
        sltiu t9, a2, 0x4
        bnez t9, return_native_port_offset
        nop
        lui t9, (Kirby.magic_kirby_hat_charge >> 16)
        ori t9, t9, (Kirby.magic_kirby_hat_charge & 0xFFFF)
        subu t9, a0, t9
        srl t9, t9, 0x3
        lui a2, ((K76RecoveredState.magic_kirby_hat_history + 20) >> 16)
        ori a2, a2, ((K76RecoveredState.magic_kirby_hat_history + 20) & 0xFFFF)
        addu a2, a2, t9
        jr ra
        nop
    return_native_port_offset:
        jr ra
        addu a2, a0, a2
        nop
        nop
    if pc() - private_port_tail_dispatch_ != 0x40 {
        error "private_port_tail_dispatch_ recovered size changed"
    }

    // Existing stock/damage sprite coordinate tables, selected by digit count.
}
