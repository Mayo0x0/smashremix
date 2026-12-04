scope K76PrivateFighterHistory {
    // Native port and input table validation, damage continuations
    include "PrivateInputAndDamageGuards.asm"
    // Private P5 constructor and its native return path
    include "PrivateMatchConstructor.asm"
    // Private status dispatch and results defaults
    include "PrivateStatusAndResultsIdentity.asm"
    // Private projectile/item immunity, input and HUD lookup adapters
    include "PrivateCollisionAndHudAdapters.asm"
    // Controller snapshot, native dispatch wrappers and historical scratch layout
    include "PrivateControllerContext.asm"
    // Match event reset and status/stock writes
    include "PrivateMatchEventAndStockGuards.asm"
}
