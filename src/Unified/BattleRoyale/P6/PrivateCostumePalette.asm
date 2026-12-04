// Validate the private P5/P6 palette costume index against character costume limits.
// Invalid character/costume indices fall back to costume zero.

// Keep native patch writes separate from the sequential expansion allocator.
pushvar origin, base
scope PrivateCostumePalette {
    // p5_native: original at 0x80117228 was lbu t2,16(s2); sll t2,2
    origin 0x00092A28; base 0x80117228
    j palette_p5_native_
    nop

    // p5_copied: original at 0x805B2A4C was lbu t2,16(s2); sll t2,2

    // p5_snapshot: original at 0x805B8A8C was lbu t2,16(t1); sll t2,2

    // p6_native: original at 0x805B90EC was lbu t2,16(s2); sll t2,2

    // p6_refresh: original at 0x805AC6DC was lbu t3,16(t1); sll t3,2

    // p6_snapshot: original at 0x805B438C was lbu t2,16(t1); sll t2,2

    // p6_legacy_snapshot: original at 0x805B92BC was lbu t2,16(t1); sll t2,2
    origin 0x000A5F00; base 0x8012A700
    palette_p5_native_:
    addiu sp, sp, -0x20
    sw ra, 0x001C(sp)
    sw a0, 0x0018(sp)
    sw a1, 0x0014(sp)
    sw v0, 0x0010(sp)
    sw v1, 0x000C(sp)
    jal validated_palette_costume_offset_
    or a0, s2, r0
    or t2, v0, r0
    lw v1, 0x000C(sp)
    lw v0, 0x0010(sp)
    lw a1, 0x0014(sp)
    lw a0, 0x0018(sp)
    lw ra, 0x001C(sp)
    j Global.native_entry.hud.p5_palette_resume
    addiu sp, sp, 0x20

    palette_p5_copied_:
    addiu sp, sp, -0x20
    sw ra, 0x001C(sp)
    sw a0, 0x0018(sp)
    sw a1, 0x0014(sp)
    sw v0, 0x0010(sp)
    sw v1, 0x000C(sp)
    jal validated_palette_costume_offset_
    or a0, s2, r0
    or t2, v0, r0
    lw v1, 0x000C(sp)
    lw v0, 0x0010(sp)
    lw a1, 0x0014(sp)
    lw a0, 0x0018(sp)
    lw ra, 0x001C(sp)
    j K76FalconPrivateStorage.historical_palette_continuation
    addiu sp, sp, 0x20

    palette_p5_snapshot_:
    addiu sp, sp, -0x20
    sw ra, 0x001C(sp)
    sw a0, 0x0018(sp)
    sw a1, 0x0014(sp)
    sw v0, 0x0010(sp)
    sw v1, 0x000C(sp)
    jal validated_palette_costume_offset_
    or a0, t1, r0
    or t2, v0, r0
    lw v1, 0x000C(sp)
    lw v0, 0x0010(sp)
    lw a1, 0x0014(sp)
    lw a0, 0x0018(sp)
    lw ra, 0x001C(sp)
    j PrivateMatchResults.p5_snapshot_record_resume
    addiu sp, sp, 0x20

    palette_p6_native_:
    addiu sp, sp, -0x20
    sw ra, 0x001C(sp)
    sw a0, 0x0018(sp)
    sw a1, 0x0014(sp)
    sw v0, 0x0010(sp)
    sw v1, 0x000C(sp)
    jal validated_palette_costume_offset_
    or a0, s2, r0
    or t2, v0, r0
    lw v1, 0x000C(sp)
    lw v0, 0x0010(sp)
    lw a1, 0x0014(sp)
    lw a0, 0x0018(sp)
    lw ra, 0x001C(sp)
    j PrivateP6HudLifecycle.p6_stockhead_apply_indexed_palette
    addiu sp, sp, 0x20

    palette_p6_copied_:
    beq t1, r0, _p6_copied_no_palette
    nop
    addiu sp, sp, -0x20
    sw ra, 0x001C(sp)
    sw a0, 0x0018(sp)
    sw a1, 0x0014(sp)
    sw v0, 0x0010(sp)
    sw v1, 0x000C(sp)
    jal validated_palette_costume_offset_
    or a0, s2, r0
    or t2, v0, r0
    lw v1, 0x000C(sp)
    lw v0, 0x0010(sp)
    lw a1, 0x0014(sp)
    lw a0, 0x0018(sp)
    lw ra, 0x001C(sp)
    j K76PrivateFighterHistory.p6_stockhead_apply_palette
    addiu sp, sp, 0x20

    _p6_copied_no_palette:
    j K76PrivateFighterHistory.p6_stockhead_sprite_layout
    nop

    palette_p6_refresh_:
    addiu sp, sp, -0x20
    sw ra, 0x001C(sp)
    sw a0, 0x0018(sp)
    sw a1, 0x0014(sp)
    sw v0, 0x0010(sp)
    sw v1, 0x000C(sp)
    jal validated_palette_costume_offset_
    or a0, t1, r0
    or t3, v0, r0
    lw v1, 0x000C(sp)
    lw v0, 0x0010(sp)
    lw a1, 0x0014(sp)
    lw a0, 0x0018(sp)
    lw ra, 0x001C(sp)
    j R25NativeStockheadLifecycle._palette_resume
    addiu sp, sp, 0x20

    include "P6SnapshotPalette.asm"

    palette_p6_legacy_snapshot_:
    addiu sp, sp, -0x20
    sw ra, 0x001C(sp)
    sw a0, 0x0018(sp)
    sw a1, 0x0014(sp)
    sw v0, 0x0010(sp)
    sw v1, 0x000C(sp)
    jal validated_palette_costume_offset_
    or a0, t1, r0
    or t2, v0, r0
    lw v1, 0x000C(sp)
    lw v0, 0x0010(sp)
    lw a1, 0x0014(sp)
    lw a0, 0x0018(sp)
    lw ra, 0x001C(sp)
    j PrivateP6HudLifecycle.p6_snapshot_lookup_port_record
    addiu sp, sp, 0x20

    // Shared validator follows both port paths, native and copied.  The
    // original overlay validator is retired in this integrated implementation.
    origin 0x000A6280; base 0x8012AA80
    include "PaletteValidation.asm"

    // Immutable table next to relocated shared code.  Preserve one table
    // and independent P5/P6 writable resources.  This is not dynamic state.
    origin 0x000A6300; base 0x8012AB00
    include "CostumeLimits.asm"

}
pullvar base, origin
