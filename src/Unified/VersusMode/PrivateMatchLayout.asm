// Existing private-match bodies, now emitted sequentially with private fighter history.
include "../BattleRoyale/PrivateMatch/PrivateInputCommandBridge.asm"

include "../BattleRoyale/PrivateMatch/LegacyCommandStorage.asm"
include "../BattleRoyale/PrivateMatch/ComboAndReflectState.asm"

fill 0x1C, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivateFighterEngineBridges.asm"

fill 0x28, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/EnvironmentAndItemState.asm"

fill 0x4, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivateAIAndHUDCenter.asm"

include "../BattleRoyale/PrivateMatch/LegacyFighterContext.asm"
include "../BattleRoyale/PrivateMatch/ExtendedVersusStats.asm"

fill 0xC, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivateConstructorFlag.asm"

fill 0x8, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/ShieldMenuState.asm"

fill 0xC, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivateInputMasks.asm"

include "../BattleRoyale/PrivateMatch/KirbyHatState.asm"

fill 0x8, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivatePortTailDispatch.asm"

include "CreditedKODispatch.asm"

// Retired duplicate native stock-KO handlers: both native hooks now call
// DKStockSafeBridge.keep_or_decrement_. This 256-byte interval overlaps
// pre-existing indexed runtime data (base 805B2EE0, stride 0x80).
// Initialize to zero; runtime data ownership remains with the existing writers.
// Do not reclaim as executable space. Keep the active bridge and adapter intact.



fill 0x288, 0 // preserve existing zero-filled resident gap
include "../BattleRoyale/PrivateMatch/TauntMaskState.asm"

fill 0x2C, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/NativePortRecordClearA.asm"

fill 0x60, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/TrainingAndCommandState.asm"

fill 0x3, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/NativeRandomAndStockhead.asm"


fill 0x10, 0 // original gap before heap pointer
custom_heap_address:; dw custom_heap
include "../BattleRoyale/PrivateMatch/NativeRandomContext.asm"
include "../Gameplay/TagTeam/RandomRoster.asm"
include "../../SinglePlayer/MasterHandResidentFloor.asm"
include "../Gameplay/TagTeam/CPUSwapState.asm"
include "../../SinglePlayer/MasterHandResidentTarget.asm"
include "../../SinglePlayer/MasterHandResidentRevival.asm"
include "../Gameplay/TagTeam/PortRelationAndReset.asm"
include "../Gameplay/TagTeam/PanelCacheAndDispatch.asm"

include "../Gameplay/TagTeam/BossRosterPreloads.asm"

fill 0x8, 0 // existing zero padding between named owners
include "../Gameplay/TagTeam/RelationAndReplacement.asm"
include "RemixMenuDispatch.asm"


// Existing native Draft King title implementation.
include "../DraftKing/TitleCSSWrapperRuntime.asm"
// The original K76 wrapper tail is the shared native match entry, not a second emission.
include "../BattleRoyale/PrivateMatch/BattleRoyaleCSSModeSelection.asm"

// Existing BR CSS helper already performs malloc and ROM DMA, and binds an
// SObj; change only the two instructions computing the asset ROM offset.

// Results / No Contest: reuse the established BR native-SObj title replacement
// at 0x805ADD00, retaining FPU X/Y restoration and existing presentation.
// Include WANTED in the same native mode gate and reuse the authoritative CSS
// title selector for BR, Draft King, and Bounty Rush. No new title objects.

// Shared helpers in verified zero-valued B9 source ROM, never an AA/A9,
// heap, file-table, or C02 region. Both are called only by existing BR paths.
include "../DraftKing/NativeTitleRuntime.asm"

// Legacy DK sprite retained at 0x02E02800 for ROM/source parity, but no longer
// selected by either screen. CSS and Results both select the final title at
// 0x02E03000, defined in DraftKingCSSHeaderFix.asm.

dw 0 // original zero word between title and next routine
include "../Gameplay/Original12/MatchState.asm"

fill 0x10, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/ChargedSmashState.asm"


include "../Gameplay/FalconRemix/Resident/FalconLegacyState.asm"
include "../Gameplay/FalconRemix/Resident/FalconExtendedAttributes.asm"
fill 0x1C, 0 // original zero gap before WANTED cache
include "../Wanted/WantedCSSTitleCache.asm"

fill 0xC0, 0 // existing zero padding between named owners
include "../DraftKing/CSSHeaderRuntime.asm"

// Preserved B9 zero space; routines live in 0x02DB2300..0x02DB2510 to avoid
// overwriting baseline native pointer table 0x02DB2200..0x02DB2212.
// Cache lives at 0x02DB2230 where baseline is zero.

fill 0xC, 0 // existing zero padding between named owners
include "../Wanted/HistorySelection.asm"

include "../Wanted/ScoreDispatch.asm"

fill 0x8, 0 // existing zero padding between named owners
include "../Gameplay/Original12/MenuCallback.asm"


fill 8, 0 // original zero gap before command collision-state record
include "../Gameplay/CommandCollisionState.asm"
fill 0xC, 0 // original zero gap before command multipliers
include "../BattleRoyale/PrivateMatch/CommandAndCharacterState.asm"

include "../Gameplay/FalconRemix/Resident/FalconFighterRecords.asm"
    historical_palette_continuation: // K76 target lies in zero-filled storage; preserved, not repaired
    fill 0x3C, 0
}
include "../BattleRoyale/PrivateMatch/P5RuntimeHandleReset.asm"

fill 0x18, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivateHUDCoordinates.asm"

fill 0xC, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/P5DamageHUD.asm"

include "../Gameplay/FalconRemix/Resident/FalconActionRecord.asm"
include "../Wanted/StockResultsDispatch.asm"


include "../Gameplay/FalconRemix/Resident/FalconOwnerRecords.asm"
include "../DraftKing/Resident/NativeCounter.asm"

dw 0 // original zero word before WANTED selector
include "../Wanted/OneTimeSelection.asm"

include "../DraftKing/DiagnosticsState.asm"
include "../BattleRoyale/PrivateMatch/P5HUDAndStockheadSetup.asm"

include "../Gameplay/FalconRemix/Resident/FalconDiveVelocityState.asm"
include "../BattleRoyale/PrivateMatch/HazardAndThunderState.asm"

fill 0x18, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/P5AIInputCallback.asm"

include "../../SinglePlayer/MasterHandMatchState.asm"
include "../DraftKing/Resident/TimeoutScoreDispatch.asm"

include "../DraftKing/InitialStockRuntime.asm"

fill 0x34, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivateStatusPaletteAndStockhead.asm"

fill 0x14, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/ParryHitState.asm"

fill 0xC, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/P5IdentityAndStockheadLayout.asm"

include "../BattleRoyale/PrivateMatch/NativeStockheadOffset.asm"

include "../Gameplay/TagTeam/TagTugTitleResource.asm"

include "../BattleRoyale/PrivateMatch/P5MatchState.asm"
include "../BattleRoyale/PrivateMatch/FivePortResultsCoordinates.asm"

fill 0x24, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivateMatchAndHUDLifecycle.asm"

fill 0xC, 0 // existing zero padding between named owners
include "../BattleRoyale/PrivateMatch/PrivateHUDOwnerValidation.asm"
