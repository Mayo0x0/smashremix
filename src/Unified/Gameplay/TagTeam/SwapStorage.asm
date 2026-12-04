// Existing integrated K76 storage lanes. These are aliases, not allocations.
// Keep their original addresses until a complete standalone swap implementation owns its storage.
scope K76TagSwapStorage {
    constant cooldown(Size.historical_tag_swap_cooldown)
    constant request_lanes(Size.multiplier_table)
    constant relation_lanes(Size.state_table)
    constant base_lanes(Size.base_multiplier_table)
}
