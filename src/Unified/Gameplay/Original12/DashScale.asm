        lw t0, 0x8(v0)
        sltiu t1, t0, 0xc
        beqz t1, _return_dash
        nop
        sll t2, t0, 0x2
        lui t1, (K76Original12Multipliers.match_flags >> 16)
        ori t1, t1, (K76Original12Multipliers.match_flags & 0xFFFF)
        addu t1, t1, t2
        lw t1, 0x0(t1)
        lbu t2, 0xd(v0)
        sll t2, t2, 0x2
        addu t1, t1, t2
        lw t1, 0x0(t1)
        beqz t1, _return_dash
        nop
        lui t0, (K76Original12Multipliers.initial_dash_speed >> 16)
        ori t0, t0, (K76Original12Multipliers.initial_dash_speed & 0xFFFF)
        lwc1 f2, 0x0(t0)
        mul.s f4, f4, f2
