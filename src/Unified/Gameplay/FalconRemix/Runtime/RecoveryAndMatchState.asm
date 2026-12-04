    raptor_recovery_interrupt_:
        addiu sp, sp, -0x30
        sw ra, 0x14(sp)
        sw a0, 0x18(sp)
        beqz a0, raptor_recovery_interrupt_restore_frame
        nop
        lw t0, 0x84(a0)
        beqz t0, raptor_recovery_interrupt_restore_frame
        nop
        lw t1, 0x24(t0)
        ori at, r0, 0xf3
        bne t1, at, raptor_recovery_interrupt_restore_frame
        nop
        jal private_state_for_fighter_
        nop
        beqz v0, raptor_recovery_interrupt_restore_frame
        nop
        lw t2, 0x8(v0)
        slti at, t2, 0x7
        bnez at, raptor_recovery_interrupt_restore_frame
        nop
        lw a0, 0x18(sp)
        lw t0, 0x84(a0)
        lw t1, 0x14c(t0)
        bnez t1, raptor_recovery_interrupt_call_native_checks
        nop
        lhu t2, 0x1be(t0)
        andi at, t2, Joypad.A
        bnez at, raptor_recovery_interrupt_check_input
        nop
        or a0, t0, r0
        jal Global.native.check_jump_
        nop
        beqz v0, raptor_recovery_interrupt_restore_frame
        nop
    raptor_recovery_interrupt_check_input:
        lw a0, 0x18(sp)
        lw t0, 0x84(a0)
        lhu t2, 0x1be(t0)
        sh t2, 0x20(sp)
        andi t3, t2, 0x800f
        sh t3, 0x1be(t0)
        jal Global.native_entry.falcon.recovery_interrupt_native_call
        nop
        lw a0, 0x18(sp)
        lw t0, 0x84(a0)
        lhu t2, 0x20(sp)
        sh t2, 0x1be(t0)
        b raptor_recovery_interrupt_read_resulting_action
        nop
    raptor_recovery_interrupt_call_native_checks:
        lw a0, 0x18(sp)
        jal Global.native.check_aerial_attack_input_
        nop
        bnez v0, raptor_recovery_interrupt_read_resulting_action
        nop
        lw a0, 0x18(sp)
        jal Global.native.check_aerial_jump_interrupt_
        nop
    raptor_recovery_interrupt_read_resulting_action:
        lw a0, 0x18(sp)
        lw t0, 0x84(a0)
        beqz t0, raptor_recovery_interrupt_restore_frame
        nop
        lw t1, 0x24(t0)
        ori at, r0, 0xf3
        beq t1, at, raptor_recovery_interrupt_restore_frame
        nop
        addiu a1, r0, 0x11
        jal set_private_action_state_
        or a2, r0, r0
    raptor_recovery_interrupt_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - raptor_recovery_interrupt_ != 0x118 {
        error "raptor_recovery_interrupt_ recovered size changed"
    }

