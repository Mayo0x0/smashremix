// K76 native mode and private-player feature source.
// Includes follow the historical resident emission order; the allocator owns placement.
// UnifiedBaseline.asm
//

// Recovered Battle Royale Random/Results/P5 winner source.
// The former pre-P6 reconstruction layer is retired.
// Grounded constructor correction now belongs to TagTeamSwapRoutines.asm.
include "BattleRoyale/RandomResultsFix.asm"
include "BattleRoyale/ResultsTitleFix.asm"


// Results identity correction retained.
include "BattleRoyale/P6/PrivateWinnerIdentity.asm"

include "BattleRoyale/P6/AIEnemyRecognition.asm"
include "BattleRoyale/P6/SparseResultsKO.asm"
include "BattleRoyale/P6/PrivateStockheadHooks.asm"
include "BattleRoyale/P6/PrivateResultsHooks.asm"


include "BattleRoyale/P6/PrivateDamagePaletteHooks.asm"

// Private active-state, constructor, HUD, and event parity corrections now
// live in their owning routines, not in separate phase overrides.

include "BattleRoyale/P6/PrivateCostumePalette.asm"

// Draft King hooks, state, HUD, and timeout scoring.
include "DraftKing/DraftKingUnified.asm"

// Independent native three-row Battle Royale submenu
include "VersusMode/WantedNativeSubmenu.asm"

// CSS title glyph alignment and color-only team toggle.
include "DraftKing/DraftKingCSSHeaderFix.asm"

// WANTED four-native-fighter implementation: M5E baseline, no private P5 path.
include "Wanted/WantedBountyRushCore.asm"

// WANTED result scoring and last-owner match-end bridge.
include "VersusMode/NativeEventHooks.asm"

// WANTED AI: use the active, separately located implementation.
// The superseded overlapping CPU module is not part of this source tree.
include "Wanted/WantedBountyRushCPUSafe.asm"

include "Wanted/AllGunsGameplayK49.asm"

include "Visuals/WantedIndicatorK17.asm"


include "BattleRoyale/P5StockheadOwnershipK76.asm"

include "PrivateVersusResidentOrder.asm"

// Shared signed-offset state page for the compact All Guns access sequences.
scope AllGunsStatePage {
    constant wanted_selected(VersusModeState.wanted_selected & 0xFFFF)
    constant all_guns_selected(VersusModeState.all_guns_selected & 0xFFFF)
    constant wanted_port(WantedBountyRushCore.wanted_port & 0xFFFF)
    constant initialized(WantedBountyRushCore.initialized & 0xFFFF)
    constant first_winner_latched(WantedBountyRushCore.first_winner_latched & 0xFFFF)
}

// One LUI serves signed 16-bit memory displacements. Require the same
// rounded high half, not a particular low-half sign or raw 64 KiB page.
if ((VersusModeState.all_guns_selected + 0x8000) >> 16) != ((VersusModeState.wanted_selected + 0x8000) >> 16) {
    error "All Guns state page mismatch: VersusModeState.all_guns_selected"
}
if ((WantedBountyRushCore.wanted_port + 0x8000) >> 16) != ((VersusModeState.wanted_selected + 0x8000) >> 16) {
    error "All Guns state page mismatch: WantedBountyRushCore.wanted_port"
}
if ((WantedBountyRushCore.initialized + 0x8000) >> 16) != ((VersusModeState.wanted_selected + 0x8000) >> 16) {
    error "All Guns state page mismatch: WantedBountyRushCore.initialized"
}
if ((WantedBountyRushCore.first_winner_latched + 0x8000) >> 16) != ((VersusModeState.wanted_selected + 0x8000) >> 16) {
    error "All Guns state page mismatch: WantedBountyRushCore.first_winner_latched"
}
include "BattleRoyale/NativeMatchHistoryK76.asm"

include "BattleRoyale/NativeHudCameraRecovery.asm"

include "SharedAddressConstraints.asm"

// ROM-only release metadata; native resident cursor is restored.
include "Legacy/ReleaseRecords.asm"
