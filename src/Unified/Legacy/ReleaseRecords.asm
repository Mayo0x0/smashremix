// K76 release metadata: preserve the archived cartridge name without
// modifying the upstream header writer in main.asm.
pushvar origin, base
origin 0x20
db "SMASH REMIX O12 FG"
fill 0x34 - origin(), 0x20
pullvar base, origin

// Existing K76 diagnostic metadata in the reserved ROM tail, not executable code.
// The four record slots preserve the archived format and original byte layout.
// No runtime consumer is inferred for these records.
pushvar origin, base
origin 0x03E7FC80
base origin()
constant release_record_bank_origin(origin())
scope K76FalconReleaseRecord {
    db "CFGF"
    dw K76FalconRemix.punch_ground_entry_callback_, K76FalconRemix.punch_air_entry_callback_
    dw ChargeSmashAttacks.charged_smash_fighter_array
    dw 20, 80, 100
    dw Toggles.entry_charge_falcon_punch + 4
    dw K76FalconRemix.remix_action_table_rom + (0xE4 - 0xDC) * 0x14 + 4, K76FalconRemix.punch_ground_entry_callback_
    dw K76FalconRemix.remix_action_table_rom + (0xE5 - 0xDC) * 0x14 + 4, K76FalconRemix.punch_air_entry_callback_
    dw 8, 12
    dw K76FalconRemix.contact_state_0, K76FalconRemix.contact_state_1, K76FalconRemix.announcement_state
    dw 0x80101F84, 0x800FD4F8, 0x80009A84
    dw K76FalconRemix.contact_state_2, K76FalconRemix.contact_state_4
    dw Character.gfx_routine_end.TABLE_ORIGIN + 7 * 4
    dw K76FalconRemix.punch_action_cleanup_, K76FalconRemix.clear_punch_private_words_
    dw K76FalconRemix.contact_state_3
}
fill 0xC0 - (origin() - release_record_bank_origin), 0
scope K76FalconDiveReleaseRecord {
    db "CFE2"
    dw K76FalconRemix.dive_velocity_scale_, K76FalconRemix.dive_native_start_
    dw K76FalconRemix.dive_velocity_restore_, K76FalconRemix.dive_native_end_
    dw 0x8015FDB4, 0x8015FFC0
    float32 1.3, 24.0
    dw 0x000DA7F4, 0x000DAA00
}
fill 0x140 - (origin() - release_record_bank_origin), 0
scope K76MasterHandSceneReleaseRecord {
    db "MH81"
    dw K76ResidualRoutines.boss_scene_gate_, 0x80159CA4, 0x800DE324
    dw 0xEC, 0xF0
    float32 3000.0, 100000.0
}
fill 0x180 - (origin() - release_record_bank_origin), 0
scope K76MasterHandProgressionReleaseRecord {
    db "MH83"
    dw SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x38, SinglePlayerModes.one_player_boss_return + 8
    dw DKInitialStockBridge.call_ + 0x30, DKInitialStockBridge.call_ + 0x44, DKInitialStockBridge.call_ + 0x58
    dw SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x28, SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x2C, SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x30, SinglePlayerModes.one_player_boss_and_match_continuations_ + 0x34
    dw 0x800DE6B0, 0x80159E20, 0x80159DD4
    float32 -400.0
    dw 14, 4, 0xEC, 0xF0
}
pullvar base, origin
