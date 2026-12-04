// Existing Falcon code in the native CSS/character resident sequence.
scope K76FalconRemix {
    if !{defined FALCON_NATIVE_PORTS_ONLY} {
    constant K76_LONG_QUEUE_CHARGE(TagTeam.K76_LONG_QUEUE_CHARGE)
    constant K76_LONG_QUEUE_ROSTER(TagTeam.K76_LONG_QUEUE_ROSTER)
    constant K76_LONG_QUEUE_INITIALIZED(TagTeam.K76_LONG_QUEUE_INITIALIZED)
    constant K76_LONG_QUEUE_ELIMINATED(TagTeam.K76_LONG_QUEUE_ELIMINATED)
    constant K76_LONG_QUEUE_NEXT_SLOT(TagTeam.K76_LONG_QUEUE_NEXT_SLOT)
    }
    constant K76_FALCON_REMIX_MATCH_STATE(K76Original12State.falcon)
    constant K76_ORIGINAL12_MATCH_TABLE(K76Original12Multipliers.match_flags)
    constant K76_FALCON_PRIVATE_RECORDS(K76FalconPrivateStorage.fighter_records)
    constant K76_DIVE_VELOCITY_SAVED(K76FalconPrivateStorage.dive_velocity_saved)
    constant K76_DIVE_VELOCITY_OWNER(K76FalconPrivateStorage.dive_velocity_owner)
    constant K76_DIVE_VELOCITY_X(K76FalconPrivateStorage.dive_velocity_x)
    constant K76_DIVE_VELOCITY_Y(K76FalconPrivateStorage.dive_velocity_y)
    constant K76_DIVE_VELOCITY_Z(K76FalconPrivateStorage.dive_velocity_z)

    // Read the existing Falcon Remix match flag for the fighter port.
// Existing implementation emitted in sequential recovered resident source.
    // Charge counts are in update callbacks, not wall-clock time.
    constant PUNCH_MAX_CHARGE(80)
    // These routines are emitted in the historical K76 order. Their size guards
    // expose layout dependencies; do not remove them to force a divergent build.
    include "Runtime/PrivateActionState.asm"
    include "Runtime/ExtendedActionEntry.asm"
    include "Runtime/ContactActionLifecycle.asm"
    include "Runtime/RaptorBoostUpdate.asm"
    include "Runtime/RaptorRecoveryAndPhysics.asm"
    include "Runtime/TargetSelectionAndGeometry.asm"
    include "Runtime/PrivateTargetOwnership.asm"
    include "Runtime/RecoveryAndMatchState.asm"
}
include "../TagTeam/ResolveRandomRoster.asm"
scope K76FalconRemix {
    include "Runtime/MatchTargetEligibility.asm"
    include "Runtime/NativeContactSearch.asm"
    include "Runtime/ChargedPunchLifecycle.asm"
}
