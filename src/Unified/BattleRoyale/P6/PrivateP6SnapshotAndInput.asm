p6_snapshot_lookup_port_record:
    addu t6, t6, t2
    lw t6, 0x0(t6)
    beqz t6, p6_phase_restore_snapshot_registers
    nop
    j p6_phase_snapshot_check_match_state
    nop
    sw t5, 0x0(t7)
    sw t6, 0x4(t7)
    addiu t2, r0, 0x1
    sw t2, 0x8(t7)
    nop
    nop
    nop
    nop
    nop
p6_phase_restore_snapshot_registers:
    lw t0, 0x0(sp)
    lw t1, 0x4(sp)
    lw t2, 0x8(sp)
    lw t3, 0xc(sp)
    lw t4, 0x10(sp)
    lw t5, 0x14(sp)
    lw t6, 0x18(sp)
    lw t7, 0x1c(sp)
    addiu sp, sp, 0x28
    j PrivateDamageHUD.damage_runtime_resume_with_native_digit_count
    nop
    nop
p6_phase_snapshot_check_match_state:
    lhu t0, 0x28(t5)
    addiu t1, r0, 0x1
    bne t0, t1, p6_phase_snapshot_clear_validity
    nop
    lbu t0, 0x30(t5)
    addiu t1, r0, 0x2
    bne t0, t1, p6_phase_snapshot_clear_validity
    nop
    lbu t0, 0x31(t5)
    bnez t0, p6_phase_snapshot_clear_validity
    nop
    lhu t0, 0x4(t5)
    beqz t0, p6_phase_snapshot_clear_validity
    nop
    sltiu t1, t0, 0x11
    beqz t1, p6_phase_snapshot_clear_validity
    nop
    lhu t0, 0x2c(t5)
    beqz t0, p6_phase_snapshot_clear_validity
    nop
    sltiu t1, t0, 0x11
    beqz t1, p6_phase_snapshot_clear_validity
    nop
    lw t4, 0x34(t5)
    beqz t4, p6_phase_snapshot_clear_validity
    nop
    lw t0, 0x8(t4)
    beqz t0, p6_phase_snapshot_clear_validity
    nop
    lui t1, (PrivateStockheadResults.p6_snapshot_sprite >> 16)
    ori t1, t1, (PrivateStockheadResults.p6_snapshot_sprite & 0xFFFF)
    or t2, t5, r0
    addiu t3, r0, 0x11
p6_phase_snapshot_copy_sprite_loop:
    lw t7, 0x0(t2)
    sw t7, 0x0(t1)
    addiu t2, t2, 0x4
    addiu t1, t1, 0x4
    addiu t3, t3, -0x1
    bnez t3, p6_phase_snapshot_copy_sprite_loop
    nop
    lui t1, (PrivateStockheadResults.p6_snapshot_bitmap >> 16)
    ori t1, t1, (PrivateStockheadResults.p6_snapshot_bitmap & 0xFFFF)
    or t2, t4, r0
    addiu t3, r0, 0x4
p6_phase_snapshot_copy_bitmap_loop:
    lw t7, 0x0(t2)
    sw t7, 0x0(t1)
    addiu t2, t2, 0x4
    addiu t1, t1, 0x4
    addiu t3, t3, -0x1
    bnez t3, p6_phase_snapshot_copy_bitmap_loop
    nop
    lui t1, (PrivateStockheadResults.p6_snapshot_palette >> 16)
    ori t1, t1, (PrivateStockheadResults.p6_snapshot_palette & 0xFFFF)
    or t2, t6, r0
    addiu t3, r0, 0x8
p6_phase_snapshot_copy_palette_loop:
    lw t7, 0x0(t2)
    sw t7, 0x0(t1)
    addiu t2, t2, 0x4
    addiu t1, t1, 0x4
    addiu t3, t3, -0x1
    bnez t3, p6_phase_snapshot_copy_palette_loop
    nop
    lw t2, 0x8(t4)
    lui t1, (PrivateStockheadResults.p6_snapshot_pixels >> 16)
    ori t1, t1, (PrivateStockheadResults.p6_snapshot_pixels & 0xFFFF)
    addiu t3, r0, 0x20
