    // Apply the original flag setter with the boss-specific bit when appropriate.
    scope mh_set_fighter_flag_: {
        beqz a0, _normal
        nop
        lw t0, 0x8(a0)
        ori t1, r0, 0xc
        bne t0, t1, _normal
        nop
        OS.read_byte(Global.current_screen, t0)
        ori t1, r0, 0x1
        bne t0, t1, _set_boss_bit
        nop
        lbu t0, 0x23(a0)
        bnez t0, _normal
        nop
        _set_boss_bit:
        ori t0, a1, 0x8
        sb t0, 0x193(a0)
        jr ra
        nop
        _normal:
        sb a1, 0x193(a0)
        jr ra
        nop
    }
    if pc() - mh_set_fighter_flag_ != 0x54 {
        error "K76 mh_set_fighter_flag_ size mismatch"
    }

    // Find the fighter by port; skip the native fighter cleanup for a Master Hand.
    scope mh_skip_normal_fighter_cleanup_: {
        OS.read_word(Global.p_struct_head, t3)
        _find_port:
        beqz t3, _native_cleanup
        nop
        lbu t4, 0xd(t3)
        beq t4, t6, _found
        nop
        b _find_port
        lw t3, 0x0(t3)
        _found:
        lw t4, 0x8(t3)
        ori t5, r0, 0xc
        beq t4, t5, _skip_cleanup
        nop
        _native_cleanup:
        jal Global.native_entry.boss.knockout_cleanup_call
        lw a0, 0x84(t1)
        j Global.native_entry.boss.knockout_cleanup_resume
        nop
        _skip_cleanup:
        j Global.native_entry.boss.knockout_cleanup_resume
        nop
    }
    if pc() - mh_skip_normal_fighter_cleanup_ != 0x4C {
        error "K76 mh_skip_normal_fighter_cleanup_ size mismatch"
    }

