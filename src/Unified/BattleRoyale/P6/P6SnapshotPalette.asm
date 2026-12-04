    palette_p6_snapshot_:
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
    j PrivateStockheadResults.p6_snapshot_record_resume
    addiu sp, sp, 0x20

