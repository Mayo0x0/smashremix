    p6_results_scale_helper_and_constants:
    lui     t0, (VersusModeState.br_mode_flag >> 16)
    ori     t0, t0, (VersusModeState.br_mode_flag & 0xFFFF)
    lw      t0, 0x0000(t0)
    beqz    t0, _scale_native
    nop
    sll     t0, a0, 2
    lui     t1, ((PrivateStockheadResults.results_x_scale_constants) >> 16)
    ori     t1, t1, ((PrivateStockheadResults.results_x_scale_constants) & 0xFFFF)
    addu    t1, t1, t0
    lwc1    f0, 0x0000(t1)
    jr      ra
    nop
_scale_native:
    j       Global.native_entry.results.get_column_x
    nop
    nop
    nop

    // P1-P6 BR Results scale constants (read-only).
    results_x_scale_constants: // original emitted word; overlapping legacy references preserved
    float32 79.0, 111.0, 143.0, 175.0
    results_y_scale_constants: // original emitted word; overlapping legacy references preserved
    float32 45.0, 53.0, 45.0, 53.0
    fill 0x60, 0 // existing zero gap between resident routines

    // -----------------------------------------------------------------
    // p6_stockhead_snapshot_builder: relocated exact RC9 semantics at 0x805B4300.
    // Readable source form; exact promoted-release binary parity is enforced by the
    // deterministic build/hash gate.
    // -----------------------------------------------------------------
        p6_stockhead_snapshot_builder:
    // Mirror P5 B8 snapshot frame depth (0x28) with independent P6 B4 data.
    addiu   sp, sp, -0x28
    sw      t0, 0x0000(sp)
    sw      t1, 0x0004(sp)
    sw      t2, 0x0008(sp)
    sw      t3, 0x000C(sp)
    sw      t4, 0x0010(sp)
    sw      t5, 0x0014(sp)
    sw      t6, 0x0018(sp)
    sw      t7, 0x001C(sp)

    // Snapshot only while Battle Royale is active.
    lui     t0, (VersusModeState.br_mode_flag >> 16)
    ori     t0, t0, (VersusModeState.br_mode_flag & 0xFFFF)
    lw      t0, 0x0000(t0)
    beqz    t0, _snapshot_exit
    nop

    // Published true-P6 FTStruct.
    lui     t1, (K76PrivateP6State.fighter >> 16)
    ori     t1, t1, (K76PrivateP6State.fighter & 0xFFFF)
    lw      t1, 0x0000(t1)
    beqz    t1, _snapshot_exit
    lui     t2, ((K76PrivateP6State.fighter_ready + 0x8000) >> 16)         // safe branch delay slot, even if FT is null
    lw t2, K76PrivateP6State.fighter_ready & 0xFFFF(t2)
    addiu t3, r0, 1
    bne     t2, t3, _snapshot_exit
    nop

    // Follow P6 stockhead/resource ownership chain defensively.
    lw      t4, 0x09C8(t1)
    beqz    t4, _snapshot_exit
    nop
    lw      t4, 0x0340(t4)
    beqz    t4, _snapshot_exit
    nop
    lw      t5, 0x0000(t4)
    beqz    t5, _snapshot_exit
    nop
    lw      t6, 0x0004(t4)
    beqz    t6, _snapshot_exit
    nop
    j PrivateCostumePalette.palette_p6_snapshot_
    nop
    p6_snapshot_record_resume:
    addu    t6, t6, t2
    lw      t6, 0x0000(t6)
    beqz    t6, _snapshot_exit
    addiu   t1, r0, 1     // branch delay: register-only, safe on a missing palette

    // P5-style direct jump into the validation/copy helper block.
    // This changes no allocation, helper frame, field access or copy size.
    // Execute the first sprite read ONLY on the resource-present path.
    j       p6_snapshot_copy_helper_
    lhu     t0, 0x0028(t5)
    p6_snapshot_copy_helper_:
    bne     t0, t1, _snapshot_clear
    nop
    lbu     t0, 0x0030(t5)
    addiu   t1, r0, 2
    bne     t0, t1, _snapshot_clear
    nop
    lbu     t0, 0x0031(t5)
    bnez    t0, _snapshot_clear
    nop
    lhu     t0, 0x0004(t5)
    beqz    t0, _snapshot_clear
    nop
    sltiu   t1, t0, 0x11
    beqz    t1, _snapshot_clear
    nop
    lhu     t0, 0x002C(t5)
    beqz    t0, _snapshot_clear
    nop
    sltiu   t1, t0, 0x11
    beqz    t1, _snapshot_clear
    nop
    lw      t4, 0x0034(t5)
    beqz    t4, _snapshot_clear
    nop
    lw      t0, 0x0008(t4)
    beqz    t0, _snapshot_clear
    nop

    // Copy sprite (0x44 bytes / 17 words).
    lui     t1, (PrivateStockheadResults.p6_snapshot_sprite >> 16)
    ori     t1, t1, (PrivateStockheadResults.p6_snapshot_sprite & 0xFFFF)
    addiu   t2, t5, 0
    addiu   t3, r0, 0x11
