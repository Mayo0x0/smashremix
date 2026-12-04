p6_damage_sprite_callback_:
    addiu sp, sp, -0x80
    sw s4, 0x40(sp)
    sw ra, 0x44(sp)
    sw s3, 0x3c(sp)
    sw s2, 0x38(sp)
    sw s1, 0x34(sp)
    sw s0, 0x30(sp)
    sdc1 f24, 0x28(sp)
    sdc1 f22, 0x20(sp)
    sdc1 f20, 0x18(sp)
    lw s0, 0x74(a0)
    lui s4, 0x8004
    addiu s4, s4, 0x65b0
    or s2, a0, r0
    or a0, s4, r0
    jal Global.native_entry.hud.damage_sprite_first_native_call
    or a1, s0, r0
    or a0, s4, r0
    jal Global.native_entry.hud.damage_sprite_second_native_call
    or a1, s0, r0
    jal Global.native_entry.hud.damage_sprite_third_native_call
    addiu a0, s0, 0x10
    lw v0, 0x84(s2)
    lui t7, (((K76PrivateFighterHistory.legacy_damage_digit_delay_word) + 0x8000) >> 16)
    addiu t7, t7, ((K76PrivateFighterHistory.legacy_damage_digit_delay_word) & 0xFFFF)
    sll t6, v0, 0x3
    subu t6, t6, v0
    sll t6, t6, 0x2
    subu t6, t6, v0
    sll t6, t6, 0x2
    addu s1, t6, t7
    lbu t8, 0x69(s1)
    sll t0, v0, 0x3
    lui t9, 0x800a
    beqz t8, p6_sprite_restore_return_address
    subu t0, t0, v0
    j PrivateDamageHUD.p6_match_lookup_live_damage
    nop
    addu t0, t0, v0
    sll t0, t0, 0x2
    addu t1, t9, t0
p6_match_dispatch_live_status:
    j PrivateDamageHUD.p6_live_status_check_
    nop
    lbu v0, 0x64(s1)
p6_damage_check_sprite_visibility:
    lbu t3, 0x68(s1)
    beqzl t3, p6_phase_restore_sprite_registers
    lw ra, 0x44(sp)
    lbu v0, 0x64(s1)
p6_damage_choose_port_scale:
    addiu at, r0, 0x4
    lwc1 f20, 0xc(s1)
    bne v0, at, p6_phase_prepare_damage_scale
    lui a0, 0x8013
    lui t4, 0x8013
    lui a1, 0x8013
    addiu t4, t4, -0x13d0
    lui at, 0x3f80
    addu a0, a0, v0
    addu a1, a1, v0
    mtc1 at, f24
    addu v1, v0, t4
    lbu a0, -0x13e0(a0)
    lbu a1, -0x13d8(a1)
    b p6_phase_update_number_offsets
    lbu a2, 0x0(v1)
p6_phase_prepare_damage_scale:
    lw t5, 0x0(s1)
    lui at, 0x3f80
    mtc1 at, f24
    mtc1 t5, f4
    lui at, 0x4396
    mtc1 at, f8
    cvt.s.w f6, f4
    mtc1 r0, f2
    lui t6, 0x8013
    addu t6, t6, v0
    div.s f10, f6, f8
    sub.s f0, f24, f10
    c.lt.s f0, f2
    nop
    bc1f p6_phase_read_damage_palette_offset
    nop
    mov.s f0, f2
p6_phase_read_damage_palette_offset:
    lbu t6, -0x13e0(t6)
    lui t9, 0x8013
    addu t9, t9, v0
    addiu t7, t6, -0x64
    mtc1 t7, f16
    lbu t9, -0x13d8(t9)
    lui t2, 0x8013
    cvt.s.w f18, f16
    addiu t2, t2, -0x13d0
    addu v1, v0, t2
    lbu t3, 0x0(v1)
    addiu t0, t9, -0x14
    mtc1 t0, f8
    mul.s f4, f18, f0
    addiu t4, t3, -0x14
    cvt.s.w f10, f8
    trunc.w.s f6, f4
    mtc1 t4, f4
    mul.s f16, f10, f0
    mfc1 a0, f6
    nop
    addiu a0, a0, 0x64
    cvt.s.w f6, f4
    andi a0, a0, 0xff
    trunc.w.s f18, f16
    mul.s f8, f6, f0
    mfc1 a1, f18
    nop
    addiu a1, a1, 0x14
    trunc.w.s f10, f8
    andi a1, a1, 0xff
    mfc1 a2, f10
    nop
    addiu a2, a2, 0x14
    andi a2, a2, 0xff
p6_phase_update_number_offsets:
    lw s0, 0x8(s0)
    jal DragonKingHUD.set_damage_number_offsets_
    lui s2, 0x8013
    lw v0, 0x54(s0)
    lui s3, 0x8013
    addiu s3, s3, 0xd40
    lbu t6, 0x10(v0)
    lw t0, 0x8(s3)
    lui at, 0x3f00
    sll t7, t6, 0x2
    addu t8, s2, t7
    lw t9, 0x0(t8)
    mtc1 at, f22
    or t4, s0, r0
    addu t1, t9, t0
    addiu t5, t1, 0x3c
