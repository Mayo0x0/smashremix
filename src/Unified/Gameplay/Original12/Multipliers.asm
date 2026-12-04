scope K76Original12Multipliers {
    // Damage hooks use integer rounding: damage + floor((damage * 15 + 50) / 100).
    constant DAMAGE_BONUS_PERCENT(15)
    constant DAMAGE_ROUNDING_BIAS(50)
    constant DAMAGE_PERCENT_DIVISOR(100)
    // Indexed by the original roster IDs (MARIO through NESS).
    running_speed:; float32 1.08
    initial_dash_speed:; float32 1.09
    air_acceleration:; float32 1.8
    max_air_speed:; float32 1.3
    jump_speed:; float32 1.08
    match_flags:
    dw K76Original12State.mario, K76Original12State.fox, K76Original12State.donkey_kong, K76Original12State.samus, K76Original12State.luigi, K76Original12State.link, K76Original12State.yoshi, K76Original12State.falcon, K76Original12State.kirby, K76Original12State.pikachu, K76Original12State.jigglypuff, K76Original12State.ness
}
