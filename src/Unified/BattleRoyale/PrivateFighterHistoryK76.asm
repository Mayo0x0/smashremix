// Private fighter resident implementations, in exact native emission order.
include "PrivateMatch/PrivateHudContextAndStockhead.asm"
include "PrivateMatch/PrivateConstructorInputAndHistory.asm"
include "PrivateMatch/PrivateIndexAndResultsIdentity.asm"
include "PrivateMatch/PrivateResourceAndSpawn.asm"
include "PrivateMatch/PrivateResultsAndRandomHistory.asm"
include "PrivateMatch/PrivateHudAndPortDispatch.asm"
include "PrivateMatch/PrivateMatchLifecycleAndState.asm"
include "../VersusMode/PrivateMatchLayout.asm"

if {defined BR_NATIVE_ONLY} {
    include "PrivateMatch/NativeHudTail.asm"
}
