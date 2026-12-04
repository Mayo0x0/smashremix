// Menu descriptors and mutable runtime state, retaining K76 alignment.
scope Toggles {
    // Mutable menu entries are data, so keep them off the executable B6 page.
entry_BalloonKnockback:
    dw 1, 0, 0, 1, 0, Menu.bool_string_table, 0, entry_RunningTilts, 0, 0
    db "Balloon Knockback", 0
    OS.align(4)
entry_RunningTilts:
    dw 1, 0, 0, 1, 0, Menu.bool_string_table, 0, entry_InputBuffering, 0, 0
    db "Running Tilts (Ultimate)", 0
    OS.align(4)
entry_InputBuffering:
    dw 1, 0, 0, 1, 0, Menu.bool_string_table, 0, 0, 0, 0
    db "Input Buffering", 0
    OS.align(4)
}


// Sequential B7 data: align independent allocations to their existing 256-byte boundary.
OS.align(256)
include "../../../GameplaySettings/BalloonKnockbackStorage.asm"
OS.align(256)
include "../../../GameplaySettings/InputBufferStorage.asm"
