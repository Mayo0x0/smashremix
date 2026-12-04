scope K76PrivateFighterHistory {
    private_constructor_flag_hook_:
        lui t4, (K76RecoveredState.stamina_percent >> 16)
        ori t4, t4, (K76RecoveredState.stamina_percent & 0xFFFF)
        sw r0, 0x0(t4)
        sw r0, 0x4(t4)
        sw r0, 0x8(t4)
        sw r0, 0xc(t4)
        sw r0, 0x10(t4)
        j Global.native_entry.fighter.private_constructor_flag_resume
        sb t3, 0x73(sp)
        nop
    if pc() - private_constructor_flag_hook_ != 0x28 {
        error "private_constructor_flag_hook_ recovered size changed"
    }

    // Clear the selected indexed record using the accepted conditional stores.
}
