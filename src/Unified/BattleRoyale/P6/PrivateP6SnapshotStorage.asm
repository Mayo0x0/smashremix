    // Writable runtime snapshot buffers (initially clear).
    p6_snapshot_sprite:
    fill    0x50, 0x00
    p6_snapshot_bitmap:
    fill    0x10, 0x00
    p6_snapshot_palette:
    fill    0x20, 0x00
    p6_snapshot_pixels:
    fill    0x80, 0x00

    // Read-only P6 Results resource carried by the inherited P6 lineage.
    // Its two internal pointers have been rebased from AA140/AA150 to
    // B5140/B5150 so the resource is self-contained on the B5 page.
    p6_results_resource_header:
    // Native sprite descriptor; unknown format and flag fields retained.
    dw 0
    dh 15, 12
    float32 1.0, 1.0
    dw 0, 0x02201234, -1, 0
    dw 0, 1
    dh 1, 36, 12, 12
    db 3, 1, 0, 0
    dw p6_results_resource_bitmap, 0, 0
    p6_results_resource_bitmap:
    dh 15, 16
    dw 0, p6_results_resource_pixels
    dh 12, 0
    p6_results_resource_pixels:
    // Native 16-byte bitmap rows; editable pixel bytes including padding.
    db 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11
    db 246, 55, 11, 11, 11, 40, 246, 246, 106, 11, 11, 11, 11, 246, 246, 246
    db 24, 246, 11, 11, 11, 24, 11, 11, 11, 246, 11, 75, 246, 11, 11, 11
    db 246, 55, 11, 11, 24, 246, 246, 246, 246, 11, 11, 11, 11, 246, 11, 75
    db 24, 246, 11, 11, 11, 246, 24, 11, 11, 246, 246, 246, 106, 11, 11, 11
    db 11, 246, 11, 11, 24, 246, 11, 11, 11, 11, 5, 5, 11, 246, 11, 11
    db 11, 40, 246, 246, 246, 55, 11, 11, 11, 246, 11, 11, 11, 5, 0, 0
    db 11, 11, 11, 11, 0, 0, 5, 11, 5, 0, 0, 0, 11, 11, 11, 11
    db 0, 0, 0, 5, 11, 11, 11, 11, 11, 11, 11, 5, 0, 0, 0, 0
    db 5, 11, 11, 11, 0, 0, 0, 0, 0, 0, 0, 0, 11, 11, 5, 0
    db 0, 0, 0, 0, 0, 5, 11, 11, 11, 5, 0, 0, 0, 0, 0, 0
    db 0, 0, 5, 11, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

    // Published private snapshot pointers + valid flag, plus one spare word.
    p6_snapshot_state:
    fill    0x10, 0x00
