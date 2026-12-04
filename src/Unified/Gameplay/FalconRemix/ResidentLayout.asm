// Native assembly from exact K76 source; layout remains transitional.
// Named routines and state use their existing scopes; no binary overlay.

// Sequential recovered MovementResident region. Initial placement is transitional.
include "Resident/DamageAndMatchGate.asm"

fill 0x8, 0 // existing zero padding between named owners
include "Resident/ExtendedActionScripts.asm"

include "Resident/ActionParameterTables.asm"

include "Resident/ActionDispatchGate.asm"

include "Resident/LegacyAttributeScratch.asm"
include "Runtime.asm"
include "Resident/PerPortAttributeStorage.asm"
include "AttributeDestinations.asm"
include "../Original12/Movement.asm"

include "Resident/KickPhysicsAndScripts.asm"

include "Resident/DiveVelocityParameters.asm"

fill 0x50, 0 // existing zero padding between named owners
include "Resident/DiveVelocityLifecycle.asm"

include "Resident/DiveEntryAndRestore.asm"

include "Resident/AerialSpecialDispatch.asm"

include "Resident/CSSDebugState.asm"
