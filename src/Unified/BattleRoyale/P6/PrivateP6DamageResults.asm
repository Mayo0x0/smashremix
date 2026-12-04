p6_damage_hud_result_callback_:
    addiu sp, sp, -0x20
    sw ra, 0x14(sp)
    lw v1, 0x84(a0)
    j PrivateDamageHUD.p6_result_lookup_live_damage
    nop
    sll t7, v1, 0x3
    subu t7, t7, v1
    sll t7, t7, 0x2
    addu t7, t7, v1
    sll t7, t7, 0x2
    addu t8, t6, t7
p6_result_dispatch_live_status:
    j PrivateDamageHUD.p6_live_fighter_status_
p6_result_check_status_sentinel:
    addiu at, r0, -0x1
    or a1, a0, r0
    bne t9, at, p6_phase_calculate_private_port_stride
    sll t4, v1, 0x3
    sll t0, v1, 0x3
    subu t0, t0, v1
    sll t0, t0, 0x2
    subu t0, t0, v1
    lui t1, (((K76PrivateFighterHistory.legacy_damage_digit_delay_word) + 0x8000) >> 16)
    addiu t1, t1, ((K76PrivateFighterHistory.legacy_damage_digit_delay_word) & 0xFFFF)
    sll t0, t0, 0x2
    addu v0, t0, t1
    lbu a0, 0x68(v0)
    beqzl a0, p6_phase_render_return
    lw ra, 0x14(sp)
    lbu t2, 0x65(v0)
    beqzl t2, p6_phase_status_store_zero_flag
    addiu t3, a0, -0x1
    or a0, a1, r0
    jal PrivateDamageHUD.damage_hud_update_digit_delay_
    sw v0, 0x18(sp)
    lw v0, 0x18(sp)
    lbu a0, 0x68(v0)
    addiu t3, a0, -0x1
p6_phase_status_store_zero_flag:
    b p6_render_restore_return_address
    sb t3, 0x68(v0)
p6_phase_calculate_private_port_stride:
    subu t4, t4, v1
    sll t4, t4, 0x2
    subu t4, t4, v1
    sll t4, t4, 0x2
    lui t5, (((K76PrivateFighterHistory.private_history_apply_digit_positions + 0xD) + 0x8000) >> 16)
    addu t5, t5, t4
    lbu t5, K76PrivateFighterHistory.private_history_apply_digit_positions + 0xD & 0xFFFF(t5)
    beqz t5, p6_phase_call_damage_renderer
    nop
    jal PrivateDamageHUD.damage_hud_update_digit_delay_
    or a0, a1, r0
    b p6_phase_render_return
    lw ra, 0x14(sp)
p6_phase_call_damage_renderer:
    jal PrivateDamageHUD.render_private_damage_hud_
    or a0, a1, r0
p6_render_restore_return_address:
    lw ra, 0x14(sp)
p6_phase_render_return:
    addiu sp, sp, 0x20
    jr ra
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
