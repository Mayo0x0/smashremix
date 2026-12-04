// K76 resident Results, HUD and mode code; sequential allocation.
scope PrivateStockheadResults {
    // P6 snapshot resource validation, copying and publication
    include "PrivateP6StockheadSnapshot.asm"
    // Private fighter pointer publishers and per-frame dash input bridge
    include "PrivateDashInput.asm"
    // Private results placement and presentation callbacks
    include "PrivateResultsPresentation.asm"
}
fill 0x10, 0 // original gap between Results and R25 HUD
include "NativeDamageHUD.asm"
fill 8, 0 // original padding before snapshot storage
scope PrivateStockheadResults {
    // P6 sprite, bitmap, palette, pixels and snapshot state
    include "PrivateP6SnapshotStorage.asm"
}
fill 0xD0, 0 // original snapshot-to-mode allocation gap
