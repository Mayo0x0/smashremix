scope K76FalconPrivateStorage {
    fill 0x18C, 0
    legacy_owner_record_base:
    fill 0xA0, 0
    legacy_extended_record_base:
    if {defined FALCON_NATIVE_PORTS_ONLY} {
        fill 5 * 0x80, 0
    } else {
        fill 0x140, 0
    }
}
