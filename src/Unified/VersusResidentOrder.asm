// Shared versus-mode resident emission order.
// Each implementation is owned by its feature module; the gaps preserve exact K76 placement.



include "VersusMode/SelectionState.asm"


include "VersusMode/WantedSubmenuRuntime.asm"
// The menu ends at the following All Guns owner; no placement or gap required.

include "Wanted/AllGunsRuntimeState.asm"


include "DraftKing/SafetyGateRuntime.asm"
include "Gameplay/TagTeam/SwapCountdownReset.asm"
include "Wanted/Resident/WantedSceneSetup.asm"
include "DraftKing/Resident/DraftKingMatchState.asm"
include "DraftKing/Resident/DraftKingHUDResource.asm"
fill 4, 0 // existing zero word before opponent gate

include "Wanted/WantedOpponentKORuntime.asm"

include "DraftKing/Resident/DraftKingStockCounterAdapter.asm"

fill 0x8, 0 // existing zero padding between named owners
include "Wanted/Resident/WantedMatchState.asm"


include "DraftKing/Resident/DraftKingCoreLifecycle.asm"
include "Gameplay/TagTeam/SwapCountdown.asm"

include "DraftKing/Resident/DraftKingHUDSetup.asm"

include "DraftKing/Resident/DraftKingStockDecrement.asm"


fill 0xC, 0 // existing zero padding between named owners
include "DraftKing/Resident/DraftKingHUDEmblem.asm"

include "Wanted/Resident/WantedStockheadBridge.asm"

include "Wanted/WantedResultsRuntime.asm"

include "Gameplay/ThreeSettings/ThreeSettings.asm"

// Historical resident ordering; each feature owns its body.
fill 8, 0 // original zero gap after settings code
include "BattleRoyale/P6/NativeHUDRuntime.asm"
include "Wanted/WantedCPURuntime.asm"
fill 8, 0 // original zero gap before settings descriptors
include "Gameplay/ThreeSettings/SettingsStorage.asm"
include "BattleRoyale/P6/PrivateP6HudLifecycle.asm"

