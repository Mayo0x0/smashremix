scope TagSwapCountdownK76 {
    reset_:
        lui t0,(((TagSwapCountdownK76.countdown_) + 0x8000) >> 16)
        sb r0,TagSwapCountdownK76.countdown_ & 0xFFFF(t0)
        j TagTeam.resume_tag_size_and_damage_reset
        lui t0,((K76TagSwapStorage.request_lanes) >> 16)
    if pc() - reset_ != 0x10 {
        error "TagSwapCountdownK76: menu tail length changed"
    }
}
