scope K76FalconRemix {
    dive_velocity_scale_:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw a0, 0x28(sp)
        jal dive_native_start_
        nop
        sw v0, 0x24(sp)
        sw v1, 0x20(sp)
        swc1 f0, 0x1c(sp)
        swc1 f2, 0x18(sp)
        lw t0, 0x28(sp)
        lw t1, 0x84(t0)
        beqz t1, falcon_dive_scale_restore_registers
        nop
        lbu t2, 0xd(t1)
        sltiu t3, t2, 0x5
        beqz t3, falcon_dive_scale_restore_registers
        nop
        sll t3, t2, 0x2
        lui t4, (K76_DIVE_VELOCITY_SAVED >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_SAVED & 0xFFFF)
        addu t4, t4, t3
        sw r0, 0x0(t4)
        lw t5, 0x14c(t1)
        beqz t5, falcon_dive_scale_restore_registers
        nop
        lw t5, 0x8(t1)
        ori t6, r0, Character.id.FALCON
        bne t5, t6, falcon_dive_scale_restore_registers
        nop
        lbu t6, 0xd(t1)
        sll t6, t6, 0x2
        lui t5, (K76_FALCON_REMIX_MATCH_STATE >> 16)
        ori t5, t5, (K76_FALCON_REMIX_MATCH_STATE & 0xFFFF)
        addu t5, t5, t6
        lw t5, 0x0(t5)
        beqz t5, falcon_dive_scale_restore_registers
        nop
        lwc1 f4, 0x78(t0)
        lui at, (K76FalconDiveVelocity.limit >> 16)
        ori at, at, (K76FalconDiveVelocity.limit & 0xFFFF)
        lwc1 f6, 0x0(at)
        c.lt.s f4, f6
        bc1f falcon_dive_scale_restore_registers
        nop
        lui t4, (K76_DIVE_VELOCITY_OWNER >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_OWNER & 0xFFFF)
        addu t4, t4, t3
        sw t0, 0x0(t4)
        lw t5, 0x48(t1)
        lui t4, (K76_DIVE_VELOCITY_X >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_X & 0xFFFF)
        addu t4, t4, t3
        sw t5, 0x0(t4)
        lw t5, 0x4c(t1)
        lui t4, (K76_DIVE_VELOCITY_Y >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_Y & 0xFFFF)
        addu t4, t4, t3
        sw t5, 0x0(t4)
        lw t5, 0x50(t1)
        lui t4, (K76_DIVE_VELOCITY_Z >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_Z & 0xFFFF)
        addu t4, t4, t3
        sw t5, 0x0(t4)
        lui at, (K76FalconDiveVelocity.scale >> 16)
        ori at, at, (K76FalconDiveVelocity.scale & 0xFFFF)
        lwc1 f6, 0x0(at)
        lwc1 f4, 0x48(t1)
        mul.s f4, f4, f6
        swc1 f4, 0x48(t1)
        lwc1 f4, 0x4c(t1)
        mul.s f4, f4, f6
        swc1 f4, 0x4c(t1)
        lwc1 f4, 0x50(t1)
        mul.s f4, f4, f6
        swc1 f4, 0x50(t1)
        lui t4, (K76_DIVE_VELOCITY_SAVED >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_SAVED & 0xFFFF)
        addu t4, t4, t3
        ori t5, r0, 0x1
        sw t5, 0x0(t4)
    falcon_dive_scale_restore_registers:
        lw v0, 0x24(sp)
        lw v1, 0x20(sp)
        lwc1 f0, 0x1c(sp)
        lwc1 f2, 0x18(sp)
        lw ra, 0x2c(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - dive_velocity_scale_ != 0x15C {
        error "dive_velocity_scale_ recovered size changed"
    }

    // Preserve the original native Dive start prologue and continuation.
    dive_native_start_:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        j Global.native_entry.falcon.dive_start_resume
        nop
    if pc() - dive_native_start_ != 0x10 {
        error "dive_native_start_ recovered size changed"
    }

    // Restore the saved velocity only for the same owner in the original airborne state.
    dive_velocity_restore_:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw a0, 0x28(sp)
        jal dive_native_end_
        nop
        sw v0, 0x24(sp)
        sw v1, 0x20(sp)
        swc1 f0, 0x1c(sp)
        swc1 f2, 0x18(sp)
        lw t0, 0x28(sp)
        lw t1, 0x84(t0)
        beqz t1, falcon_dive_restore_velocity_restore_registers
        nop
        lbu t2, 0xd(t1)
        sltiu t3, t2, 0x5
        beqz t3, falcon_dive_restore_velocity_restore_registers
        nop
        sll t3, t2, 0x2
        lui t4, (K76_DIVE_VELOCITY_SAVED >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_SAVED & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        sw r0, 0x0(t4)
        beqz t5, falcon_dive_restore_velocity_restore_registers
        nop
        lui t4, (K76_DIVE_VELOCITY_OWNER >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_OWNER & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        bne t5, t0, falcon_dive_restore_velocity_restore_registers
        nop
        lw t5, 0x14c(t1)
        beqz t5, falcon_dive_restore_velocity_restore_registers
        nop
        lui t4, (K76_DIVE_VELOCITY_X >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_X & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        sw t5, 0x48(t1)
        lui t4, (K76_DIVE_VELOCITY_Y >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_Y & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        sw t5, 0x4c(t1)
        lui t4, (K76_DIVE_VELOCITY_Z >> 16)
        ori t4, t4, (K76_DIVE_VELOCITY_Z & 0xFFFF)
        addu t4, t4, t3
        lw t5, 0x0(t4)
        sw t5, 0x50(t1)
    falcon_dive_restore_velocity_restore_registers:
        lw v0, 0x24(sp)
        lw v1, 0x20(sp)
        lwc1 f0, 0x1c(sp)
        lwc1 f2, 0x18(sp)
        lw ra, 0x2c(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - dive_velocity_restore_ != 0xE0 {
        error "dive_velocity_restore_ recovered size changed"
    }

    // Preserve the native Dive ending prologue and continuation.
    dive_native_end_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j Global.native_entry.falcon.dive_end_resume
        nop
    if pc() - dive_native_end_ != 0x10 {
        error "dive_native_end_ recovered size changed"
    }

    // Captain Falcon parameter array: animation file, script offset/pointer, flags.
}
