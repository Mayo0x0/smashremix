scope K76FalconPrivateStorage {
    fill 0x2C, 0
    // Charged Punch bank: eight word-indexed port arrays. This is NOT the
    // extended-action ownership bank in FalconFighterRecords.asm.
    // Last reservation includes the historical extra tail; keep its full size.
    punch_damage_bonus_applied:
    fill 0x14, 0
    punch_charge_phase:
    fill 0x14, 0
    punch_cpu_charge_limit:
    fill 0x14, 0
    punch_release_charge_count:
    fill 0x14, 0
    punch_transition_countdown:
    fill 0x14, 0
    punch_initialized:
    fill 0x14, 0
    punch_air_entry_pending:
    fill 0x14, 0
    punch_transition_result:
    fill 0x34, 0
}