_copy_sprite:
    lw      t7, 0x0000(t2)
    sw      t7, 0x0000(t1)
    addiu   t2, t2, 4
    addiu   t1, t1, 4
    addiu   t3, t3, -1
    bnez    t3, _copy_sprite
    nop

    // Copy bitmap descriptor (0x10 bytes / 4 words).
    lui     t1, (PrivateStockheadResults.p6_snapshot_bitmap >> 16)
    ori     t1, t1, (PrivateStockheadResults.p6_snapshot_bitmap & 0xFFFF)
    addiu   t2, t4, 0
    addiu   t3, r0, 4
_copy_bitmap:
    lw      t7, 0x0000(t2)
    sw      t7, 0x0000(t1)
    addiu   t2, t2, 4
    addiu   t1, t1, 4
    addiu   t3, t3, -1
    bnez    t3, _copy_bitmap
    nop

    // Copy palette (0x20 bytes / 8 words).
    lui     t1, (PrivateStockheadResults.p6_snapshot_palette >> 16)
    ori     t1, t1, (PrivateStockheadResults.p6_snapshot_palette & 0xFFFF)
    addiu   t2, t6, 0
    addiu   t3, r0, 8
_copy_palette:
    lw      t7, 0x0000(t2)
    sw      t7, 0x0000(t1)
    addiu   t2, t2, 4
    addiu   t1, t1, 4
    addiu   t3, t3, -1
    bnez    t3, _copy_palette
    nop

    // Copy IA8 pixels (0x80 bytes / 32 words).
    lw      t2, 0x0008(t4)
    lui     t1, (PrivateStockheadResults.p6_snapshot_pixels >> 16)
    ori     t1, t1, (PrivateStockheadResults.p6_snapshot_pixels & 0xFFFF)
    addiu   t3, r0, 0x20
_copy_pixels:
    lw      t7, 0x0000(t2)
    sw      t7, 0x0000(t1)
    addiu   t2, t2, 4
    addiu   t1, t1, 4
    addiu   t3, t3, -1
    bnez    t3, _copy_pixels
    nop

    // Rebuild copied sprite/bitmap pointers to the private B5 data page.
    lui     t1, (PrivateStockheadResults.p6_snapshot_sprite >> 16)
    ori     t1, t1, (PrivateStockheadResults.p6_snapshot_sprite & 0xFFFF)
    lui     t7, 0x3F80
    sw      t7, 0x0008(t1)
    sw      t7, 0x000C(t1)
    lui     t7, (PrivateStockheadResults.p6_snapshot_palette >> 16)
    ori     t7, t7, (PrivateStockheadResults.p6_snapshot_palette & 0xFFFF)
    sw      t7, 0x0020(t1)
    lui     t7, (PrivateStockheadResults.p6_snapshot_bitmap >> 16)
    ori     t7, t7, (PrivateStockheadResults.p6_snapshot_bitmap & 0xFFFF)
    sw      t7, 0x0034(t1)
    lui     t1, (PrivateStockheadResults.p6_snapshot_bitmap >> 16)
    ori     t1, t1, (PrivateStockheadResults.p6_snapshot_bitmap & 0xFFFF)
    lui     t7, (PrivateStockheadResults.p6_snapshot_pixels >> 16)
    ori     t7, t7, (PrivateStockheadResults.p6_snapshot_pixels & 0xFFFF)
    sw      t7, 0x0008(t1)

    // Publish valid private snapshot pointers/state.
    lui     t1, (PrivateStockheadResults.p6_snapshot_state >> 16)
    ori     t1, t1, (PrivateStockheadResults.p6_snapshot_state & 0xFFFF)
    lui     t7, (PrivateStockheadResults.p6_snapshot_sprite >> 16)
    ori     t7, t7, (PrivateStockheadResults.p6_snapshot_sprite & 0xFFFF)
    sw      t7, 0x0000(t1)
    lui     t7, (PrivateStockheadResults.p6_snapshot_palette >> 16)
    ori     t7, t7, (PrivateStockheadResults.p6_snapshot_palette & 0xFFFF)
    sw      t7, 0x0004(t1)
    addiu   t7, r0, 1
    sw      t7, 0x0008(t1)
    b       _snapshot_exit
    nop

_snapshot_clear:
    // Phase 10: EXACT P5 B8 two-class failure lifecycle.
    // P5 early missing owner/FT/resource checks return without erasing its
    // last valid Results copy; only malformed bitmap/palette validation
    // enters the clear path, which zeros published pointers and valid flag.
    // Same P6-private ownership and no additional wrapper/procedure.
    lui     t1, (PrivateStockheadResults.p6_snapshot_state >> 16)
    ori     t1, t1, (PrivateStockheadResults.p6_snapshot_state & 0xFFFF)
    sw      r0, 0x0000(t1)
    sw      r0, 0x0004(t1)
    sw      r0, 0x0008(t1)

_snapshot_exit:
    lw      t0, 0x0000(sp)
    lw      t1, 0x0004(sp)
    lw      t2, 0x0008(sp)
    lw      t3, 0x000C(sp)
    lw      t4, 0x0010(sp)
    lw      t5, 0x0014(sp)
    lw      t6, 0x0018(sp)
    lw      t7, 0x001C(sp)
    addiu   sp, sp, 0x28
    // Phase 7: P6 follows P5 from the SAME callback event.
    // Resume P5's original 805B3D00 continuation after both private copies.
    j       K76NativeMatchHistory.private_hud_check_stack_store_port
    nop
    fill 0x8, 0 // existing zero gap between resident routines

