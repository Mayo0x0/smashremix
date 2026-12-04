// Common versus-mode native event hooks.
// Shared KO dispatch observes WANTED and Draft King in historical order.
OS.patch_start(0x000B688C, 0x8013BE4C)
    j DKLiveStockpile.credit_after_native_
    nop
OS.patch_end()

include "../Wanted/NativeResultsHooks.asm"
