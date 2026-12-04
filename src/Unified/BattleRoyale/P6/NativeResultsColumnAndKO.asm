    constant BR_MODE_FLAG(VersusModeState.br_mode_flag)
    constant P5_FIGHTER_STRUCT(K76PrivateMatchStorage.p5_fighter_struct)
    private_results_resident_start:
    results_column_position_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    beqz t8, private_results_column_native_path
    nop
    sltiu t8, a0, 0x6
    beqz t8, private_results_column_native_path
    nop
    lui t9, (results_column_positions >> 16)
    ori t9, t9, (results_column_positions & 0xFFFF)
    sll t8, a0, 0x2
    addu t9, t9, t8
    lwc1 f0, 0x0(t9)
    jr ra
    nop
    private_results_column_native_path:
    addiu sp, sp, -0x48
    lui t7, 0x8014
    j Global.native_entry.results.column_position_resume
    fill 0x3C, 0 // retained padding / retired space
    results_column_positions:
    float32 75.0, 107.0, 139.0, 171.0, 203.0, 235.0
    fill 8, 0
    results_sprite_positions:
    float32 98.0, 130.0, 162.0, 194.0, 226.0, 258.0
    fill 8, 0
    results_ko_count_lookup_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    beqz t8, private_results_ko_count_native_path
    nop
    lui t8, (private_results_match_state >> 16)
    ori t8, t8, (private_results_match_state & 0xFFFF)
    addu t8, t8, a0
    lbu v0, 0x0(t8)
    jr ra
    nop
    private_results_ko_count_native_path:
    j VsRemixMenu.add_row_to_results_._draw_goals
    fill 0x14, 0 // retained padding / retired space
