    p5_snapshot_copy_:
    lhu t0, 0x28(t5)
    addiu t1, r0, 0x1
    bne t0, t1, p5_snapshot_clear_
    nop
    lbu t0, 0x30(t5)
    addiu t1, r0, 0x2
    bne t0, t1, p5_snapshot_clear_
    nop
    lbu t0, 0x31(t5)
    bnez t0, p5_snapshot_clear_
    nop
    lhu t0, 0x4(t5)
    beqz t0, p5_snapshot_clear_
    nop
    sltiu t1, t0, 0x11
    beqz t1, p5_snapshot_clear_
    nop
    lhu t0, 0x2c(t5)
    beqz t0, p5_snapshot_clear_
    nop
    sltiu t1, t0, 0x11
    beqz t1, p5_snapshot_clear_
    nop
    lw t4, 0x34(t5)
    beqz t4, p5_snapshot_clear_
    nop
    lw t0, 0x8(t4)
    beqz t0, p5_snapshot_clear_
    nop
    lui t1, (p5_results_snapshot_sprite >> 16)
    ori t1, t1, (p5_results_snapshot_sprite & 0xFFFF)
    or t2, t5, r0
    addiu t3, r0, 0x11
    private_results_snapshot_copy_sprite_loop:
    lw t7, 0x0(t2)
    sw t7, 0x0(t1)
    addiu t2, t2, 0x4
    addiu t1, t1, 0x4
    addiu t3, t3, -0x1
    bnez t3, private_results_snapshot_copy_sprite_loop
    nop
    lui t1, (p5_results_snapshot_bitmap >> 16)
    ori t1, t1, (p5_results_snapshot_bitmap & 0xFFFF)
    or t2, t4, r0
    addiu t3, r0, 0x4
    private_results_snapshot_copy_bitmap_loop:
    lw t7, 0x0(t2)
    sw t7, 0x0(t1)
    addiu t2, t2, 0x4
    addiu t1, t1, 0x4
    addiu t3, t3, -0x1
    bnez t3, private_results_snapshot_copy_bitmap_loop
    nop
    lui t1, (p5_results_snapshot_palette >> 16)
    ori t1, t1, (p5_results_snapshot_palette & 0xFFFF)
    or t2, t6, r0
    addiu t3, r0, 0x8
    private_results_snapshot_copy_palette_loop:
    lw t7, 0x0(t2)
    sw t7, 0x0(t1)
    addiu t2, t2, 0x4
    addiu t1, t1, 0x4
    addiu t3, t3, -0x1
    bnez t3, private_results_snapshot_copy_palette_loop
    nop
    lw t2, 0x8(t4)
    lui t1, (p5_results_snapshot_pixels >> 16)
    ori t1, t1, (p5_results_snapshot_pixels & 0xFFFF)
    addiu t3, r0, 0x20
    private_results_snapshot_copy_pixels_loop:
    lw t7, 0x0(t2)
    sw t7, 0x0(t1)
    addiu t2, t2, 0x4
    addiu t1, t1, 0x4
    addiu t3, t3, -0x1
    bnez t3, private_results_snapshot_copy_pixels_loop
    nop
    lui t1, (p5_results_snapshot_sprite >> 16)
    ori t1, t1, (p5_results_snapshot_sprite & 0xFFFF)
    lui t7, 0x3f80
    sw t7, 0x8(t1)
    sw t7, 0xc(t1)
    lui t7, (p5_results_snapshot_palette >> 16)
    ori t7, t7, (p5_results_snapshot_palette & 0xFFFF)
    sw t7, 0x20(t1)
    lui t7, (p5_results_snapshot_bitmap >> 16)
    ori t7, t7, (p5_results_snapshot_bitmap & 0xFFFF)
    sw t7, 0x34(t1)
    lui t1, (p5_results_snapshot_bitmap >> 16)
    ori t1, t1, (p5_results_snapshot_bitmap & 0xFFFF)
    lui t7, (p5_results_snapshot_pixels >> 16)
    ori t7, t7, (p5_results_snapshot_pixels & 0xFFFF)
    sw t7, 0x8(t1)
    lui t1, (p5_results_snapshot_state >> 16)
    ori t1, t1, (p5_results_snapshot_state & 0xFFFF)
    lui t7, (p5_results_snapshot_sprite >> 16)
    ori t7, t7, (p5_results_snapshot_sprite & 0xFFFF)
    sw t7, 0x0(t1)
    lui t7, (p5_results_snapshot_palette >> 16)
    ori t7, t7, (p5_results_snapshot_palette & 0xFFFF)
    sw t7, 0x4(t1)
    addiu t7, r0, 0x1
    sw t7, 0x8(t1)
    j snapshot_restore_
    nop
    p5_snapshot_clear_:
    lui t1, (p5_results_snapshot_state >> 16)
    ori t1, t1, (p5_results_snapshot_state & 0xFFFF)
    sw r0, 0x0(t1)
    sw r0, 0x4(t1)
    sw r0, 0x8(t1)
    j snapshot_restore_
    if pc() - private_results_resident_start != 0xEAC {
        error "A9 page extent changed"
    }
