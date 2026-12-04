// Battle Royale A9-page full ownership repair — B8/B9 variant, 2026-10-06.
//
// Owner hardware proved that executable A9 can still be corrupted after the
// data-only repair. The whole A9 ownership surface is therefore moved again,
// but NOT to the previously owner-failed B6/B7 build. B8/B9 were independently
// sentinel-tested under an explicit BA000 heap boundary through actual Tag Tug.
//
// Ownership split:
//   0x805B8000..0x805B8FFF = relocated A9 executable/read-only page
//   0x805B9000..0x805B9FFF = writable A9 state/workspace
//   0x805BA000              = global custom expansion boundary


scope PrivateMatchResults {
    // The native allocator now owns the boundary; historical reset writes retired.




    // Retarget every verified executable external J/JAL entry into retired A9.
    // old target 0x805A9C70 -> 0x805B8C70
    OS.patch_start(0x00066230, 0x80000000)
    j private_damage_owner_
    OS.patch_end()

    // old target 0x805A9000 -> 0x805B8000
    OS.patch_start(0x0015449C, 0x80000000)
    j results_column_position_
    nop
    OS.patch_end()

    // old target 0x805A9880 -> 0x805B8880
    OS.patch_start(0x001547D4, 0x80000000)
    j results_presentation_
    nop
    OS.patch_end()

    // old target 0x805A90C0 -> 0x805B80C0
    OS.patch_start(0x0015481C, 0x80000000)
    j results_ko_count_lookup_
    OS.patch_end()

    // old target 0x805A9428 -> 0x805B8428
    OS.patch_start(0x001553B8, 0x80000000)
    jal results_placement_lookup_
    OS.patch_end()

    // old target 0x805A9428 -> 0x805B8428
    OS.patch_start(0x001553E4, 0x80000000)
    jal results_placement_lookup_
    OS.patch_end()

    // old target 0x805A9368 -> 0x805B8368
    OS.patch_start(0x001553F8, 0x80000000)
    jal results_position_sprite_
    OS.patch_end()

    // old target 0x805A921C -> 0x805B821C
    OS.patch_start(0x00155400, 0x80000000)
    j results_sprite_scale_gate_
    addiu s0, s0, 1
    OS.patch_end()

    // old target 0x805A9280 -> 0x805B8280
    OS.patch_start(0x0015540C, 0x80000000)
    j results_draw_extra_players_
    nop
    OS.patch_end()

    // old target 0x805A9610 -> 0x805B8610
    OS.patch_start(0x00155470, 0x80000000)
    jal results_title_selection_
    OS.patch_end()

    // old target 0x805A9540 -> 0x805B8540
    OS.patch_start(0x0015548C, 0x80000000)
    jal native_results_gate_1_
    OS.patch_end()

    // old target 0x805A9580 -> 0x805B8580
    OS.patch_start(0x001554C4, 0x80000000)
    jal native_results_gate_3_
    OS.patch_end()

    // old target 0x805A9540 -> 0x805B8540
    OS.patch_start(0x0015573C, 0x80000000)
    jal native_results_gate_1_
    OS.patch_end()

    // old target 0x805A9B00 -> 0x805B8B00
    OS.patch_start(0x00156720, 0x80000000)
    jal native_results_gate_4_
    OS.patch_end()

    // old target 0x805A95A0 -> 0x805B85A0
    OS.patch_start(0x00156778, 0x80000000)
    jal results_object_callback_
    OS.patch_end()

    // old target 0x805A95A0 -> 0x805B85A0
    OS.patch_start(0x0015678C, 0x80000000)
    jal results_object_callback_
    OS.patch_end()

    // old target 0x805A95A0 -> 0x805B85A0
    OS.patch_start(0x001567A0, 0x80000000)
    jal results_object_callback_
    OS.patch_end()

    // old target 0x805A95A0 -> 0x805B85A0
    OS.patch_start(0x001567B4, 0x80000000)
    jal results_object_callback_
    OS.patch_end()

    // old target 0x805A9520 -> 0x805B8520

    // old target 0x805A9A00 -> 0x805B8A00

    // old target 0x805A9CE0 -> 0x805B8CE0

    // old target 0x805A9CB0 -> 0x805B8CB0

    // old target 0x805A90C0 -> 0x805B80C0

    // old target 0x805A90C0 -> 0x805B80C0

    // Retarget verified external absolute A9 constructions.
    // old target 0x805A9700 -> 0x805B8700

    // old target 0x805A9EF0 -> 0x805B9EF0

    // Retire the entire old mixed-use A9 page.

    // Relocated executable/read-only image; relative branches preserve layout.
}
