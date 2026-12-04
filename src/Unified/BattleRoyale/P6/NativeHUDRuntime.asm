scope PrivateDamageHUD {
    damage_runtime_check_render_screen:
    lui t6, ((Global.current_screen) >> 16)
    ori t6, t6, (Global.current_screen & 0xFFFF)
    lbu t6, 0x0(t6)
    addiu at, r0, 0x16
    bne t6, at, damage_runtime_check_singleplayer_mode

    nop // original zero instruction
    lui t6, ((Global.vs.game_mode) >> 16)
    ori t6, t6, (Global.vs.game_mode & 0xFFFF)
    lbu t6, 0x0(t6)
    addiu at, r0, 0x5
    bne t6, at, damage_runtime_resume_native_conversion
    addiu at, r0, 0xc
    lui t6, (Stamina.TOTAL_HP >> 16)
    ori t6, t6, (Stamina.TOTAL_HP & 0xFFFF)
    lw t6, 0x0(t6)
    addiu t6, t6, 0x1
    j damage_hud_subtract_digit_count
    or a0, a2, r0
    damage_runtime_check_singleplayer_mode:
    lui t6, (SinglePlayerModes.singleplayer_mode_flag >> 16)
    ori t6, t6, (SinglePlayerModes.singleplayer_mode_flag & 0xFFFF)
    lw t6, 0x0(t6)
    addiu at, r0, 0x4
    bnel t6, at, damage_runtime_resume_native_conversion
    addiu at, r0, 0xc
    lbu t6, 0x24(a1)
    bnezl t6, damage_runtime_resume_native_conversion
    addiu at, r0, 0x35
    addiu at, r0, 0xc
    damage_runtime_resume_native_conversion:
    j damage_hud_damage_render_mode_check
    or a1, s0, r0
    damage_runtime_check_commit_screen:
    lui t0, ((Global.current_screen) >> 16)
    ori t0, t0, (Global.current_screen & 0xFFFF)
    lbu t0, 0x0(t0)
    addiu s0, r0, 0x16
    bne t0, s0, damage_runtime_commit_displayed_damage

    nop // original zero instruction
    lui t0, ((Global.vs.game_mode) >> 16)
    ori t0, t0, (Global.vs.game_mode & 0xFFFF)
    lbu t0, 0x0(t0)
    addiu s0, r0, 0x5
    bne t0, s0, damage_runtime_commit_displayed_damage

    nop // original zero instruction
    lui t0, (Stamina.TOTAL_HP >> 16)
    ori t0, t0, (Stamina.TOTAL_HP & 0xFFFF)
    lw t0, 0x0(t0)
    addiu t0, t0, 0x1
    mtc1 t0, f8
    cvt.s.w f8, f8
    mtc1 t4, f10
    cvt.s.w f10, f10
    div.s f8, f10, f8
    lui t0, 0x4396
    mtc1 t0, f10
    mul.s f10, f8, f10
    cvt.w.s f10, f10
    mfc1 t4, f10
    damage_runtime_commit_displayed_damage:
    j damage_hud_store_hud_timers
    sw t4, 0x0(t1)
    damage_runtime_check_scale_screen:
    lui at, ((Global.current_screen) >> 16)
    ori at, at, (Global.current_screen & 0xFFFF)
    lbu at, 0x0(at)
    bnel at, t6, damage_runtime_resume_native_delta_scale
    lw t6, 0x0(t1)
    lui at, ((Global.vs.game_mode) >> 16)
    ori at, at, (Global.vs.game_mode & 0xFFFF)
    lbu at, 0x0(at)
    addiu t6, r0, 0x5
    bnel at, t6, damage_runtime_resume_native_delta_scale
    lw t6, 0x0(t1)
    lui v0, (Stamina.TOTAL_HP >> 16)
    ori v0, v0, (Stamina.TOTAL_HP & 0xFFFF)
    lw v0, 0x0(v0)
    addiu v0, v0, 0x1
    slti at, v0, 0x12d
    bnez at, damage_runtime_resume_native_delta_scale
    lw t6, 0x0(t1)
    lui at, 0x4396
    mtc1 v0, f14
    cvt.s.w f14, f14
    mtc1 at, f16
    div.s f14, f14, f16
    mtc1 t6, f16
    cvt.s.w f16, f16
    mul.s f14, f16, f14
    cvt.w.s f14, f14
    mfc1 t6, f14
    addiu t6, t6, 0x2
    damage_runtime_resume_native_delta_scale:
    j damage_hud_compare_current_damage
    lwc1 f14, 0xc(t1)

    OS.align(32) // preserve verified original alignment
    damage_runtime_dispatch_p6_status:
    j damage_runtime_check_live_p6_fighter

    nop // original zero instruction
    nop // original zero instruction
    damage_runtime_lookup_fighter_status:
    lw s0, 0x84(s0)
    beqz s0, damage_runtime_missing_status_fallback

    nop // original zero instruction
    lw s0, 0x844(s0)
    beqz s0, damage_runtime_missing_status_fallback

    nop // original zero instruction
    lw s0, 0x84(s0)
    lw t6, 0x8(s0)
    ori at, r0, 0x47
    bne t6, at, damage_runtime_missing_status_fallback
    lw t6, 0x24(s0)
    ori at, r0, 0xf2
    beq t6, at, damage_runtime_check_status_field
    ori at, r0, 0xf0
    bne t6, at, damage_runtime_missing_status_fallback

    nop // original zero instruction
    damage_runtime_check_status_field:
    lw t6, 0x17c(s0)
    bnez t6, damage_runtime_resume_damage_render

    nop // original zero instruction
    damage_runtime_missing_status_fallback:
    beqz t3, damage_runtime_resume_damage_render

    nop // original zero instruction
    j damage_hud_save_custom_digit_count
    addiu s0, sp, 0x3c
    damage_runtime_resume_damage_render:
    j damage_runtime_resume_with_native_digit_count
    addiu s0, sp, 0x3c

    OS.align(32) // preserve verified original alignment
    damage_runtime_check_singleplayer_digit_mode:
    lui t6, (SinglePlayerModes.singleplayer_mode_flag >> 16)
    ori t6, t6, (SinglePlayerModes.singleplayer_mode_flag & 0xFFFF)
    lw t6, 0x0(t6)
    addiu a0, r0, 0x4
    bnel t6, a0, damage_runtime_resume_digit_clamp
    addiu t6, r0, 0x12c
    lui t6, 0x800a
    ori t6, t6, 0x493a
    lbu t6, 0x0(t6)
    slti a0, t6, 0x2
    bnezl a0, damage_runtime_resume_digit_clamp
    addiu t6, r0, 0xc8
    slti a0, t6, 0x4
    bnezl a0, damage_runtime_resume_digit_clamp
    addiu t6, r0, 0xfa
    addiu t6, r0, 0x12c
    damage_runtime_resume_digit_clamp:
    j damage_hud_clamp_digit_count
    subu a0, t6, a2

    nop // original zero instruction
    nop // original zero instruction
    damage_runtime_check_br_timer_commit:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    beqz t8, damage_runtime_resume_timer_commit

    nop // original zero instruction
    lui t8, 0x3f00
    sw t8, 0xc(t1)
    j damage_runtime_check_commit_screen

    nop // original zero instruction
    damage_runtime_resume_timer_commit:
    j damage_runtime_check_commit_screen
    swc1 f14, 0xc(t1)

    fill 0x48, 0 // existing zero padding between recovered blocks
    damage_runtime_query_p6_damage_source:
    jal damage_hud_p6_damage_source_lookup

    nop // original zero instruction
    or a1, v0, r0
    or t4, r0, r0
    beqz v0, damage_runtime_resume_port_stride

    nop // original zero instruction
    lui t0, (((K76PrivateP6State.fighter) + 0x8000) >> 16)
    lw t1, K76PrivateP6State.fighter & 0xFFFF(t0)
    beqz t1, damage_runtime_resume_port_stride

    nop // original zero instruction
    lw t4, 0x2c(t1)
    damage_runtime_resume_port_stride:
    j damage_hud_compute_port_stride

    nop // original zero instruction
    p6_result_lookup_live_damage:
    jal damage_hud_p6_damage_source_lookup

    nop // original zero instruction
    beqz v0, p6_result_status_fallback
    or t8, v0, r0
    j PrivateP6HudLifecycle.p6_result_dispatch_live_status

    nop // original zero instruction
    p6_result_status_fallback:
    j PrivateP6HudLifecycle.p6_render_restore_return_address

    nop // original zero instruction
    p6_match_lookup_live_damage:
    jal damage_hud_p6_damage_source_lookup

    nop // original zero instruction
    beqz v0, p6_match_status_fallback
    or t1, v0, r0
    j PrivateP6HudLifecycle.p6_match_dispatch_live_status

    nop // original zero instruction
    p6_match_status_fallback:
    j PrivateP6HudLifecycle.p6_sprite_restore_return_address

    nop // original zero instruction
    damage_runtime_check_live_p6_fighter:
    lui s0, ((K76PrivateP6State.fighter + 0x8000) >> 16)
    lw s0, K76PrivateP6State.fighter & 0xFFFF(s0)
    beqz s0, damage_runtime_missing_p6_fighter

    nop // original zero instruction
    lw s0, 0x4(s0)
    beqz s0, damage_runtime_missing_p6_fighter

    nop // original zero instruction
    j damage_runtime_lookup_fighter_status

    nop // original zero instruction
    damage_runtime_missing_p6_fighter:
    j damage_runtime_missing_status_fallback

    nop // original zero instruction
    damage_runtime_resume_with_native_digit_count:
    sw v1, 0x54(sp)
    j damage_hud_dispatch_private_fighter

    nop // original zero instruction
    nop // original zero instruction
    p6_live_fighter_status_:
    lui at, (((K76PrivateP6State.fighter) + 0x8000) >> 16)
    lw t9, K76PrivateP6State.fighter & 0xFFFF(at)
    beqz t9, damage_runtime_return_missing_live_status
    lw at, K76PrivateP6State.fighter_ready & 0xFFFF(at)
    addiu at, at, -1
    bnez at, damage_runtime_return_missing_live_status
    nop
    andi at, t9, 0x3
    bnez at, damage_runtime_return_missing_live_status
    nop
    lui at, 0x8000
    sltu at, t9, at
    bnez at, damage_runtime_return_missing_live_status
    nop
    lui at, 0x807f
    ori at, at, 0xfe00
    sltu at, at, t9
    bnez at, damage_runtime_return_missing_live_status
    nop
    nop
    nop
    nop
    nop
    lb t9, 0x14(t9)
    j PrivateP6HudLifecycle.p6_result_check_status_sentinel
    nop
    damage_runtime_return_missing_live_status:
    addiu t9, r0, -0x1
    j PrivateP6HudLifecycle.p6_result_check_status_sentinel
    nop

    fill 0x2C, 0 // existing zero padding between recovered blocks
    p6_live_status_check_:
    lui at, (((K76PrivateP6State.fighter) + 0x8000) >> 16)
    lw t2, K76PrivateP6State.fighter & 0xFFFF(at)
    beqz t2, damage_runtime_return_invalid_status
    lw at, K76PrivateP6State.fighter_ready & 0xFFFF(at)
    addiu at, at, -1
    bnez at, damage_runtime_return_invalid_status
    nop
    andi at, t2, 0x3
    bnez at, damage_runtime_return_invalid_status
    nop
    lui at, 0x8000
    sltu at, t2, at
    bnez at, damage_runtime_return_invalid_status
    nop
    lui at, 0x807f
    ori at, at, 0xfe00
    sltu at, at, t2
    bnez at, damage_runtime_return_invalid_status
    nop
    nop
    nop
    nop
    nop
    lb t2, 0x14(t2)
    bltz t2, damage_runtime_return_negative_status
    nop
    lbu v0, 0x64(s1)
    j PrivateP6HudLifecycle.p6_damage_choose_port_scale
    nop
    damage_runtime_return_negative_status:
    j PrivateP6HudLifecycle.p6_damage_check_sprite_visibility
    nop
    damage_runtime_return_invalid_status:
    addiu t2, r0, -0x1
    j PrivateP6HudLifecycle.p6_damage_check_sprite_visibility
    nop


}
