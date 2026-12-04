// Existing R25 HUD body contiguous with AA Results and snapshot owners.
scope PrivateDamageHUD {
    render_private_damage_hud_:
    addiu sp, sp, -0x78
    sw ra, 0x1c(sp)
    sw s0, 0x18(sp)
    sw a0, 0x78(sp)
    lw v1, 0x84(a0)
    j damage_runtime_query_p6_damage_source

    nop // original zero instruction
    sll t8, v1, 0x3
    subu t8, t8, v1
    sll t8, t8, 0x2
    addu t8, t8, v1
    sll t8, t8, 0x2
    addu a1, t7, t8
    lw t4, 0x6c(a1)
    damage_hud_compute_port_stride:
    sll t9, v1, 0x3
    subu t9, t9, v1
    slti at, t4, 0x3e8
    bnez at, damage_hud_complete_port_stride
    or a2, t4, r0
    addiu a2, r0, 0x3e7
    damage_hud_complete_port_stride:
    sll t9, t9, 0x2
    subu t9, t9, v1
    lui t5, (((K76PrivateFighterHistory.legacy_damage_digit_delay_word) + 0x8000) >> 16)
    addiu t5, t5, ((K76PrivateFighterHistory.legacy_damage_digit_delay_word) & 0xFFFF)
    sll t9, t9, 0x2
    addu t1, t9, t5
    j damage_runtime_check_scale_screen
    addiu t6, r0, 0x16
    damage_hud_compare_current_damage:
    lui at, 0x3f80
    subu v0, t4, t6
    bnez v0, damage_hud_choose_delta_scale

    nop // original zero instruction
    mtc1 at, f4

    nop // original zero instruction
    c.eq.s f14, f4

    nop // original zero instruction
    bc1fl damage_hud_load_digit_timer
    lw t3, 0x8(t1)
    b damage_hud_restore_render_registers
    lw ra, 0x1c(sp)
    damage_hud_choose_delta_scale:
    bgez v0, damage_hud_convert_damage_delta
    lui at, 0x3f80
    mtc1 at, f14
    b damage_hud_load_digit_timer
    lw t3, 0x8(t1)
    damage_hud_convert_damage_delta:
    mtc1 v0, f6
    lui at, 0x4396
    mtc1 at, f10
    cvt.s.w f8, f6
    lui at, 0x3f80
    mtc1 at, f18
    addiu t7, r0, 0x4
    addiu t8, r0, 0x1
    sw t7, 0x4(t1)
    div.s f16, f8, f10
    sw t8, 0x8(t1)
    add.s f14, f16, f18
    lw t3, 0x8(t1)
    damage_hud_load_digit_timer:
    lw t2, 0x4(t1)
    addiu t9, r0, 0x4
    j damage_runtime_dispatch_p6_status

    nop // original zero instruction
    damage_hud_save_custom_digit_count:
    b damage_hud_dispatch_private_fighter
    sw t9, 0x54(sp)
    sw v1, 0x54(sp)
    damage_hud_dispatch_private_fighter:
    j damage_hud_load_p6_fighter_for_render
    nop

    nop // original zero instruction
    damage_hud_damage_render_mode_check:
    bne t5, at, damage_hud_prepare_native_conversion
    or a0, a2, r0
    j damage_runtime_check_singleplayer_digit_mode
    damage_hud_subtract_digit_count:
    subu a0, t6, a2
    damage_hud_clamp_digit_count:
    bgez a0, damage_hud_prepare_digit_conversion
    addiu s0, sp, 0x3c
    or a0, r0, r0
    damage_hud_prepare_digit_conversion:
    or a1, s0, r0
    sw v1, 0x74(sp)
    sw t1, 0x24(sp)
    sw t2, 0x50(sp)
    sw t3, 0x4c(sp)
    sw t4, 0x64(sp)
    jal Global.native_entry.hud.damage_digit_conversion_setup
    swc1 f14, 0x40(sp)
    lw t1, 0x24(sp)
    lw v1, 0x74(sp)
    lw t2, 0x50(sp)
    lw t3, 0x4c(sp)
    lw t4, 0x64(sp)
    lwc1 f14, 0x40(sp)
    or a2, v0, r0
    b damage_hud_convert_current_damage
    sb v0, 0x66(t1)
    damage_hud_prepare_native_conversion:
    sw v1, 0x74(sp)
    sw t1, 0x24(sp)
    sw t2, 0x50(sp)
    sw t3, 0x4c(sp)
    sw t4, 0x64(sp)
    jal Global.native_entry.hud.damage_native_conversion_setup
    swc1 f14, 0x40(sp)
    lw t1, 0x24(sp)
    lw v1, 0x74(sp)
    lw t2, 0x50(sp)
    lw t3, 0x4c(sp)
    lw t4, 0x64(sp)
    lwc1 f14, 0x40(sp)
    or a2, v0, r0
    sb v0, 0x66(t1)
    damage_hud_convert_current_damage:
    or a0, a2, r0
    or a1, s0, r0
    sw v1, 0x74(sp)
    sw a2, 0x60(sp)
    sw t1, 0x24(sp)
    sw t2, 0x50(sp)
    sw t3, 0x4c(sp)
    sw t4, 0x64(sp)
    jal Global.native_entry.hud.damage_value_conversion_call
    swc1 f14, 0x40(sp)
    mtc1 v0, f8
    lui t0, 0x8013
    lw v1, 0x74(sp)
    cvt.s.w f10, f8
    lwc1 f14, 0x40(sp)
    addiu t0, t0, 0x1580
    lw t7, 0x8(t0)
    sll t8, v1, 0x2
    lui at, 0x3f80
    mul.s f16, f10, f14
    addu t9, t7, t8
    mtc1 at, f0
    lw t5, 0x0(t9)
    lui at, 0x3f00
    mtc1 at, f12
    mtc1 t5, f4
    c.lt.s f0, f14
    mul.s f18, f16, f12
    lw a2, 0x60(sp)
    lw t1, 0x24(sp)
    lw t2, 0x50(sp)
    lw t3, 0x4c(sp)
    lw t4, 0x64(sp)
    cvt.s.w f6, f4
    lw t6, 0x78(sp)
    addiu a3, r0, -0x5
    bc1f damage_hud_load_digit_sprite
    add.s f2, f6, f18
    bnez t2, damage_hud_load_digit_sprite
    lui at, 0x8013
    lwc1 f4, 0xc60(at)
    sub.s f14, f14, f4
    c.lt.s f14, f0

    nop // original zero instruction
    bc1fl damage_hud_calculate_spacing
    lw t7, 0x74(t6)
    mov.s f14, f0
    damage_hud_load_digit_sprite:
    lw t7, 0x74(t6)
    damage_hud_calculate_spacing:
    addiu a1, a2, -0x1
    lui a2, 0x8013
    jal DragonKingHUD.set_horizontal_spacing_
    lw a0, 0x8(t7)
    beqz a0, damage_hud_decrement_first_timer

    nop // original zero instruction
    damage_hud_process_digit_sprite:
    bgez a1, damage_hud_read_digit_value
    addu t5, s0, a1
    lhu t8, 0x24(a0)
    ori t9, t8, 0x4
    b damage_hud_advance_digit_sprite
    sh t9, 0x24(a0)
    damage_hud_read_digit_value:
    lbu v1, 0x0(t5)
    lw v0, 0x54(a0)
    lui at, 0x4f80
    sll t6, v1, 0x2
    addu t7, a2, t6
    sb v1, 0x10(v0)
    lw t8, 0x0(t7)
    mtc1 t8, f8

    nop // original zero instruction
    cvt.s.w f10, f8
    mul.s f0, f10, f14

    nop // original zero instruction
    mul.s f16, f0, f12
    sub.s f6, f2, f16
    swc1 f6, 0x0(v0)
    lhu t9, 0xc(t0)
    mtc1 t9, f18
    bgez t9, damage_hud_store_digit_position
    cvt.s.w f4, f18
    mtc1 at, f8

    nop // original zero instruction
    add.s f4, f4, f8
    damage_hud_store_digit_position:
    swc1 f4, 0x4(v0)
    lhu t5, 0x24(a0)
    sub.s f2, f2, f0
    and t6, t5, a3
    sh t6, 0x24(a0)
    damage_hud_advance_digit_sprite:
    lw a0, 0x8(a0)
    addiu a1, a1, -0x1
    bnez a0, damage_hud_process_digit_sprite

    nop // original zero instruction
    damage_hud_decrement_first_timer:
    blez t2, damage_hud_decrement_second_timer

    nop // original zero instruction
    addiu t2, t2, -0x1
    damage_hud_decrement_second_timer:
    blezl t3, damage_hud_dispatch_timer_commit
    lw t7, 0x54(sp)
    addiu t3, t3, -0x1
    lw t7, 0x54(sp)
    damage_hud_dispatch_timer_commit:
    j damage_runtime_check_br_timer_commit

    nop // original zero instruction
    damage_hud_store_hud_timers:
    sw t2, 0x4(t1)
    sw t3, 0x8(t1)
    sb t7, 0x64(t1)
    lw ra, 0x1c(sp)
    damage_hud_restore_render_registers:
    lw s0, 0x18(sp)
    addiu sp, sp, 0x78
    jr ra

    nop // original zero instruction
    nop // original zero instruction
    damage_hud_update_digit_delay_:
    addiu sp, sp, -0x40
    sw ra, 0x14(sp)
    sw a0, 0x40(sp)
    lw t0, 0x84(a0)
    lui t8, (((K76PrivateFighterHistory.legacy_damage_digit_delay_word) + 0x8000) >> 16)
    addiu t8, t8, ((K76PrivateFighterHistory.legacy_damage_digit_delay_word) & 0xFFFF)
    sll t7, t0, 0x3
    subu t7, t7, t0
    sll t7, t7, 0x2
    subu t7, t7, t0
    sll t7, t7, 0x2
    addu a3, t7, t8
    lbu v0, 0x67(a3)
    or t6, a0, r0
    addiu a1, r0, 0x6
    slti at, v0, 0x13
    beqz at, damage_hud_load_digit_sprite_list
    or v1, v0, r0
    div v0, a1
    mflo a0
    bnez a1, damage_hud_check_divisor_minus_one

    nop // original zero instruction
    break 0x01C00
    damage_hud_check_divisor_minus_one:
    addiu at, r0, -0x1
    bne a1, at, damage_hud_multiply_quotient
    lui at, 0x8000
    bne v1, at, damage_hud_multiply_quotient

    nop // original zero instruction
    break 0x01800
    damage_hud_multiply_quotient:
    multu a0, a1
    mflo t9
    subu t1, v1, t9
    bnezl t1, damage_hud_save_digit_count
    addiu t1, v0, 0x1
    lbu t2, 0x66(a3)
    subu a1, t2, a0
    blez a1, damage_hud_increment_digit_count
    or a0, a1, r0
    sw a3, 0x1c(sp)
    jal Global.get_random_int_
    sw t0, 0x3c(sp)
    lw a3, 0x1c(sp)
    lw t0, 0x3c(sp)
    or a1, r0, r0
    lbu a2, 0x66(a3)
    or a0, r0, r0
    addiu t6, r0, 0x1
    blez a2, damage_hud_compute_digit_table_offsets
    sll t7, t0, 0x3
    sll t3, t0, 0x3
    subu t3, t3, t0
    sll t3, t3, 0x2
    subu t3, t3, t0
    lui t4, (((K76PrivateFighterHistory.legacy_damage_digit_delay_word) + 0x8000) >> 16)
    addiu t4, t4, ((K76PrivateFighterHistory.legacy_damage_digit_delay_word) & 0xFFFF)
    sll t3, t3, 0x2
    addu v1, t3, t4
    damage_hud_scan_digit_records:
    lbu t5, 0x21(v1)
    bnezl t5, damage_hud_advance_digit_record
    addiu a0, a0, 0x1
    beq a1, v0, damage_hud_compute_digit_table_offsets
    addiu a1, a1, 0x1
    addiu a0, a0, 0x1
    damage_hud_advance_digit_record:
    slt at, a0, a2
    bnez at, damage_hud_scan_digit_records
    addiu v1, v1, 0x14
    damage_hud_compute_digit_table_offsets:
    subu t7, t7, t0
    sll t7, t7, 0x2
    sll t8, a0, 0x2
    addu t8, t8, a0
    subu t7, t7, t0
    sll t7, t7, 0x2
    sll t8, t8, 0x2
    addu t9, t7, t8
    lui at, (((K76PrivateFighterHistory.legacy_damage_digit_delay_word + 0x21) + 0x8000) >> 16)
    addu at, at, t9
    sb t6, K76PrivateFighterHistory.legacy_damage_digit_delay_word + 0x21 & 0xFFFF(at)
    lbu v0, 0x67(a3)
    damage_hud_increment_digit_count:
    addiu t1, v0, 0x1
    damage_hud_save_digit_count:
    sb t1, 0x67(a3)
    damage_hud_load_digit_sprite_list:
    lw t2, 0x40(sp)
    lui at, 0x3f80
    lw t3, 0x74(t2)
    lw v1, 0x8(t3)
    beqzl v1, damage_hud_return_from_sprite_update
    lw ra, 0x14(sp)
    mtc1 at, f0

    nop // original zero instruction
    lhu t4, 0x24(v1)
    damage_hud_check_sprite_flag:
    andi t5, t4, 0x4
    bnezl t5, damage_hud_advance_sprite_list
    lw v1, 0x8(v1)
    lw v0, 0x54(v1)
    lbu t7, 0x11(v0)
    beqzl t7, damage_hud_advance_sprite_list
    lw v1, 0x8(v1)
    lwc1 f4, 0xc(v0)
    lwc1 f8, 0x0(v0)
    lwc1 f10, 0x8(v0)
    add.s f6, f4, f0
    lwc1 f18, 0x4(v0)
    add.s f16, f8, f10
    swc1 f6, 0xc(v0)
    lwc1 f4, 0xc(v0)
    swc1 f16, 0x0(v0)
    add.s f6, f18, f4
    swc1 f6, 0x4(v0)
    lw v1, 0x8(v1)
    damage_hud_advance_sprite_list:
    bnezl v1, damage_hud_check_sprite_flag
    lhu t4, 0x24(v1)
    lw ra, 0x14(sp)
    damage_hud_return_from_sprite_update:
    addiu sp, sp, 0x40
    jr ra

    nop // original zero instruction
    nop // original zero instruction
    nop // original zero instruction
    damage_hud_p6_damage_source_lookup:
    lui t0, (((K76PrivateP6State.fighter_ready) + 0x8000) >> 16)
    lw t1, K76PrivateP6State.fighter_ready & 0xFFFF(t0)
    addiu t2, r0, 1
    bne t1, t2, damage_hud_p6_damage_source_unavailable

    nop // original zero instruction
    lw t1, K76PrivateP6State.fighter & 0xFFFF(t0)
    beqz t1, damage_hud_p6_damage_source_unavailable

    nop // original zero instruction
    addiu v0, t0, ((K76PrivateMatchStorage.p6_private_hud_record) & 0xFFFF)
    lw t2, 0x8(t1)
    nop
    lw t2, 0x20(t1)
    nop
    lb t3, 0x14(t1)
    nop
    nop
    addiu t2, r0, 0x4
    nop
    slti t2, t3, 0x0

    xori t2, t2, 0x1

    sb t2, 0x69(v0)
    jr ra

    nop // original zero instruction
    damage_hud_p6_damage_source_unavailable:
    or v0, r0, r0
    jr ra

    nop // original zero instruction
    addiu t0, r0, 0x5
    bne a0, t0, damage_hud_private_damage_lookup_miss

    nop // original zero instruction
    lui t0, (((K76PrivateP6State.fighter_ready) + 0x8000) >> 16)
    lw t1, K76PrivateP6State.fighter_ready & 0xFFFF(t0)
    addiu t2, r0, 1
    bne t1, t2, damage_hud_private_damage_lookup_miss

    nop // original zero instruction
    lw t1, K76PrivateP6State.fighter & 0xFFFF(t0)
    beqz t1, damage_hud_private_damage_lookup_miss

    nop // original zero instruction
    addiu v0, t0, ((K76PrivateMatchStorage.p6_private_hud_record) & 0xFFFF)
    jr ra

    nop // original zero instruction
    damage_hud_private_damage_lookup_miss:
    or v0, r0, r0
    jr ra

    nop // original zero instruction
    damage_hud_load_p6_fighter_for_render:
    lui t5, ((K76PrivateP6State.fighter + 0x8000) >> 16)
    lw t5, K76PrivateP6State.fighter & 0xFFFF(t5)
    beqz t5, damage_hud_dispatch_screen_render
    nop
    lbu t5, 0xb(t5)
    damage_hud_dispatch_screen_render:
    j damage_runtime_check_render_screen
    nop


}
