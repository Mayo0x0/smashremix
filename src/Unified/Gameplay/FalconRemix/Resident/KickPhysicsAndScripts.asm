scope K76FalconRemix {
    scope KickData {
        speed_scale:; float32 1.3
        shared_script:
        Moveset.WAIT(5)
        dw 0xE0004479 // K76 custom command, native encoded operand
        Moveset.AFTER(42)
        dw 0xE0000000 // K76 custom command, clear operand
        Moveset.END()
        action_cb:
        Moveset.CONCURRENT_STREAM(shared_script)
        Moveset.GO_TO_FILE(0x1904)
        Moveset.END()
        action_cc:
        Moveset.CONCURRENT_STREAM(shared_script)
        Moveset.GO_TO_FILE(0x19D0)
        Moveset.END()
    }
    kick_remix_enabled_:
        lw t0, 0x8(a0)
        ori t1, r0, Character.id.FALCON
        bne t0, t1, falcon_kick_remix_disabled
        nop
        lw t0, 0x24(a0)
        ori t1, r0, Action.CAPTAIN.FalconKick
        beq t0, t1, falcon_kick_lookup_port_remix_flag
        nop
        ori t1, r0, Action.CAPTAIN.FalconKickFromGroundAir
        beq t0, t1, falcon_kick_lookup_port_remix_flag
        nop
        ori t1, r0, Action.CAPTAIN.FalconKickEnd
        bne t0, t1, falcon_kick_remix_disabled
        nop
    falcon_kick_lookup_port_remix_flag:
        lbu t0, 0xd(a0)
        sll t0, t0, 0x2
        lui v1, (K76_FALCON_REMIX_MATCH_STATE >> 16)
        ori v1, v1, (K76_FALCON_REMIX_MATCH_STATE & 0xFFFF)
        addu v1, v1, t0
        lw v1, 0x0(v1)
        jr ra
        nop
    falcon_kick_remix_disabled:
        jr ra
        or v1, r0, r0
    if pc() - kick_remix_enabled_ != 0x60 {
        error "kick_remix_enabled_ recovered size changed"
    }

    // Existing native physics call and Falcon-specific scaling hook.
    kick_physics_hook_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        sw t0, 0x10(sp)
        sw t1, 0xc(sp)
        sw at, 0x8(sp)
        swc1 f0, 0x4(sp)
        jal Global.native_entry.falcon.kick_ground_physics_native_call
        nop
        lw t0, 0x8(s0)
        ori t1, r0, Character.id.FALCON
        bne t0, t1, falcon_kick_physics_restore_registers
        nop
        lbu t1, 0xd(s0)
        sll t1, t1, 0x2
        lui t0, (K76_FALCON_REMIX_MATCH_STATE >> 16)
        ori t0, t0, (K76_FALCON_REMIX_MATCH_STATE & 0xFFFF)
        addu t0, t0, t1
        lw t0, 0x0(t0)
        beqz t0, falcon_kick_physics_restore_registers
        nop
        lui at, (K76FalconRemix.KickData.speed_scale >> 16)
        ori at, at, (K76FalconRemix.KickData.speed_scale & 0xFFFF)
        lwc1 f0, 0x0(at)
        lwc1 f2, 0x48(s0)
        mul.s f2, f2, f0
        swc1 f2, 0x48(s0)
        lwc1 f2, 0x4c(s0)
        mul.s f2, f2, f0
        swc1 f2, 0x4c(s0)
        lwc1 f2, 0x50(s0)
        mul.s f2, f2, f0
        swc1 f2, 0x50(s0)
    falcon_kick_physics_restore_registers:
        lwc1 f0, 0x4(sp)
        lw at, 0x8(sp)
        lw t1, 0xc(sp)
        lw t0, 0x10(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    if pc() - kick_physics_hook_ != 0x9C {
        error "kick_physics_hook_ recovered size changed"
    }

    // Existing Falcon Kick airborne physics callback from action row E9.
    kick_air_max_velocity:; float32 17.0
    kick_air_physics_:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw a0, 0x18(sp)
        jal Global.native_entry.falcon.kick_air_physics_native_call
        nop
        jal Global.native_entry.falcon.kick_air_common_physics_call
        lw a0, 0x18(sp)
        lw t2, 0x18(sp)
        lw t3, 0x84(t2)
        lw t0, 0x8(t3)
        ori t1, r0, Character.id.FALCON
        bne t0, t1, falcon_kick_air_physics_return
        nop
        lw t0, 0x24(t3)
        ori t1, r0, Action.CAPTAIN.FalconKickEnd
        bne t0, t1, falcon_kick_air_physics_return
        nop
        lbu t1, 0xd(t3)
        sll t1, t1, 0x2
        lui t0, (K76_FALCON_REMIX_MATCH_STATE >> 16)
        ori t0, t0, (K76_FALCON_REMIX_MATCH_STATE & 0xFFFF)
        addu t0, t0, t1
        lw t0, 0x0(t0)
        beqz t0, falcon_kick_air_physics_return
        nop
        lwc1 f0, 0x78(t2)
        lui at, (K76FalconRemix.kick_air_max_velocity >> 16)
        ori at, at, (K76FalconRemix.kick_air_max_velocity & 0xFFFF)
        lwc1 f2, 0x0(at)
        c.lt.s f0, f2
        nop
        bc1t falcon_kick_air_physics_return
        nop
        lui at, (K76FalconRemix.KickData.speed_scale >> 16)
        ori at, at, (K76FalconRemix.KickData.speed_scale & 0xFFFF)
        lwc1 f0, 0x0(at)
        lwc1 f2, 0x48(t3)
        mul.s f2, f2, f0
        swc1 f2, 0x48(t3)
        lwc1 f2, 0x4c(t3)
        mul.s f2, f2, f0
        swc1 f2, 0x4c(t3)
        lwc1 f2, 0x50(t3)
        mul.s f2, f2, f0
        swc1 f2, 0x50(t3)
    falcon_kick_air_physics_return:
        lw ra, 0x1c(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - kick_air_physics_ != 0xC0 {
        error "kick_air_physics_ recovered size changed"
    }

    // Save airborne velocity by port/owner and apply existing 1.3 multiplier for the native Dive interval.
}
