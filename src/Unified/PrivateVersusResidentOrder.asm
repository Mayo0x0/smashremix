// Shared resident emission order for private fighters, Tag Team, Draft King and WANTED.
// Preserve historical code/data ordering for exact K76. This file does not define
// any feature behavior; each source owner provides its own implementation.
include "BattleRoyale/PrivateFighterHistoryK76.asm"
fill 0x4C, 0 // existing gap before Results resident allocation
include "BattleRoyale/P6/PrivateStockheadResident.asm"
include "VersusResidentOrder.asm"
fill 0x100, 0 // existing gap before snapshot resident allocation
include "BattleRoyale/P6/PrivateResultsResident.asm"
include "Wanted/WantedEliminatedBountyCallbacks.asm"
include "BattleRoyale/P6/PrivateResultsSnapshotResident.asm"
include "Wanted/WantedTargetSearchContinuation.asm"
include "BattleRoyale/PrivateFighterHooks.asm"
