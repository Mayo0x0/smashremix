// Exact K76 shared-page groups; these compact instruction sequences require one signed high half.
if ((VersusModeState.draft_selected + 0x8000) >> 16) != ((VersusModeState.wanted_selected + 0x8000) >> 16) {
    error "K76 shared address page mismatch: VersusModeState.wanted_selected"
}
if ((VersusModeState.draft_selected + 0x8000) >> 16) != ((VersusModeState.br_mode_flag + 0x8000) >> 16) {
    error "K76 shared address page mismatch: VersusModeState.br_mode_flag"
}
if ((K76PrivateMatchStorage.p5_active + 0x8000) >> 16) != ((K76PrivateMatchStorage.p5_fighter_struct + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p5_fighter_struct"
}
if ((K76PrivateMatchStorage.p5_active + 0x8000) >> 16) != ((K76PrivateMatchStorage.p5_stockhead_object + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p5_stockhead_object"
}

// Shared signed/unsigned pages used by existing K76 compact address sequences.
// Fail rather than emit a stale low-half address if a future layout splits a page.
if (((DraftKingCore.phase) + 0x8000) >> 16) != (((DKSafetyGateLive.held_timer) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DKSafetyGateLive.held_timer"
}
if (((DraftKingCore.phase) + 0x8000) >> 16) != (((DKSafetyGateLive.held_timer_valid) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DKSafetyGateLive.held_timer_valid"
}
if (((DraftKingCore.phase) + 0x8000) >> 16) != (((DKSafetyGateLive.roster_mask) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DKSafetyGateLive.roster_mask"
}
if (((DraftKingCore.phase) + 0x8000) >> 16) != (((DKSafetyGateLive.successes) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DKSafetyGateLive.successes"
}
if (((DraftKingCore.phase) + 0x8000) >> 16) != (((DKSafetyGateLive.ticks) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DKSafetyGateLive.ticks"
}
if (((DraftKingCore.phase) + 0x8000) >> 16) != (((DraftKingCore.bucket_remaining) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DraftKingCore.bucket_remaining"
}
if (((DraftKingCore.phase) + 0x8000) >> 16) != (((DraftKingCore.safe_streak) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DraftKingCore.safe_streak"
}
if (((DraftKingCore.phase) + 0x8000) >> 16) != (((DraftKingCore.stocks_earned) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DraftKingCore.stocks_earned"
}
if (((VersusModeState.draft_selected) + 0x8000) >> 16) != (((VersusModeState.wanted_selected) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: VersusModeState.wanted_selected"
}
if (((VersusModeState.draft_selected) + 0x8000) >> 16) != (((WantedCSSTitleCache.descriptor_state) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSTitleCache.descriptor_state"
}
if (((VersusModeState.draft_selected) + 0x8000) >> 16) != (((WantedCSSTitleCache.sprite_identity) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSTitleCache.sprite_identity"
}
if (((VersusModeState.draft_selected) + 0x8000) >> 16) != (((WantedCSSTitleCache.sprite_pointer) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSTitleCache.sprite_pointer"
}
if (((VersusModeState.draft_selected) + 0x8000) >> 16) != (((WantedCSSTitleCache.texture_geometry) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSTitleCache.texture_geometry"
}
if (((VersusModeState.wanted_selected) + 0x8000) >> 16) != (((VersusModeState.br_mode_flag) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: VersusModeState.br_mode_flag"
}
if (((VersusModeState.wanted_selected) + 0x8000) >> 16) != (((WantedBountyRushCore.first_winner_latched) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedBountyRushCore.first_winner_latched"
}
if (((VersusModeState.wanted_selected) + 0x8000) >> 16) != (((WantedBountyRushCore.first_winner_port) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedBountyRushCore.first_winner_port"
}
if (((VersusModeState.wanted_selected) + 0x8000) >> 16) != (((WantedBountyRushCore.initialized) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedBountyRushCore.initialized"
}
if (((VersusModeState.wanted_selected) + 0x8000) >> 16) != (((WantedBountyRushCore.roster_mask) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedBountyRushCore.roster_mask"
}
if (((VersusModeState.wanted_selected) + 0x8000) >> 16) != (((WantedBountyRushCore.wanted_port) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedBountyRushCore.wanted_port"
}
if (((DraftKingStockpileHUD.sr_file_pointer) + 0x8000) >> 16) != (((DraftKingCore.bucket_initial) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DraftKingCore.bucket_initial"
}
if (((DraftKingStockpileHUD.sr_file_pointer) + 0x8000) >> 16) != (((DraftKingCore.bucket_remaining) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DraftKingCore.bucket_remaining"
}
if (((DraftKingStockpileHUD.sr_file_pointer) + 0x8000) >> 16) != (((DraftKingCore.phase) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: DraftKingCore.phase"
}
if (((K76LegacyResidentStorage.legacy_command_state_base) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p5_match_record + 0x28) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p5_match_record + 0x28"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((BRRandomResultsFix.p5_recent_randoms_table + 8) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: BRRandomResultsFix.p5_recent_randoms_table + 8"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76BRResultsPositions.five_port_x) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76BRResultsPositions.five_port_x"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateFighterHistory.legacy_fighter_record_base) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateFighterHistory.legacy_fighter_record_base"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p5_active"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p5_fighter_struct) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p5_fighter_struct"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p5_stockhead_object) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p5_stockhead_object"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p6_stockhead_object) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p6_stockhead_object"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p6_visibility_latch) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p6_visibility_latch"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateP6State.fighter) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.fighter"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateP6State.fighter_ready) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.fighter_ready"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateP6State.hud_object) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.hud_object"
}
if (((VersusModeState.br_mode_flag) + 0x8000) >> 16) != (((K76PrivateP6State.selected_character) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.selected_character"
}
if (((K76PrivateFighterHistory.legacy_hud_scratch_base) + 0x8000) >> 16) != (((K76PrivateFighterHistory.legacy_hud_scratch_base + 4) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateFighterHistory.legacy_hud_scratch_base + 4"
}
if (((K76PrivateFighterHistory.legacy_private_hud_record) + 0x8000) >> 16) != (((K76PrivateFighterHistory.legacy_private_hud_record + 4) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateFighterHistory.legacy_private_hud_record + 4"
}
if (((K76PrivateFighterHistory.legacy_tech_reset_return_word + 4) + 0x8000) >> 16) != (((K76PrivateFighterHistory.legacy_tech_reset_return_word + 0xC) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateFighterHistory.legacy_tech_reset_return_word + 0xC"
}
if (((K76PrivateFighterHistory.legacy_tech_reset_return_word + 4) + 0x8000) >> 16) != (((K76PrivateFighterHistory.legacy_tech_reset_return_word + 8) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateFighterHistory.legacy_tech_reset_return_word + 8"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76BRResultsPositions.five_port_x + 0x30) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76BRResultsPositions.five_port_x + 0x30"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76BRResultsPositions.five_port_x) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76BRResultsPositions.five_port_x"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p5_fighter_struct) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p5_fighter_struct"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p5_stockhead_object) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p5_stockhead_object"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p6_private_hud_record + 0x60) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p6_private_hud_record + 0x60"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p6_stockhead_object) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p6_stockhead_object"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p6_visibility_latch) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p6_visibility_latch"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateP6State.field_0C) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.field_0C"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateP6State.fighter) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.fighter"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateP6State.fighter_ready) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.fighter_ready"
}
if (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16) != (((K76PrivateP6State.hud_object) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.hud_object"
}
if (((K76PrivateP6State.fighter) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p6_private_visibility) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p6_private_visibility"
}
if (((K76PrivateP6State.fighter) + 0x8000) >> 16) != (((K76PrivateP6State.fighter_ready) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.fighter_ready"
}
if (((K76PrivateP6State.fighter_ready) + 0x8000) >> 16) != (((K76PrivateMatchStorage.p6_private_hud_record) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateMatchStorage.p6_private_hud_record"
}
if (((K76PrivateP6State.fighter_ready) + 0x8000) >> 16) != (((K76PrivateP6State.fighter) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: K76PrivateP6State.fighter"
}
if (((Walljump.walljumpstruct + 4) + 0x8000) >> 16) != (((Walljump.walljumpstruct + 8) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: Walljump.walljumpstruct + 8"
}
if (((WantedBountyRushCore.history_reserved1) + 0x8000) >> 16) != (((WantedBountyRushCore.history_pick_count) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedBountyRushCore.history_pick_count"
}
if (((WantedBountyRushCore.history_reserved1) + 0x8000) >> 16) != (((WantedBountyRushCore.history_reserved0) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedBountyRushCore.history_reserved0"
}
if (((WantedCSSRuntimeStorage.redraw_cache) + 0x8000) >> 16) != (((WantedCSSRuntimeStorage.title_sobj) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSRuntimeStorage.title_sobj"
}
if (((WantedCSSRuntimeStorage.title_gobj) + 0x8000) >> 16) != (((WantedCSSRuntimeStorage.redraw_cache) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSRuntimeStorage.redraw_cache"
}
if (((WantedCSSRuntimeStorage.title_gobj) + 0x8000) >> 16) != (((WantedCSSRuntimeStorage.title_sobj) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSRuntimeStorage.title_sobj"
}
if (((WantedCSSRuntimeStorage.title_gobj) + 0x8000) >> 16) != (((WantedCSSRuntimeStorage.update_object) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSRuntimeStorage.update_object"
}
if (((WantedCSSRuntimeStorage.title_sobj) + 0x8000) >> 16) != (((WantedCSSRuntimeStorage.redraw_cache) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSRuntimeStorage.redraw_cache"
}
if (((WantedCSSRuntimeStorage.title_sobj) + 0x8000) >> 16) != (((WantedCSSRuntimeStorage.title_gobj) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSRuntimeStorage.title_gobj"
}
if (((WantedCSSTitleCache.sprite_pointer) + 0x8000) >> 16) != (((WantedCSSTitleCache.descriptor_state) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSTitleCache.descriptor_state"
}
if (((WantedCSSTitleCache.sprite_pointer) + 0x8000) >> 16) != (((WantedCSSTitleCache.sprite_identity) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSTitleCache.sprite_identity"
}
if (((WantedCSSTitleCache.sprite_pointer) + 0x8000) >> 16) != (((WantedCSSTitleCache.texture_geometry) + 0x8000) >> 16) {
    error "K76 shared address page mismatch: WantedCSSTitleCache.texture_geometry"
}

