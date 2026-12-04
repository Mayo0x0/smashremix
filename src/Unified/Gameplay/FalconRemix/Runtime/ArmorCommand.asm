    falcon_armor_command_: // existing native command entry
        lw t0, 0x8(s2)
        ori t1, r0, 0x7
        bne t0, t1, falcon_armor_return_command_size
        nop
        lw t0, 0x24(s2)
        ori t1, r0, 0xe4
        beq t0, t1, falcon_armor_check_remix_flag
        nop
        ori t1, r0, 0xe5
        bne t0, t1, falcon_armor_return_command_size
        nop
    falcon_armor_check_remix_flag:
        lbu t0, 0xd(s2)
        sll t0, t0, 0x2
        lui t1, (K76Original12State.falcon >> 16)
        ori t1, t1, (K76Original12State.falcon & 0xFFFF)
        addu t1, t1, t0
        lw t1, 0x0(t1)
        beqz t1, falcon_armor_return_command_size
        nop
        lhu t0, 0x2(v0)
        sll t0, t0, 0x10
        sw t0, 0x7e8(s2)
    falcon_armor_return_command_size:
        ori t8, r0, 0x4
        jr ra
        nop