p6_phase_copy_sprite_record_loop:
    lw t3, 0x0(t1)
    addiu t1, t1, 0xc
    addiu t4, t4, 0xc
    sw t3, 0x4(t4)
    lw t2, -0x8(t1)
    sw t2, 0x8(t4)
    lw t3, -0x4(t1)
    bne t1, t5, p6_phase_copy_sprite_record_loop
    sw t3, 0xc(t4)
    lw t3, 0x0(t1)
    sw t3, 0x10(t4)
    lw t2, 0x4(t1)
    sw t2, 0x14(t4)
    lh t6, 0x14(s0)
    lh t7, 0x16(s0)
    lwc1 f16, 0x0(v0)
    mtc1 t6, f18
    nop
    cvt.s.w f4, f18
    mul.s f6, f4, f22
    mtc1 t7, f4
    mul.s f8, f6, f20
    cvt.s.w f6, f4
    sub.s f10, f16, f8
    mul.s f16, f6, f22
    swc1 f10, 0x58(s0)
    lwc1 f18, 0x4(v0)
    swc1 f20, 0x18(s0)
    swc1 f20, 0x1c(s0)
    mul.s f8, f16, f20
    jal DragonKingHUD.set_damage_color_
    nop
    sb a2, 0x2a(s0)
    or a1, s0, r0
    or a0, s4, r0
    sub.s f10, f18, f8
    swc1 f10, 0x5c(s0)
    jal Global.native_entry.hud.damage_sprite_first_native_call
    sw v1, 0x4c(sp)
    lw v1, 0x4c(sp)
    lui t8, 0x8013
    addiu t8, t8, -0x13cc
    bne v1, t8, p6_phase_update_first_sprite
    or a0, s4, r0
    lw v1, 0x0(s4)
    lui t0, 0xfcff
    lui t5, 0xfffd
    addiu t9, v1, 0x8
    sw t9, 0x0(s4)
    ori t5, t5, 0xf2f9
    ori t0, t0, 0xffff
    sw t0, 0x0(v1)
    sw t5, 0x4(v1)
p6_phase_update_first_sprite:
    jal Global.native_entry.hud.damage_sprite_second_native_call
    or a1, s0, r0
    lw s0, 0x8(s0)
    beqz s0, p6_phase_finish_sprite_update
    nop
    lhu t1, 0x24(s0)
p6_phase_advance_sprite_loop:
    or a0, s4, r0
    or a1, s0, r0
    andi t4, t1, 0x4
    bnezl t4, p6_phase_advance_to_next_sprite
    lw s0, 0x8(s0)
    lw v0, 0x54(s0)
    lw t8, 0x8(s3)
    or t1, s0, r0
    lbu t2, 0x10(v0)
    sll t3, t2, 0x2
    addu t6, s2, t3
    lw t7, 0x0(t6)
    addu t9, t7, t8
    addiu t4, t9, 0x3c
p6_phase_copy_palette_record_loop:
    lw t5, 0x0(t9)
    addiu t9, t9, 0xc
    addiu t1, t1, 0xc
    sw t5, 0x4(t1)
    lw t0, -0x8(t9)
    sw t0, 0x8(t1)
    lw t5, -0x4(t9)
    bne t9, t4, p6_phase_copy_palette_record_loop
    sw t5, 0xc(t1)
    lw t5, 0x0(t9)
    c.eq.s f20, f24
    sw t5, 0x10(t1)
    lw t0, 0x4(t9)
    sw t0, 0x14(t1)
    lh t2, 0x14(s0)
    lh t3, 0x16(s0)
    lwc1 f4, 0x0(v0)
    mtc1 t2, f6
    lwc1 f10, 0x4(v0)
    cvt.s.w f16, f6
    mtc1 t3, f6
    mul.s f18, f16, f22
    cvt.s.w f16, f6
    mul.s f8, f18, f20
    nop
    mul.s f18, f16, f22
    sub.s f0, f4, f8
    mul.s f4, f18, f20
    bc1f p6_phase_store_sprite_x
    sub.s f2, f10, f4
    lbu t6, 0x65(s1)
    bnezl t6, p6_phase_store_sprite_y
    swc1 f0, 0x58(s0)
    trunc.w.s f8, f0
    trunc.w.s f18, f2
    mfc1 t8, f8
    mfc1 t9, f18
    mtc1 t8, f6
    mtc1 t9, f10
    cvt.s.w f16, f6
    cvt.s.w f4, f10
    swc1 f16, 0x58(s0)
    b p6_phase_store_sprite_scale
    swc1 f4, 0x5c(s0)
p6_phase_store_sprite_x:
    swc1 f0, 0x58(s0)
p6_phase_store_sprite_y:
    swc1 f2, 0x5c(s0)
p6_phase_store_sprite_scale:
    swc1 f20, 0x1c(s0)
    jal Global.native_entry.hud.damage_sprite_second_native_call
    swc1 f20, 0x18(s0)
    lw s0, 0x8(s0)
p6_phase_advance_to_next_sprite:
    bnezl s0, p6_phase_advance_sprite_loop
    lhu t1, 0x24(s0)
p6_phase_finish_sprite_update:
    jal Global.native_entry.hud.damage_sprite_finish_native_call
    nop
p6_sprite_restore_return_address:
    lw ra, 0x44(sp)
p6_phase_restore_sprite_registers:
    ldc1 f20, 0x18(sp)
    ldc1 f22, 0x20(sp)
    ldc1 f24, 0x28(sp)
    lw s0, 0x30(sp)
    lw s1, 0x34(sp)
    lw s2, 0x38(sp)
    lw s3, 0x3c(sp)
    lw s4, 0x40(sp)
    jr ra
    addiu sp, sp, 0x80
    nop
    nop
