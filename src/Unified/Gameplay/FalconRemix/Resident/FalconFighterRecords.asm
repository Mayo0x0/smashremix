scope K76FalconPrivateStorage {
    fill 0xC0, 0 // existing prefix after input buffers
    fighter_records:; fill 5 * 0x20, 0
scope K76FalconPrivateFields {
    // Extended-action bank: five words per field. Saved field/owner pairs
    // support restoration; contact Y references preserve relative position;
    // target delta arrays and validity bit support geometry checks.
    saved_fighter_field_7e8:
    fill 0x14, 0
    saved_field_owner:
    fill 0x14, 0
    contact_y_offset_then_reference:
    fill 0x14, 0
    contact_target_y_reference:
    fill 0x14, 0
    contact_y_adjust_active:
    fill 0x14, 0
    target_delta_x:
    fill 0x14, 0
    target_delta_y:
    fill 0x14, 0
    target_delta_valid:
    fill 0x14, 0
    // Existing trace base. Callers index with port << 7. The 0x114-byte
    // reservation does NOT cover five full 0x80-byte records; retaining it
    // is required for exact K76. Do not treat this as a safe new allocation.
    raptor_contact_trace:
    if {defined FALCON_NATIVE_PORTS_ONLY} {
        fill 5 * 0x80, 0
    } else {
        fill 0x114, 0
    }
}
