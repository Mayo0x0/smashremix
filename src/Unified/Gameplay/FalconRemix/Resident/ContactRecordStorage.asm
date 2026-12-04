    // Contact records use 0x80 bytes per port. Preserve historical K76 allocation.
    legacy_falcon_record_base:
    if {defined FALCON_NATIVE_PORTS_ONLY} {
        fill 5 * 0x80, 0
    } else {
        fill 0x60, 0
    }
