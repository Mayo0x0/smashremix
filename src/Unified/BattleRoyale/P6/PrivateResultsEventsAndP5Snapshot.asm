    private_match_event_:
    lui k0, (((K76PrivateFighterHistory.legacy_hud_scratch_base + 4) + 0x8000) >> 16)
    sw ra, K76PrivateFighterHistory.legacy_hud_scratch_base + 4 & 0xFFFF(k0)
    jal Global.native_entry.fighter.main_proc_update_main
    nop
    lui k0, (((K76PrivateFighterHistory.legacy_hud_scratch_base) + 0x8000) >> 16)
    addiu k1, r0, 0x11
    sw k1, K76PrivateFighterHistory.legacy_hud_scratch_base & 0xFFFF(k0)
    lw ra, K76PrivateFighterHistory.legacy_hud_scratch_base + 4 & 0xFFFF(k0)
    fill 0xA0, 0 // retained padding / retired space
    p5_results_resource_header:
    // Native sprite descriptor; unknown format and flag fields retained.
    dw 0
    dh 15, 12
    float32 1.0, 1.0
    dw 0, 0x02201234, -1, 0
    dw 0, 1
    dh 1, 36, 12, 12
    db 3, 1, 0, 0
    dw p5_results_resource_bitmap, 0, 0
    p5_results_resource_bitmap:
    dh 15, 16
    dw 0, p5_results_resource_pixels
    dh 12, 0
    p5_results_resource_pixels:
    // Native 16-byte bitmap rows; editable pixel bytes including padding.
    db 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11
    db 246, 246, 55, 11, 40, 246, 246, 246, 106, 11, 11, 11, 11, 246, 246, 246
    db 24, 246, 11, 11, 11, 11, 11, 11, 11, 246, 11, 75, 246, 11, 11, 11
    db 246, 55, 11, 11, 11, 246, 246, 246, 246, 11, 11, 11, 11, 246, 11, 75
    db 11, 11, 11, 11, 11, 246, 24, 11, 11, 246, 246, 246, 106, 11, 11, 11
    db 11, 246, 11, 11, 24, 246, 11, 11, 11, 11, 5, 5, 11, 246, 11, 11
    db 11, 40, 246, 246, 246, 55, 11, 11, 11, 246, 11, 11, 11, 5, 0, 0
    db 11, 11, 11, 11, 0, 0, 5, 11, 5, 0, 0, 0, 11, 11, 11, 11
    db 0, 0, 0, 5, 11, 11, 11, 11, 11, 11, 11, 5, 0, 0, 0, 0
    db 5, 11, 11, 11, 0, 0, 0, 0, 0, 0, 0, 0, 11, 11, 5, 0
    db 0, 0, 0, 0, 0, 5, 11, 11, 11, 5, 0, 0, 0, 0, 0, 0
    db 0, 0, 5, 11, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    fill 0x60, 0
    results_presentation_:
    j PrivateStockheadResults.br_results_presentation_helper_1
    nop
    lui s5, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw s5, VersusModeState.br_mode_flag & 0xFFFF(s5)
    beqz s5, private_results_presentation_restore_registers
    nop
    lui a1, (p5_results_resource_header >> 16)
    ori a1, a1, (p5_results_resource_header & 0xFFFF)
    or a0, s6, r0
    jal Render.TEXTURE_INIT_
    nop
    or s0, v0, r0
    beqz s0, private_results_presentation_restore_registers
    nop
    lui t2, 0x437c
    sw t2, 0x58(s0)
    lui t2, 0x4244
    sw t2, 0x5c(s0)
    or a0, s0, r0
    jal Global.native_entry.results.presentation_native_call
    nop
    lui t8, ((p5_results_snapshot_state + 8) >> 16)
    ori t8, t8, ((p5_results_snapshot_state + 8) & 0xFFFF)
    lw t8, 0x0(t8)
    beqz t8, private_results_presentation_restore_registers
    nop
    lui t8, (p5_results_snapshot_state >> 16)
    ori t8, t8, (p5_results_snapshot_state & 0xFFFF)
    lw a1, 0x0(t8)
    beqz a1, private_results_presentation_restore_registers
    nop
    or a0, s6, r0
    jal Render.TEXTURE_INIT_
    nop
    or s1, v0, r0
    beqz s1, private_results_presentation_restore_registers
    nop
    lui t8, ((p5_results_snapshot_state + 4) >> 16)
    ori t8, t8, ((p5_results_snapshot_state + 4) & 0xFFFF)
    lw t8, 0x0(t8)
    sw t8, 0x30(s1)
    addiu t2, r0, 0x201
    sh t2, 0x24(s1)
    lui t2, 0x4372
    sw t2, 0x58(s1)
    lui t2, 0x4244
    sw t2, 0x5c(s1)
    fill 0x34, 0 // retained padding / retired space
    private_results_presentation_restore_registers:
    lw ra, 0x1c(sp)
    addiu sp, sp, 0x20
    lw ra, 0x5c(sp)
    ldc1 f20, 0x20(sp)
    j Global.native_entry.results.presentation_resume
    fill 0x7C, 0 // retained padding / retired space
    p5_snapshot_builder_:
    addiu sp, sp, -0x28
    sw t0, 0x0(sp)
    sw t1, 0x4(sp)
    sw t2, 0x8(sp)
    sw t3, 0xc(sp)
    sw t4, 0x10(sp)
    sw t5, 0x14(sp)
    sw t6, 0x18(sp)
    sw t7, 0x1c(sp)
    lui t0, (BR_MODE_FLAG >> 16)
    ori t0, t0, (BR_MODE_FLAG & 0xFFFF)
    lw t0, 0x0(t0)
    beqz t0, snapshot_restore_
    nop
    lui t1, (P5_FIGHTER_STRUCT >> 16)
    ori t1, t1, (P5_FIGHTER_STRUCT & 0xFFFF)
    lw t1, 0x0(t1)
    beqz t1, snapshot_restore_
    lui t2, ((K76PrivateMatchStorage.p5_active + 0x8000) >> 16)
    lw t2, K76PrivateMatchStorage.p5_active & 0xFFFF(t2)
    addiu t3, r0, 1
    bne t2, t3, snapshot_restore_
    nop
    lw t4, 0x9c8(t1)
    beqz t4, snapshot_restore_
    nop
    lw t4, 0x340(t4)
    beqz t4, snapshot_restore_
    nop
    lw t5, 0x0(t4)
    beqz t5, snapshot_restore_
    nop
    lw t6, 0x4(t4)
    beqz t6, snapshot_restore_
    nop
    j PrivateCostumePalette.palette_p5_snapshot_
    nop
    p5_snapshot_record_resume:
    addu t6, t6, t2
    lw t6, 0x0(t6)
    beqz t6, snapshot_restore_
    nop
    j p5_snapshot_copy_
    nop
    sw t5, 0x0(t7)
    sw t6, 0x4(t7)
    addiu t2, r0, 0x1
    sw t2, 0x8(t7)
    fill 0x14, 0 // retained padding / retired space
    snapshot_restore_:
    lw t0, 0x0(sp)
    lw t1, 0x4(sp)
    lw t2, 0x8(sp)
    lw t3, 0xc(sp)
    lw t4, 0x10(sp)
    lw t5, 0x14(sp)
    lw t6, 0x18(sp)
    lw t7, 0x1c(sp)
    addiu sp, sp, 0x28
    j PrivateStockheadResults.p6_stockhead_snapshot_builder
    nop
    nop
    native_results_gate_4_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    bnez t8, private_results_results_gate_four_return
    nop
    j Global.native_entry.results.fourth_gate_resume
    nop
    private_results_results_gate_four_return:
    jr ra
    nop // original delay slot
