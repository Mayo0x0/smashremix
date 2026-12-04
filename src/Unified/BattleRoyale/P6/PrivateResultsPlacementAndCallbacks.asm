    results_draw_extra_players_:
    lui t8, (BR_MODE_FLAG >> 16)
    ori t8, t8, (BR_MODE_FLAG & 0xFFFF)
    lw t8, 0x0(t8)
    beqz t8, private_results_draw_extra_restore_registers
    nop
    addiu a0, r0, 0x4
    jal results_placement_lookup_
    nop
    sw v0, 0x30(sp)
    addu a0, s3, r0
    addu a1, r0, r0
    addu a2, v0, r0
    addiu a3, r0, 0x4
    jal Global.native_entry.results.create_placement_sprite
    nop
    addu s2, v0, r0
    beqz s2, private_results_draw_p5_row
    lui t8, 0x3f33
    ori t8, t8, 0x3333
    sw t8, 0x18(s2)
    sw t8, 0x1c(s2)
    private_results_draw_p5_row:
    addu a0, s2, r0
    addiu a1, r0, 0x4
    lw a2, 0x30(sp)
    mfc1 a3, f20
    jal results_position_sprite_
    nop
    addiu a0, r0, 0x5
    jal results_placement_lookup_
    nop
    sw v0, 0x30(sp)
    addu a0, s3, r0
    addu a1, r0, r0
    addu a2, v0, r0
    addiu a3, r0, 0x4
    jal Global.native_entry.results.create_placement_sprite
    nop
    addu s2, v0, r0
    beqz s2, private_results_draw_p6_row
    lui t8, 0x3f33
    ori t8, t8, 0x3333
    sw t8, 0x18(s2)
    sw t8, 0x1c(s2)
    private_results_draw_p6_row:
    addu a0, s2, r0
    addiu a1, r0, 0x5
    lw a2, 0x30(sp)
    mfc1 a3, f20
    jal results_position_sprite_
    nop
    private_results_draw_extra_restore_registers:
    lw ra, 0x54(sp)
    ldc1 f20, 0x38(sp)
    lw s0, 0x40(sp)
    lw s1, 0x44(sp)
    lw s2, 0x48(sp)
    lw s3, 0x4c(sp)
    lw s4, 0x50(sp)
    jr ra
    addiu sp, sp, 0x58
    results_position_sprite_:
    addiu sp, sp, -0x20
    sw ra, 0x1c(sp)
    sw a0, 0x18(sp)
    sw a1, 0x14(sp)
    sw a2, 0x10(sp)
    jal Global.native_entry.results.position_sprite_native_call
    nop
    lui t8, (BR_MODE_FLAG >> 16)
    ori t8, t8, (BR_MODE_FLAG & 0xFFFF)
    lw t8, 0x0(t8)
    beqz t8, private_results_sprite_position_return
    nop
    lw t8, 0x14(sp)
    sltiu t9, t8, 0x6
    beqz t9, private_results_sprite_position_return
    nop
    sll t8, t8, 0x2
    lui t9, (results_sprite_positions >> 16)
    ori t9, t9, (results_sprite_positions & 0xFFFF)
    addu t9, t9, t8
    lwc1 f0, 0x0(t9)
    lw t8, 0x18(sp)
    lw t9, 0x10(sp)
    addiu t9, t9, -0x1
    bnez t9, private_results_sprite_store_horizontal
    nop
    lw t9, 0x54(t8)
    beqz t9, private_results_sprite_store_horizontal
    nop
    lui t9, 0x4120
    mtc1 t9, f2
    sub.s f0, f0, f2
    private_results_sprite_store_horizontal:
    swc1 f0, 0x58(t8)
    private_results_sprite_position_return:
    lw ra, 0x1c(sp)
    addiu sp, sp, 0x20
    jr ra
    nop
    nop
    private_table_bounds_:
    sltiu at, t4, 0x4
    beqz at, private_results_table_index_out_of_bounds
    ori t3, t3, (CharacterSelectDebugMenu.Damage.state_table & 0xFFFF)
    j CharacterSelectDebugMenu.Damage.char_init_.initial_damage_read_port_setting
    nop
    private_results_table_index_out_of_bounds:
    or t7, r0, r0
    j CharacterSelectDebugMenu.Damage.char_init_._end
    nop
    j CharacterSelectDebugMenu.Damage.char_init_._end
    nop
    results_placement_lookup_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    beqz t8, private_results_placement_native_fallback
    nop
    lui t8, ((K76PrivateFighterHistory.legacy_fighter_record_next_word) >> 16)
    ori t8, t8, ((K76PrivateFighterHistory.legacy_fighter_record_next_word) & 0xFFFF)
    lw t9, 0x0(t8)
    beqz t9, private_results_placement_native_fallback
    nop
    sll t8, a0, 0x2
    srlv v0, t9, t8
    andi v0, v0, 0xf
    addiu t8, r0, 0xf
    bne v0, t8, private_results_placement_convert_to_one_based
    nop
    addiu v0, r0, 0x1
    jr ra
    nop
    private_results_placement_convert_to_one_based:
    addiu v0, v0, 0x1
    jr ra
    nop
    private_results_placement_native_fallback:
    sltiu t8, a0, 0x4
    bnez t8, private_results_placement_native_lookup
    addiu v0, r0, 0x1
    jr ra
    nop
    private_results_placement_native_lookup:
    j K76ResidualRoutines.result_place_override_
    nop
    results_position_callback_:
    addiu sp, sp, -0x20
    sw ra, 0x1c(sp)
    sw a0, 0x18(sp)
    sw a1, 0x14(sp)
    jal Global.native_entry.results.position_sprite_native_call
    nop
    lui t8, (BR_MODE_FLAG >> 16)
    ori t8, t8, (BR_MODE_FLAG & 0xFFFF)
    lw t8, 0x0(t8)
    beqz t8, private_results_position_callback_return
    nop
    lw t8, 0x14(sp)
    sltiu t9, t8, 0x6
    beqz t9, private_results_position_callback_return
    nop
    sll t8, t8, 0x2
    lui t9, (results_sprite_positions >> 16)
    ori t9, t9, (results_sprite_positions & 0xFFFF)
    addu t9, t9, t8
    lwc1 f0, 0x0(t9)
    lw t8, 0x18(sp)
    swc1 f0, 0x58(t8)
    private_results_position_callback_return:
    lw ra, 0x1c(sp)
    jr ra
    addiu sp, sp, 0x20
    nop
    private_port_native_guard_:
    lbu t0, 0xd(a1)
    sltiu t1, t0, 0x4
    beqz t1, private_results_native_port_add_offset
    nop
    j AI.level_ten.cpu_di_
    nop
    private_results_native_port_add_offset:
    addu at, at, t6
    jr ra
    native_match_gate_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    bnez t8, private_results_match_gate_return
    nop
    j VsStats.setup_
    nop
    private_results_match_gate_return:
    jr ra
    nop
    native_results_gate_1_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    bnez t8, private_results_results_gate_one_return
    nop
    j Global.native_entry.results.first_gate_resume
    nop
    private_results_results_gate_one_return:
    jr ra
    nop
    native_results_gate_2_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    bnez t8, private_results_results_gate_two_return
    nop
    j Global.native_entry.results.second_gate_resume
    nop
    private_results_results_gate_two_return:
    jr ra
    nop
    native_results_gate_3_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    bnez t8, private_results_results_gate_three_return
    nop
    j Global.native_entry.results.third_gate_resume
    nop
    private_results_results_gate_three_return:
    jr ra
    nop
    results_object_callback_:
    addiu sp, sp, -0x18
    sw ra, 0x14(sp)
    sw a0, 0x10(sp)
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    bnez t8, private_results_object_callback_native_path
    nop
    lw ra, 0x14(sp)
    lw a0, 0x10(sp)
    addiu sp, sp, 0x18
    j Global.native_entry.results.object_callback_resume
    nop
    private_results_object_callback_native_path:
    jal Global.native_entry.results.object_callback_resume
    nop
    lw a0, 0x10(sp)
    lui t0, 0x8014
    addiu t0, t0, -0x6420
    sll t1, a0, 0x2
    addu t0, t0, t1
    lw t0, 0x0(t0)
    beqz t0, private_results_object_callback_return
    nop
    addiu t1, r0, 0x1
    sw t1, 0x7c(t0)
    private_results_object_callback_return:
    lw ra, 0x14(sp)
    addiu sp, sp, 0x18
    jr ra
    nop
    results_title_selection_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    beqz t8, private_results_title_native_path
    nop
    addiu a0, r0, 0x51
    private_results_title_native_path:
    j Global.native_entry.results.create_ko_row
    fill 0x18, 0 // retained padding / retired space
