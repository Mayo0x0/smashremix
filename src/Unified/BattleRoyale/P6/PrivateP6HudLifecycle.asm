// Private P6 HUD lifecycle and P5 Results snapshot storage.
// Includes retain the exact K76 resident emission order and reservation sizes.
// Native file table and heap are allocated by ResidentAllocation.asm.
scope PrivateP6HudLifecycle {
    // Auxiliary stockhead resource and constructor bridges
    include "PrivateP6HudConstruction.asm"
    // Snapshot records, shield and tech-input checks
    include "PrivateP6SnapshotAndInput.asm"
    // Damage HUD result dispatch and native fallback
    include "PrivateP6DamageResults.asm"
    // Live damage sprite rendering and palette update
    include "PrivateP6DamageSprites.asm"
}
if pc() - PrivateP6HudLifecycle.p6_auxiliary_resource_setup_ != 0xB40 {
    error "Private P6 HUD executable extent changed"
}
    include "NativeResultsMatchState.asm"
OS.align(8) // preserve verified original alignment
// Writable P5 snapshot state relocated from B9. Layout matches the native snapshot ABI.
p5_results_snapshot_state:
fill 0x10, 0
p5_results_snapshot_sprite:
fill 0x50, 0
p5_results_snapshot_bitmap:
fill 0x10, 0
p5_results_snapshot_palette:
fill 0x20, 0
p5_results_snapshot_pixels:
fill 0x80, 0
// The expanded file table is allocated by ResidentAllocation.asm.