p6_phase_snapshot_copy_pixels_loop:
    lw t7, 0x0(t2)
    sw t7, 0x0(t1)
    addiu t2, t2, 0x4
    addiu t1, t1, 0x4
    addiu t3, t3, -0x1
    bnez t3, p6_phase_snapshot_copy_pixels_loop
    nop
    lui t1, (PrivateStockheadResults.p6_snapshot_sprite >> 16)
    ori t1, t1, (PrivateStockheadResults.p6_snapshot_sprite & 0xFFFF)
    lui t7, 0x3f80
    sw t7, 0x8(t1)
    sw t7, 0xc(t1)
    lui t7, (PrivateStockheadResults.p6_snapshot_palette >> 16)
    ori t7, t7, (PrivateStockheadResults.p6_snapshot_palette & 0xFFFF)
    sw t7, 0x20(t1)
    lui t7, (PrivateStockheadResults.p6_snapshot_bitmap >> 16)
    ori t7, t7, (PrivateStockheadResults.p6_snapshot_bitmap & 0xFFFF)
    sw t7, 0x34(t1)
    lui t1, (PrivateStockheadResults.p6_snapshot_bitmap >> 16)
    ori t1, t1, (PrivateStockheadResults.p6_snapshot_bitmap & 0xFFFF)
    lui t7, (PrivateStockheadResults.p6_snapshot_pixels >> 16)
    ori t7, t7, (PrivateStockheadResults.p6_snapshot_pixels & 0xFFFF)
    sw t7, 0x8(t1)
    lui t1, (PrivateStockheadResults.p6_snapshot_state >> 16)
    ori t1, t1, (PrivateStockheadResults.p6_snapshot_state & 0xFFFF)
    lui t7, (PrivateStockheadResults.p6_snapshot_sprite >> 16)
    ori t7, t7, (PrivateStockheadResults.p6_snapshot_sprite & 0xFFFF)
    sw t7, 0x0(t1)
    lui t7, (PrivateStockheadResults.p6_snapshot_palette >> 16)
    ori t7, t7, (PrivateStockheadResults.p6_snapshot_palette & 0xFFFF)
    sw t7, 0x4(t1)
    addiu t7, r0, 0x1
    sw t7, 0x8(t1)
    j p6_phase_restore_snapshot_registers
    nop
p6_phase_snapshot_clear_validity:
    lui t1, (PrivateStockheadResults.p6_snapshot_state >> 16)
    ori t1, t1, (PrivateStockheadResults.p6_snapshot_state & 0xFFFF)
    sw r0, 0x0(t1)
    sw r0, 0x4(t1)
    sw r0, 0x8(t1)
    j p6_phase_restore_snapshot_registers
    nop
p6_tech_check_mode_and_roll:
    beqz at, p6_phase_tech_resume_roll
    nop
    lui t3, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t3, VersusModeState.br_mode_flag & 0xFFFF(t3)
    beqz t3, p6_phase_tech_native_path
    nop
    lw t3, 0x18(sp)
    beqz t3, p6_phase_tech_native_path
    nop
    lui t2, ((K76PrivateMatchStorage.p5_fighter_struct + 0x8000) >> 16)
    lw t2, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t2)
    beq t3, t2, p6_phase_shield_check_p5_active
    nop
p6_phase_tech_check_p6_fighter:
    lui t2, ((K76PrivateP6State.fighter + 0x8000) >> 16)
    lw t2, K76PrivateP6State.fighter & 0xFFFF(t2)
    bne t3, t2, p6_phase_tech_native_path
    nop
    lui t2, ((K76PrivateP6State.fighter_ready + 0x8000) >> 16)
    lw t2, K76PrivateP6State.fighter_ready & 0xFFFF(t2)
    addiu t2, t2, -0x1
    bnez t2, p6_phase_tech_native_path
    nop
p6_phase_tech_check_cpu:
    lbu t3, 0x13(t3)
    beqz t3, p6_phase_tech_native_path
    ori t2, r0, 0x1
    j AI.random_teching_._cpu_check
    nop
p6_phase_tech_resume_roll:
    j AI.random_teching_.tech_resume_native_port_scan
    nop
p6_phase_tech_native_path:
    j AI.random_teching_._original
    nop
p6_shield_check_mode_and_owner:
    lui at, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw at, VersusModeState.br_mode_flag & 0xFFFF(at)
    beqz at, p6_phase_shield_check_private_port
    nop
    lui at, ((K76PrivateMatchStorage.p5_fighter_struct + 0x8000) >> 16)
    lw at, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(at)
    beq s5, at, p6_phase_shield_check_p5_fighter
    nop
p6_phase_shield_check_p6_fighter:
    lui at, ((K76PrivateP6State.fighter + 0x8000) >> 16)
    lw at, K76PrivateP6State.fighter & 0xFFFF(at)
    bne s5, at, p6_phase_shield_check_private_port
    nop
    lui at, ((K76PrivateP6State.fighter_ready + 0x8000) >> 16)
    lw at, K76PrivateP6State.fighter_ready & 0xFFFF(at)
    addiu at, at, -0x1
    beqz at, p6_phase_shield_native_mask
    nop
p6_phase_shield_check_private_port:
    lb t8, 0xd(s5)
    addiu at, t8, -0x4
    sltiu at, at, 0x2
    bnez at, p6_phase_shield_native_mask
    sll t8, t8, 0x2
    j CharacterSelectDebugMenu.DpadControl.set_shield_mask_.dpad_read_port_setting
    nop
p6_phase_shield_native_mask:
    j CharacterSelectDebugMenu.DpadControl.set_shield_mask_._end
    ori t3, r0, 0x2000
    nop
p6_phase_shield_check_p5_active:
    lui t2, ((K76PrivateMatchStorage.p5_active + 0x8000) >> 16)
    lw t2, K76PrivateMatchStorage.p5_active & 0xFFFF(t2)
    addiu t2, t2, -0x1
    beqz t2, p6_phase_tech_check_cpu
    nop
    j p6_phase_tech_check_p6_fighter
    nop
p6_phase_shield_check_p5_fighter:
    lui at, ((K76PrivateMatchStorage.p5_active + 0x8000) >> 16)
    lw at, K76PrivateMatchStorage.p5_active & 0xFFFF(at)
    addiu at, at, -0x1
    beqz at, p6_phase_shield_native_mask
    nop
    j p6_phase_shield_check_p6_fighter
    nop
