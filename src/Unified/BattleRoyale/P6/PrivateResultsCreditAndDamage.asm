    dw 0, -1, 0 // remaining retired record words; first word is the preceding nop
    private_ko_credit_:
    lw k0, 0x80c(a0)
    addiu k1, t2, -0x5
    bnez k1, private_results_ko_credit_validate_owner
    nop
    lui k1, ((private_results_match_state + 8) >> 16)
    ori k1, k1, ((private_results_match_state + 8) & 0xFFFF)
    lw k0, 0x0(k1)
    private_results_ko_credit_validate_owner:
    sltiu k1, k0, 0x6
    beqz k1, private_results_ko_credit_resume
    nop
    beq k0, t2, private_results_ko_credit_resume
    nop
    lui k1, (private_results_match_state >> 16)
    ori k1, k1, (private_results_match_state & 0xFFFF)
    addu k1, k1, k0
    lbu v0, 0x0(k1)
    addiu v0, v0, 0x1
    sb v0, 0x0(k1)
    private_results_ko_credit_resume:
    and t5, t5, t7
    sw t5, 0x0(t4)
    j K76PrivateFighterHistory.private_bridge_status_begin_bit_count
    nop
    nop
    nop
    private_damage_owner_:
    sw a1, 0x80c(a0)
    lui k0, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw k0, VersusModeState.br_mode_flag & 0xFFFF(k0)
    beqz k0, private_results_damage_owner_resume
    nop
    lbu k0, 0xd(a0)
    addiu k0, k0, -0x5
    bnez k0, private_results_damage_owner_resume
    nop
    lui k1, ((private_results_match_state + 8) >> 16)
    ori k1, k1, ((private_results_match_state + 8) & 0xFFFF)
    sw a1, 0x0(k1)
    private_results_damage_owner_resume:
    j Global.native_entry.fighter.damage_owner_resume
    nop
    nop
    nop
    private_match_reset_:
    lui k1, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw k1, VersusModeState.br_mode_flag & 0xFFFF(k1)
    beqz k1, private_results_match_reset_resume
    nop
    lui k1, (private_results_match_state >> 16)
    ori k1, k1, (private_results_match_state & 0xFFFF)
    sw r0, 0x0(k1)
    sw r0, 0x4(k1)
    addiu k0, r0, -0x1
    sw k0, 0x8(k1)
    private_results_match_reset_resume:
    j Global.native_entry.fighter.match_reset_resume
    nop
    private_player_index_:
    lw k0, 0x808(a0)
    addiu k1, k0, -0x6
    bnez k1, private_results_player_index_private_credit
    addiu k0, r0, 0x5
    j private_results_ko_credit_validate_owner
    nop
    private_results_player_index_private_credit:
    j private_ko_credit_
    nop
