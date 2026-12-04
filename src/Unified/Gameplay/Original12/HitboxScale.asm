        // Original size, scale and hitbox calculation.
        change_hitbox_size_:
        addiu sp, sp, -0x10
        sw at, 0x0(sp)
        sw t0, 0x4(sp)
        sw t1, 0x8(sp)
        sw t2, 0xc(sp)
        lw t0, 0x8(s1)
        sltiu t1, t0, 0xc
        beqz t1, _restore_hitbox_registers
        or at, t0, r0
        sll t2, t0, 0x2
        lui t1, (K76Original12Multipliers.match_flags >> 16)
        ori t1, t1, (K76Original12Multipliers.match_flags & 0xFFFF)
        addu t1, t1, t2
        lw t1, 0x0(t1)
        lbu t2, 0xd(s1)
        sll t2, t2, 0x2
        addu t1, t1, t2
        lw t1, 0x0(t1)
        beqz t1, _restore_hitbox_registers
        nop
        lw t0, 0x24(s1)
        ori t1, r0, 0x7
        bne at, t1, _check_original_special
        nop
        ori t1, r0, 0xe4
        beq t0, t1, _scale_120
        ori t1, r0, 0xe5
        beq t0, t1, _scale_120
        ori t1, r0, 0xeb
        beq t0, t1, _double_size
        ori t1, r0, 0xee
        beq t0, t1, _double_size
        nop
        _check_original_special:
        ori t1, r0, 0xca
        beq t0, t1, _scale_115
        ori t1, r0, 0xcb
        beq t0, t1, _scale_115
        ori t1, r0, 0xcc
        beq t0, t1, _scale_115
        ori t1, r0, 0xcd
        beq t0, t1, _scale_115
        ori t1, r0, 0xce
        beq t0, t1, _scale_115
        ori t1, r0, 0xcf
        beq t0, t1, _scale_115
        ori t1, r0, 0xd0
        beq t0, t1, _scale_115
        nop
        ori t1, r0, 0xbe
        sltu t2, t0, t1
        bnez t2, _check_falcon_actions
        ori t1, r0, 0xd5
        sltu t2, t1, t0
        beqz t2, _scale_105
        nop
        _check_falcon_actions:
        ori t1, r0, 0x7
        bne at, t1, _restore_hitbox_registers
        nop
        ori t1, r0, 0xdc
        sltu t2, t0, t1
        bnez t2, _restore_hitbox_registers
        ori t1, r0, 0xdf
        sltu t2, t1, t0
        beqz t2, _scale_105
        nop
        b _restore_hitbox_registers
        nop
        _double_size:
        mfc1 t2, f16
        sll t2, t2, 0x1
        b _restore_hitbox_registers
        mtc1 t2, f16
        _scale_120:
        mfc1 t2, f16
        ori t1, r0, 0x78
        multu t2, t1
        mflo t2
        addiu t2, t2, 0x32
        ori t1, r0, 0x64
        divu t2, t1
        mflo t2
        b _restore_hitbox_registers
        mtc1 t2, f16
        _scale_115:
        mfc1 t2, f16
        ori t1, r0, 0x73
        multu t2, t1
        mflo t2
        addiu t2, t2, 0x32
        ori t1, r0, 0x64
        divu t2, t1
        mflo t2
        b _restore_hitbox_registers
        mtc1 t2, f16
        _scale_105:
        mfc1 t2, f16
        ori t1, r0, 0x69
        multu t2, t1
        mflo t2
        addiu t2, t2, 0x32
        ori t1, r0, 0x64
        divu t2, t1
        mflo t2
        b _restore_hitbox_registers
        mtc1 t2, f16
        _restore_hitbox_registers:
        lw t2, 0xc(sp)
        lw t1, 0x8(sp)
        lw t0, 0x4(sp)
        lw at, 0x0(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
        if pc() - change_hitbox_size_ != 0x1B0 {
        error "change_hitbox_size_ recovered size changed"
        }

