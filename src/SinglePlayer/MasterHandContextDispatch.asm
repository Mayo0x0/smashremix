    mh_context_dispatch_:
        addiu t0, t0, -0x1
        bnez t0, boss_context_dispatch_from_table
        sll t1, t1, 0x2
        lui t0, 0x800a
        lbu t0, 0x4ae4(t0)
        addiu t0, t0, -0xc
        bnez t0, boss_context_dispatch_from_table
        nop
        addiu t1, t1, 0xc
    boss_context_dispatch_from_table:
        lui t0, (SinglePlayerModes.mh_context_dispatch_table >> 16)
        ori t0, t0, (SinglePlayerModes.mh_context_dispatch_table & 0xFFFF)
        addu t0, t0, t1
        lw t0, 0x0(t0)
        jr t0
        nop
