scope K76NativeMatchHistory {
    p5_port_identity_and_stockhead_layout_:
        lw t8, 0x44(sp)
        addiu t9, r0, 0x4
        bne t8, t9, p5_identity_resume_angle_hook
        nop
        sb t9, 0xc(v0)
    p5_identity_resume_angle_hook:
        lw at, 0x4(sp)
        j Knockback.randomize_angles_.knockback_restore_saved_registers
    p5_stockhead_layout_entry:
        lui t0, 0x8013
        addiu t0, t0, 0x1598
        lui t1, ((K76BRHudOffsets.native_stockhead_x_delta + 0x8000) >> 16)
        addiu t1, t1, (K76BRHudOffsets.native_stockhead_x_delta & 0xFFFF)
        addiu t2, r0, 0x4
    p5_stockhead_layout_resolve_slot:
        j BRClosedNativeHudSlotsFinal.br_hud_native_slot_resolve_
        nop
        stockhead_layout_apply_x_offset:
        lwc1 f0, 0x58(t3)
        lwc1 f2, 0x0(t1)
        add.s f0, f0, f2
        swc1 f0, 0x58(t3)
        addiu t1, t1, 0x4
        addiu t2, t2, -0x1
        bnez t2, p5_stockhead_layout_resolve_slot
        addiu t0, t0, 0x6c
        stockhead_layout_position_private_sprite:
        lw t3, 0x60(t0)
        lw t3, 0x74(t3)
        lw t5, -0x150(t0)
        lw t5, 0x74(t5)
        lwc1 f0, 0x58(t5)
        lui t4, 0x4380
        mtc1 t4, f2
        nop
        add.s f0, f0, f2
        swc1 f0, 0x58(t3)
        lwc1 f0, 0x5c(t5)
        swc1 f0, 0x5c(t3)
        jr ra
        nop
    if pc() - p5_port_identity_and_stockhead_layout_ != 0x90 {
        error "p5_port_identity_and_stockhead_layout_ recovered size changed"
    }

    // Choose original Tag Team or Tag Tug title resource offsets.
}
