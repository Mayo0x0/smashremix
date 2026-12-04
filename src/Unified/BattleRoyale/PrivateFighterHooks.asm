// Private fighter native engine hook installation.
// Existing K76 native engine hook: K76PrivateFighterHistory.private_stock_write_guards_.
OS.patch_start(0x00053244, 0x800D7A44)
    j K76PrivateFighterHistory.private_stock_write_guards_
    addu t6, t3, t5
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.private_stock_byte_write_guard_.
OS.patch_start(0x00053840, 0x800D8040)
    j K76PrivateFighterHistory.private_stock_byte_write_guard_
    addu t8, t5, t7
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.private_input_and_native_slot_guards_.
OS.patch_start(0x0005D200, 0x800E1A00)
    j K76PrivateFighterHistory.private_input_and_native_slot_guards_
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.native_port_guard_return_.
OS.patch_start(0x00063880, 0x800E8080)
    jal K76PrivateFighterHistory.native_port_guard_return_
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.private_status_flag_write_guard_.
OS.patch_start(0x0006E350, 0x800F2B50)
    j K76PrivateFighterHistory.private_status_flag_write_guard_
    ori t5, t4, 4
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.p5_p6_hud_callback_lookup_.
OS.patch_start(0x0008C5FC, 0x80110DFC)
    jal K76PrivateFighterHistory.p5_p6_hud_callback_lookup_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.p5_p6_hud_callback_lookup_second.
OS.patch_start(0x0008C9BC, 0x801111BC)
    jal K76PrivateFighterHistory.p5_p6_hud_callback_lookup_second
    nop
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.private_hud_record_adapter_.
OS.patch_start(0x00090E3C, 0x8011563C)
    j K76PrivateFighterHistory.private_hud_record_adapter_
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.private_match_status_dispatch_.
OS.patch_start(0x000B67A4, 0x8013BD64)
    j K76PrivateFighterHistory.private_match_status_dispatch_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.private_port_native_index_adapters_.
OS.patch_start(0x000B6CE0, 0x8013C2A0)
    jal K76PrivateFighterHistory.private_port_native_index_adapters_
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.private_match_event_wrappers_.
OS.patch_start(0x0010A260, 0x8018D370)
    jal K76PrivateFighterHistory.private_match_event_wrappers_
OS.patch_end()

// Existing K76 native engine hook: K76PrivateFighterHistory.p5_match_constructor_.
OS.patch_start(0x0010A4A8, 0x8018D5B8)
    j K76PrivateFighterHistory.p5_match_constructor_
OS.patch_end()


// Existing P6 six-pick random history initialization.
// Exact K76 placement retained pending native allocation reconciliation.
// Existing implementation emitted in sequential recovered resident source.

// Existing P6 private state record. Unknown fields keep their original defaults.
// The HUD object at +0x38 and fighter pointer at +0x24 are consumed above.
// Existing native HUD record base.
OS.patch_start(0x8CC84, 0x80111484)
    lui s3, (((K76LegacyResidentStorage.legacy_command_state_base) + 0x8000) >> 16)
    addiu s3, s3, ((K76LegacyResidentStorage.legacy_command_state_base) & 0xFFFF)
OS.patch_end()
