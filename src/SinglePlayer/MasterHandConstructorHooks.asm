// Existing K76 native engine hook: K76BossResidentFloor.boss_1p_action_dispatch.
OS.patch_start(0x0008E120, 0x80112920)
    jal K76BossResidentFloor.boss_1p_action_dispatch
OS.patch_end()

// Existing K76 native engine hook: K76BossResidentFloor.boss_1p_constructor_entry.
OS.patch_start(0x000D3674, 0x80158C34)
    j K76BossResidentFloor.boss_1p_constructor_entry
    nop
OS.patch_end()

