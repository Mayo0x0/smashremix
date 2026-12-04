scope K76Original12MovementRecovery {
    // a0 = fighter record; a2/a3 = float bit patterns for air acceleration and speed.
    // Read the character/port Remix flag; skip non-original fighters and Falcon.
    // Falcon receives the corresponding attribute scaling in the copy path below.
    movement_scaling_hook_:
        lw t0, 0x8(a0)
        sltiu t1, t0, Character.id.BOSS
        beqz t1, resume_native_air_movement
        nop
        ori t1, r0, Character.id.FALCON
        beq t0, t1, resume_native_air_movement
        nop
        sll t2, t0, 0x2
        lui t1, (K76Original12Multipliers.match_flags >> 16)
        ori t1, t1, (K76Original12Multipliers.match_flags & 0xFFFF)
        addu t1, t1, t2
        lw t1, 0x0(t1)
        lbu t2, 0xd(a0)
        sll t2, t2, 0x2
        addu t1, t1, t2
        lw t1, 0x0(t1)
        beqz t1, resume_native_air_movement
        nop
        mtc1 a2, f0
        lui at, (K76Original12Multipliers.air_acceleration >> 16)
        ori at, at, (K76Original12Multipliers.air_acceleration & 0xFFFF)
        lwc1 f2, 0x0(at)
        mul.s f0, f0, f2
        mfc1 a2, f0
        mtc1 a3, f0
        lui at, (K76Original12Multipliers.max_air_speed >> 16)
        ori at, at, (K76Original12Multipliers.max_air_speed & 0xFFFF)
        lwc1 f2, 0x0(at)
        mul.s f0, f0, f2
        mfc1 a3, f0
    resume_native_air_movement:
        j Global.native.air_horizontal_velocity_
        nop
    if pc() - movement_scaling_hook_ != 0x80 {
        error "movement_scaling_hook_ recovered size changed"
    }

    // Existing jump scaling and Falcon attribute copy and scaling.
    // s0 = fighter record; f6 = pending vertical speed.
    // Scale the jump only if this character/port has its Remix setting enabled.
    // For Falcon, copy the 0x350-byte attribute block once per destination, then
    // scale the two air fields and publish the destination pointer.
    // Preserve the historical destination allocation; it is part of exact K76.
    jump_and_falcon_attributes_:
        addiu sp, sp, -0x30
        sw t0, 0x0(sp)
        sw t1, 0x4(sp)
        sw t2, 0x8(sp)
        sw t3, 0xc(sp)
        sw t4, 0x10(sp)
        sw t5, 0x14(sp)
        sw t6, 0x18(sp)
        sw at, 0x1c(sp)
        swc1 f2, 0x20(sp)
        swc1 f4, 0x24(sp)
        lw t0, 0x8(s0)
        sltiu t1, t0, Character.id.BOSS
        beqz t1, restore_jump_hook_registers
        nop
        sll t2, t0, 0x2
        lui t1, (K76Original12Multipliers.match_flags >> 16)
        ori t1, t1, (K76Original12Multipliers.match_flags & 0xFFFF)
        addu t1, t1, t2
        lw t1, 0x0(t1)
        lbu t2, 0xd(s0)
        sll t2, t2, 0x2
        addu t1, t1, t2
        lw t1, 0x0(t1)
        beqz t1, restore_jump_hook_registers
        nop
        lui at, (K76Original12Multipliers.jump_speed >> 16)
        ori at, at, (K76Original12Multipliers.jump_speed & 0xFFFF)
        lwc1 f2, 0x0(at)
        mul.s f6, f6, f2
        ori t1, r0, Character.id.FALCON
        bne t0, t1, restore_jump_hook_registers
        nop
        lbu t2, 0xd(s0)
        sll t2, t2, 0x2
        lui t3, (K76FalconAttributeDestinations.extended_port_destinations >> 16)
        ori t3, t3, (K76FalconAttributeDestinations.extended_port_destinations & 0xFFFF)
        addu t3, t3, t2
        lw t4, 0x0(t3)
        lw t5, 0x9c8(s0)
        beq t5, t4, restore_jump_hook_registers
        nop
        or t3, t4, r0
        or t6, t5, r0
        addiu t2, t5, K76FalconAttributeDestinations.STRIDE
    copy_falcon_attribute_word:
        lw t0, 0x0(t6)
        sw t0, 0x0(t3)
        addiu t6, t6, 0x4
        addiu t3, t3, 0x4
        bne t6, t2, copy_falcon_attribute_word
        nop
        lui at, (K76Original12Multipliers.air_acceleration >> 16)
        ori at, at, (K76Original12Multipliers.air_acceleration & 0xFFFF)
        lwc1 f2, 0x0(at)
        lwc1 f4, 0x4c(t4)
        mul.s f4, f4, f2
        swc1 f4, 0x4c(t4)
        lui at, (K76Original12Multipliers.max_air_speed >> 16)
        ori at, at, (K76Original12Multipliers.max_air_speed & 0xFFFF)
        lwc1 f2, 0x0(at)
        lwc1 f4, 0x50(t4)
        mul.s f4, f4, f2
        swc1 f4, 0x50(t4)
        sw t4, 0x9c8(s0)
    restore_jump_hook_registers:
        lwc1 f4, 0x24(sp)
        lwc1 f2, 0x20(sp)
        lw at, 0x1c(sp)
        lw t6, 0x18(sp)
        lw t5, 0x14(sp)
        lw t4, 0x10(sp)
        lw t3, 0xc(sp)
        lw t2, 0x8(sp)
        lw t1, 0x4(sp)
        lw t0, 0x0(sp)
        addiu sp, sp, 0x30
        swc1 f6, 0x4c(s0)
        lw t7, 0x30(sp)
        j Global.native_entry.fighter.jump_attribute_resume
        nop
    if pc() - jump_and_falcon_attributes_ != 0x13C {
        error "jump_and_falcon_attributes_ recovered size changed"
    }

    // Existing additional jump calculation multiplier.
    // Reproduce the native calculation into f10, then apply the enabled jump multiplier.
    // Preserve t0/t1/at/f2 and resume the original calculation path.
    jump_calculation_hook_:
        add.s f6, f18, f4
        mul.s f10, f8, f6
        sw t0, 0x0(sp)
        sw t1, 0x4(sp)
        sw at, 0x8(sp)
        swc1 f2, 0xc(sp)
        lw t0, 0x8(s0)
        sltiu t1, t0, Character.id.BOSS
        beqz t1, restore_jump_calculation_registers
        nop
        sll at, t0, 0x2
        lui t1, (K76Original12Multipliers.match_flags >> 16)
        ori t1, t1, (K76Original12Multipliers.match_flags & 0xFFFF)
        addu t1, t1, at
        lw t1, 0x0(t1)
        lbu at, 0xd(s0)
        sll at, at, 0x2
        addu t1, t1, at
        lw t1, 0x0(t1)
        beqz t1, restore_jump_calculation_registers
        nop
        lui at, (K76Original12Multipliers.jump_speed >> 16)
        ori at, at, (K76Original12Multipliers.jump_speed & 0xFFFF)
        lwc1 f2, 0x0(at)
        mul.s f10, f10, f2
    restore_jump_calculation_registers:
        lwc1 f2, 0xc(sp)
        lw at, 0x8(sp)
        lw t1, 0x4(sp)
        lw t0, 0x0(sp)
        j Global.native_entry.fighter.jump_calculation_resume
        nop
    if pc() - jump_calculation_hook_ != 0x7C {
        error "jump_calculation_hook_ recovered size changed"
    }

    // Falcon Kick guard and physics belong to K76FalconRemix.

}
