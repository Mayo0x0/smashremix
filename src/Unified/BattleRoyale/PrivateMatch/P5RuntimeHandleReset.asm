scope K76NativeMatchHistory {
    // Clear the three published P5 ownership handles before continuing the original reset path.
    reset_p5_runtime_handles_:
        lui t1, ((K76PrivateMatchStorage.p5_active + 0x8000) >> 16)
        sw r0, K76PrivateMatchStorage.p5_active & 0xFFFF(t1)
        sw r0, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t1)
        sw r0, K76PrivateMatchStorage.p5_stockhead_object & 0xFFFF(t1)
        j p5_record_capture_check_match_pointer
        nop
    if pc() - reset_p5_runtime_handles_ != 0x18 {
        error "reset_p5_runtime_handles_ recovered size changed"
    }

    // Existing P5 HUD scale, layout and visibility hooks.
}
