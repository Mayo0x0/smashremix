scope K76PrivateFighterHistory {
    include "NativeConstructorResources.asm"
    // P6 constructor resource and position path; includes private versus native selection.
    p6_constructor_resource_bridge_:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw s0, 0x28(sp)
        sw s1, 0x24(sp)
        lui t0, (BR_MODE_FLAG >> 16)
        ori t0, t0, (BR_MODE_FLAG & 0xFFFF)
        lw t0, 0x0(t0)
        beqz t0, private_history_camera_restore_registers
        nop
        lui s0, ((Global.p_struct_head) >> 16)
        ori s0, s0, (Global.p_struct_head & 0xFFFF)
        lw s0, 0x0(s0)
    private_history_camera_check_p6_port:
        beqz s0, private_history_camera_restore_registers
        nop
        lbu t0, 0xd(s0)
        addiu t1, r0, 0x5
        beq t0, t1, private_history_camera_check_fighter_flags
        nop
        lw s0, 0x0(s0)
        b private_history_camera_check_p6_port
        nop
    private_history_camera_check_fighter_flags:
        lhu t0, 0x190(s0)
        andi t0, t0, 0xf
        addiu t1, r0, 0x1
        beq t0, t1, private_history_camera_restore_registers
        nop
        j private_history_camera_check_hidden_flag
        nop
        nop
    private_history_camera_load_position:
        lw s1, 0x74(s1)
        beqz s1, private_history_camera_restore_registers
        nop
        lwc1 f2, 0x1c(s1)
        lwc1 f4, 0x20(s1)
        swc1 f2, 0x10(sp)
        swc1 f4, 0x14(sp)
        sw r0, 0x18(sp)
        lw t0, 0x9c8(s0)
        beqz t0, private_history_camera_restore_registers
        nop
        lwc1 f6, 0x8c(t0)
        add.s f4, f4, f6
        swc1 f4, 0x14(sp)
        addiu a0, sp, 0x10
        jal Global.native_entry.camera.private_bounds_native_query
        nop
        lwc1 f2, 0x10(sp)
        lwc1 f4, 0x14(sp)
        lwc1 f6, 0x860(s0)
        lwc1 f8, 0x864(s0)
        mul.s f6, f6, f8
        lui t0, ((K76RecoveredState.size_multiplier + 20) >> 16)
        ori t0, t0, ((K76RecoveredState.size_multiplier + 20) & 0xFFFF)
        lwc1 f8, 0x0(t0)
        lui t0, 0x3f80
        ori t0, t0, 0x0
        mtc1 t0, f10
        sub.s f8, f8, f10
        lui t0, 0x3f00
        ori t0, t0, 0x0
        mtc1 t0, f12
        mul.s f8, f8, f12
        add.s f8, f8, f10
        mul.s f6, f6, f8
        lui t0, 0x442f
        ori t0, t0, 0x0
        mtc1 t0, f8
        mul.s f8, f8, f6
        lui t0, 0x447a
        ori t0, t0, 0x0
        mtc1 t0, f10
        mul.s f10, f10, f6
        lw t0, 0x40(s0)
        addiu t1, r0, -0x1
        beq t0, t1, private_history_camera_alternate_extents
        nop
        sub.s f12, f2, f8
        add.s f14, f2, f10
        b private_history_camera_compare_min_x
        nop
    private_history_camera_alternate_extents:
        sub.s f12, f2, f10
        add.s f14, f2, f8
    private_history_camera_compare_min_x:
        c.lt.s f12, f22
        bc1f private_history_camera_compare_max_x
        nop
        mov.s f22, f12
    private_history_camera_compare_max_x:
        c.lt.s f24, f14
        bc1f private_history_camera_compare_min_y
        nop
        mov.s f24, f14
    private_history_camera_compare_min_y:
        sub.s f12, f4, f8
        add.s f14, f4, f8
        c.lt.s f12, f26
        bc1f private_history_camera_compare_max_y
        nop
        mov.s f26, f12
    private_history_camera_compare_max_y:
        c.lt.s f28, f14
        bc1f private_history_camera_restore_registers
        nop
        mov.s f28, f14
    private_history_camera_restore_registers:
        lui v1, 0x8004
        lw v1, 0x6704(v1)
        lw ra, 0x2c(sp)
        lw s0, 0x28(sp)
        lw s1, 0x24(sp)
        addiu sp, sp, 0x30
        jr ra
        nop
    private_history_camera_check_hidden_flag:
        lbu t0, 0x191(s0)
        andi t0, t0, 0x1
        bnez t0, private_history_camera_restore_registers
        nop
        lw s1, 0x4(s0)
        beqz s1, private_history_camera_restore_registers
        nop
        j private_history_camera_load_position
        nop
    if pc() - private_character_resource_bridge_ != 0x214 {
        error "p6_constructor_resource_bridge_ recovered size changed"
    }

    // Existing spawn-anchor selection, stockhead construction and shared HUD continuation entries.
    private_spawn_and_stockhead_bridge_:
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        lui t2, 0x800a
        daddu t3, r0, r0
        lbu t0, 0x4e12(t2)
        sltiu t0, t0, 0x2
        beqz t0, private_history_spawn_load_native_fighters
        nop
        lbu t0, 0x4e86(t2)
        sltiu t0, t0, 0x2
        beqz t0, private_history_spawn_load_native_fighters
        nop
        lw t0, 0x4e68(t2)
        lw t1, 0x4edc(t2)
        b private_history_spawn_validate_fighters
        nop
    private_history_spawn_load_native_fighters:
        lw t0, 0x4d80(t2)
        lw t1, 0x4df4(t2)
        lui t3, 0x4320
    private_history_spawn_validate_fighters:
        beqz t0, private_history_spawn_create_native_hud
        nop
        beqz t1, private_history_spawn_create_native_hud
        nop
        lw t0, 0x74(t0)
        lw t1, 0x74(t1)
        lw t2, 0x74(v0)
        beqz t0, private_history_spawn_create_native_hud
        nop
        beqz t1, private_history_spawn_create_native_hud
        nop
        beqz t2, private_history_spawn_create_native_hud
        nop
        lwc1 f2, 0x1c(t0)
        lwc1 f4, 0x1c(t1)
        add.s f2, f2, f4
        lui t0, 0x3f00
        mtc1 t0, f6
        mul.s f2, f2, f6
        mtc1 t3, f4
        add.s f2, f2, f4
        swc1 f2, 0x1c(t2)
        nop
        nop
    private_history_spawn_create_native_hud:
        jal K76NativeHudCamera.p5_hud_object_create_
        nop
        j private_history_spawn_save_registers
        nop
    private_history_spawn_save_registers:
        addiu sp, sp, -0x20
        sw t0, 0x0(sp)
        sw t1, 0x4(sp)
        sw t2, 0x8(sp)
        sw t3, 0xc(sp)
        sw t4, 0x10(sp)
        sw t5, 0x14(sp)
        sw t6, 0x18(sp)
        lui t0, ((Global.p_struct_head) >> 16)
        ori t0, t0, (Global.p_struct_head & 0xFFFF)
        lw t0, 0x0(t0)
        beqz t0, private_history_spawn_restore_registers
        nop
        lui t1, (P5_FIGHTER_STRUCT >> 16)
        ori t1, t1, (P5_FIGHTER_STRUCT & 0xFFFF)
        lw t1, 0x0(t1)
        beqz t1, private_history_spawn_restore_registers
        nop
        lw t2, 0x8(t0)
        lw t3, 0x8(t1)
        bne t2, t3, private_history_spawn_restore_registers
        nop
        lui t4, (K76RecoveredState.size_base_multiplier >> 16)
        ori t4, t4, (K76RecoveredState.size_base_multiplier & 0xFFFF)
        lw t2, 0x10(t4)
        sw t2, 0x0(t4)
        lw t4, 0x8e8(t0)
        lw t5, 0x8e8(t1)
        beqz t4, private_history_spawn_restore_registers
        nop
        beqz t5, private_history_spawn_restore_registers
        nop
        lw t6, 0x40(t5)
        sw t6, 0x40(t4)
        lw t6, 0x44(t5)
        sw t6, 0x44(t4)
        lw t6, 0x48(t5)
        sw t6, 0x48(t4)
    private_history_spawn_restore_registers:
        lw t0, 0x0(sp)
        lw t1, 0x4(sp)
        lw t2, 0x8(sp)
        lw t3, 0xc(sp)
        lw t4, 0x10(sp)
        lw t5, 0x14(sp)
        lw t6, 0x18(sp)
        addiu sp, sp, 0x20
        j private_history_tech_initialize_private_slot
        nop
        private_history_stockhead_check_p5_fighter:
        lui t0, ((K76PrivateMatchStorage.p5_fighter_struct + 0x8000) >> 16)
        lw t0, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t0)
        beqz t0, private_history_stockhead_check_native_sprite
        nop
        lbu t1, 0x14(t0)
        addiu t2, r0, 0xff
        beq t1, t2, private_history_stockhead_clear_native_entry
        nop
    private_history_stockhead_check_native_sprite:
        lw t2, 0x74(a0)
        beqz t2, private_history_stockhead_native_create
        nop
        j Render.TEXTURE_RENDER_
        nop
    private_history_stockhead_native_create:
        j K76NativeHudCamera.p5_stockhead_build_
        nop
    private_history_stockhead_clear_native_entry:
        j private_history_select_native_hud_record
        nop
    if pc() - private_character_resource_bridge_ != 0x3F4 {
        error "private_spawn_and_stockhead_bridge_ recovered size changed"
    }

    // P6 stockhead visibility, status and native/private lookup continuations.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    private_stockhead_display_and_index_hooks_:
        lui t0, ((K76PrivateP6State.fighter + 0x8000) >> 16)
        lw t0, K76PrivateP6State.fighter & 0xFFFF(t0)
        lw t2, 0x74(a0)
        beqz t0, private_history_stockhead_check_p6_visibility
        addiu t1, r0, 0xff
        lbu t0, 0x14(t0)
        beq t0, t1, private_history_stockhead_clear_p6_entry
        nop
    private_history_stockhead_check_p6_visibility:
        bnez t2, private_history_stockhead_native_draw
        nop
        j PrivateP6HudLifecycle.p6_auxiliary_resource_setup_
        nop
    private_history_stockhead_native_draw:
        j Render.TEXTURE_RENDER_
        nop
    private_history_stockhead_clear_p6_entry:
        j p6_clear_stockhead_entry
        nop
    // @ Hook context: s0 = selected P5 character. Store it in the history record
    // before continuing to the native random-picker restoration path.
    p5_results_character_adapter_:
        lui t8, (((BRRandomResultsFix.p5_recent_randoms_table + 8) + 0x8000) >> 16)
        sw s0, BRRandomResultsFix.p5_recent_randoms_table + 8 & 0xFFFF(t8)
        j BRRandomResultsFix.private_history_random_restore_picker_port
        lui t8, ((CharacterSelect._recent_randoms_lookup.placeholder_port) >> 16)
        sll t6, a0, 0x2
        lui v0, 0x8014
        addu v0, v0, t6
        lw v0, -0x6410(v0)
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, private_history_results_character_return
        nop
        lw t1, K76PrivateFighterHistory.legacy_fighter_record_base & 0xFFFF(t0)
        andi t1, t1, 0x1f
        ori t2, r0, 0x10
        bne t1, t2, private_history_results_character_return
        nop
        lw v0, BRRandomResultsFix.p5_recent_randoms_table + 8 & 0xFFFF(t0)
    private_history_results_character_return:
        jr ra
        nop
    // @ Hook context: s1 = port index. Return selected character in v0.
    // Native ports retry duplicate and history rejections; private ports use
    // the original picker. Preserve s0/s2/s3 and ra.
        private_history_random_pick_unique_:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        sw s2, 0x14(sp)
        sw s3, 0x10(sp)
        or s3, s1, r0
        sltiu t0, s3, 0x4
        beqz t0, private_history_random_native_pick
        nop
    private_history_random_reset_picker_port:
        lui t8, (RANDOM_PICKER_PORT >> 16)
        ori t8, t8, (RANDOM_PICKER_PORT & 0xFFFF)
        addiu t9, r0, -0x1
        sw t9, 0x0(t8)
        jal CharacterSelect.get_random_char_id_
        nop
        or s2, v0, r0
        or a0, s2, r0
        jal K76NativeRandom.br_native_unique_character_
        or a1, s3, r0
        beqz v1, private_history_random_reset_picker_port
        nop
        lui t8, (RANDOM_PICKER_PORT >> 16)
        ori t8, t8, (RANDOM_PICKER_PORT & 0xFFFF)
        sw s3, 0x0(t8)
        or v0, s2, r0
        jal CharacterSelect._recent_randoms_lookup
        nop
        beqz a1, private_history_random_reset_picker_port
        nop
        or v0, s2, r0
        b private_history_random_restore_registers
        nop
    private_history_random_native_pick:
        jal CharacterSelect.get_random_char_id_
        nop
    private_history_random_restore_registers:
        lw s3, 0x10(sp)
        lw s2, 0x14(sp)
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        jr ra
        nop
    if pc() - private_stockhead_display_and_index_hooks_ != 0x134 {
        error "private_stockhead_display_and_index_hooks_ recovered size changed"
    }

    // Existing P5 selection loop with native roster exclusion and private identity.
}
fill 0xC, 0 // original zero padding
