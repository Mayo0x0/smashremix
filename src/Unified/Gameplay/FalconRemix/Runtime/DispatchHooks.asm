// K76 existing character dispatch entries; indexed through the native table schema.
Character.table_patch_start(air_usp, 7, 4)
dw K76FalconAerialUSP.dispatch_
OS.patch_end()
Character.table_patch_start(ground_nsp, 7, 4)
dw K76FalconRemix.select_extended_entry_
OS.patch_end()
Character.table_patch_start(gfx_routine_end, 7, 4)
dw K76FalconRemix.punch_action_cleanup_
OS.patch_end()
Character.table_patch_start(ai_behaviour, 7, 4)
dw K76HistoricalAIAttackTables.ground_attacks
OS.patch_end()
Character.table_patch_start(cpu_attack_weight, 7, 4)
dw K76ResidualRoutines.falcon_attack_weight_entry_
OS.patch_end()
Character.table_patch_start(cpu_attack_weight, 40, 4)
dw K76ResidualRoutines.falcon_attack_weight_entry_
OS.patch_end()
pushvar origin, base
origin Character.ACTION_ARRAY_TABLE_ORIGIN + 7 * 4
dw K76FalconRemix.remix_action_table
pullvar base, origin

// Existing native engine table entries.
OS.patch_start(0x9D618, 0x80121E18)
    dw K76FalconRemix.KickData.action_cb
OS.patch_end()
OS.patch_start(0x9D624, 0x80121E24)
    dw K76FalconRemix.KickData.action_cc
OS.patch_end()
OS.patch_start(0x9D6FC, 0x80121EFC)
    dw K76FalconRemix.remix_parameter_table
OS.patch_end()
OS.patch_start(0x9D704, 0x80121F04)
    dw 0xDC // K76 native action count
OS.patch_end()

// Existing K76 engine hook: falcon_dive_entry_
OS.patch_start(0x000DACF8, 0x801602B8)
    j K76ResidualRoutines.falcon_dive_entry_
    nop
OS.patch_end()

// Existing K76 engine hook: falcon_dive_restore_callbacks_
OS.patch_start(0x000DAD34, 0x801602F4)
    j K76ResidualRoutines.falcon_dive_restore_callbacks_
    nop
OS.patch_end()
