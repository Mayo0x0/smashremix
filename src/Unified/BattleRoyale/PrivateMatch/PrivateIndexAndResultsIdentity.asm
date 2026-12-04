scope K76PrivateFighterHistory {
    // @ Hook context: a0 = stock-table index; s1 = fighter (back check).
    // Native index <5 uses index*7; private index reads the fighter stock byte.
    // Front check obtains the fighter from caller sp+0x1C. Both tail-jump to Stamina.
    private_input_index_hooks_:
        sltiu at, a0, 0x5
        bnez at, private_history_stamina_native_back_index
        nop
        lb a1, 0x14(s1)
        j Stamina.stamina_ko_prevent.resume_back_stock_test
        nop
    private_history_stamina_native_back_index:
        sll a1, a0, 0x3
        subu a1, a1, a0
        j Stamina.stamina_ko_prevent.resume_back_stock_address
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        private_history_stamina_check_front_port:
        sltiu at, a0, 0x5
        bnez at, private_history_stamina_native_front_index
        nop
        lw a1, 0x1c(sp)
        lb a1, 0x14(a1)
        j Stamina.stamina_ko_prevent_front.resume_front_stock_test
        nop
    private_history_stamina_native_front_index:
        sll a1, a0, 0x3
        subu a1, a1, a0
        j Stamina.stamina_ko_prevent_front.resume_front_stock_address
        nop
    if pc() - private_input_index_hooks_ != 0x6C {
        error "private_input_index_hooks_ recovered size changed"
    }

    // Return the existing captured P5 results identity when appropriate.
    OS.align(32) // preserve verified original alignment
    p5_results_character_lookup_:
        lui t0, (((BRRandomResultsFix.p5_recent_randoms_table + 8) + 0x8000) >> 16)
        lw t1, BRRandomResultsFix.p5_recent_randoms_table + 8 & 0xFFFF(t0)
        beq t1, a0, private_history_results_return_private_character_zero
        nop
        j p6_recent_random_history_
        nop
    private_history_results_return_private_character_zero:
        or v0, r0, r0
        jr ra
        nop
    if pc() - p5_results_character_lookup_ != 0x24 {
        error "p5_results_character_lookup_ recovered size changed"
    }

    // Call original character-file setup and animation heap allocation in the accepted order.
}

fill 0xC, 0 // original zero padding
scope PrivateWinnerIdentity {
    // @ Arguments: a0 = native results index. @ Returns: v0 = character ID.
    // Preserve the native lookup unless BR survivor mask is exactly P5 or P6.
    private_winner_character_:
    // Native P1-P4 result is the default.
    sll     v1, a0, 0x2
    lui     v0, 0x8014
    addu    v0, v0, v1
    lw      v0, 0x9BF0(v0)

    // Substitute private identities only while Battle Royale is active.
    lui     t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
    lw      t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
    beq     t1, r0, _return
    nop

    lw      t1, K76PrivateFighterHistory.legacy_fighter_record_base & 0xFFFF(t0)             // BR Results active/survivor mask
    ori     t2, r0, 0x0010
    beq     t1, t2, _p5
    ori     t2, r0, 0x0020
    bne     t1, t2, _return
    nop

    // P6 independently selected kind, retained at P6 state + 4.
    lw      v0, K76PrivateP6State.selected_character & 0xFFFF(t0)
    jr      ra
    nop

_p5:
    lw      v0, BRRandomResultsFix.p5_recent_randoms_table + 8 & 0xFFFF(t0)
_return:
    jr      ra
    nop

}
scope BRRandomResultsFix {
    random_results_resolve_full_roster_:
    j       p5_full_roster_exact_history_
    nop

}
fill 0x78, 0 // original zero padding
