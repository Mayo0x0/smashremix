scope K76PrivateFighterHistory {
    constant BR_MODE_FLAG(VersusModeState.br_mode_flag)
    constant P5_FIGHTER_STRUCT(K76PrivateMatchStorage.p5_fighter_struct)
    constant P6_STATE_RECORD(K76PrivateP6State.record) // K76PrivateP6State.record (same anchored address)
    constant P6_PRIVATE_HUD_RECORD(K76PrivateMatchStorage.p6_private_hud_record)
    constant P6_SAVED_NATIVE_HUD_RECORD(K76PrivateMatchStorage.p6_saved_native_hud_record)
    constant RANDOM_PICKER_PORT(CharacterSelect._recent_randoms_lookup.placeholder_port)
    constant NATIVE_MATCH_PORTS(0x800A4D28)
    constant NATIVE_HUD_RECORD(0x80131748)

    // Save 27 native HUD words, install private record, mirror fighter pointer/status and scene word.
    p6_enter_native_hud_context_:
        lui t0, (NATIVE_HUD_RECORD >> 16)
        ori t0, t0, (NATIVE_HUD_RECORD & 0xFFFF)
        lui t1, (P6_SAVED_NATIVE_HUD_RECORD >> 16)
        ori t1, t1, (P6_SAVED_NATIVE_HUD_RECORD & 0xFFFF)
        lui t2, (P6_PRIVATE_HUD_RECORD >> 16)
        ori t2, t2, (P6_PRIVATE_HUD_RECORD & 0xFFFF)
        addiu t3, r0, 0x1b
    private_history_copy_native_hud_context_loop:
        lw t4, 0x0(t0)
        sw t4, 0x0(t1)
        lw t5, 0x0(t2)
        sw t5, 0x0(t0)
        addiu t0, t0, 0x4
        addiu t1, t1, 0x4
        addiu t2, t2, 0x4
        addiu t3, t3, -0x1
        bnez t3, private_history_copy_native_hud_context_loop
        nop
        lui t0, (P5_FIGHTER_STRUCT >> 16)
        ori t0, t0, (P5_FIGHTER_STRUCT & 0xFFFF)
        lw t1, 0x0(t0)
        lui t2, (K76PrivateMatchStorage.p6_saved_p5_fighter >> 16)
        ori t2, t2, (K76PrivateMatchStorage.p6_saved_p5_fighter & 0xFFFF)
        sw t1, 0x0(t2)
        lui t1, (P6_STATE_RECORD >> 16)
        ori t1, t1, (P6_STATE_RECORD & 0xFFFF)
        lw t1, 0x24(t1)
        bnez t1, private_history_store_private_context_pointer
        nop
        b private_history_store_private_context_pointer
        nop
        nop
        nop
        nop
        nop
    private_history_store_private_context_pointer:
        sw t1, 0x0(t0)
        addiu t2, r0, 0x1
        beqz t1, p6_status_store
        nop
        lb t3, 0x14(t1)
        nop
        bgez t3, p6_status_store
        nop
        addiu t2, r0, 0xff
    p6_status_store:
        lui t0, ((K76PrivateMatchStorage.p5_match_record + 0x2B) >> 16)
        ori t0, t0, ((K76PrivateMatchStorage.p5_match_record + 0x2B) & 0xFFFF)
        sb t2, 0x0(t0)
        lui t0, ((K76BRResultsPositions.five_port_x + 16) >> 16)
        ori t0, t0, ((K76BRResultsPositions.five_port_x + 16) & 0xFFFF)
        lw t1, 0x0(t0)
        lui t2, (K76PrivateMatchStorage.p6_saved_scene_word >> 16)
        ori t2, t2, (K76PrivateMatchStorage.p6_saved_scene_word & 0xFFFF)
        sw t1, 0x0(t2)
        addiu t1, r0, 0x125
        sw t1, 0x0(t0)
        jr ra
        nop
    if pc() - p6_enter_native_hud_context_ != 0xE0 {
        error "p6_enter_native_hud_context_ recovered size changed"
    }

    // Copy the active HUD record back into private storage and restore the native record/status.
    p6_leave_native_hud_context_:
        lui t0, (NATIVE_HUD_RECORD >> 16)
        ori t0, t0, (NATIVE_HUD_RECORD & 0xFFFF)
        lui t1, (P6_SAVED_NATIVE_HUD_RECORD >> 16)
        ori t1, t1, (P6_SAVED_NATIVE_HUD_RECORD & 0xFFFF)
        lui t2, (P6_PRIVATE_HUD_RECORD >> 16)
        ori t2, t2, (P6_PRIVATE_HUD_RECORD & 0xFFFF)
        addiu t3, r0, 0x1b
    restore_native_hud_loop:
        lw t4, 0x0(t0)
        sw t4, 0x0(t2)
        lw t5, 0x0(t1)
        sw t5, 0x0(t0)
        addiu t0, t0, 0x4
        addiu t1, t1, 0x4
        addiu t2, t2, 0x4
        addiu t3, t3, -0x1
        bnez t3, restore_native_hud_loop
        nop
        lui t0, (K76PrivateMatchStorage.p6_saved_p5_fighter >> 16)
        ori t0, t0, (K76PrivateMatchStorage.p6_saved_p5_fighter & 0xFFFF)
        lw t1, 0x0(t0)
        addiu t2, r0, 0x1
        beqz t1, private_history_restore_p5_stock_status
        nop
        lb t3, 0x14(t1)
        nop
        bgez t3, private_history_restore_p5_stock_status
        nop
        addiu t2, r0, 0xff
    private_history_restore_p5_stock_status:
        lui t0, ((K76PrivateMatchStorage.p5_match_record + 0x2B) >> 16)
        ori t0, t0, ((K76PrivateMatchStorage.p5_match_record + 0x2B) & 0xFFFF)
        sb t2, 0x0(t0)
        lui t2, (P5_FIGHTER_STRUCT >> 16)
        ori t2, t2, (P5_FIGHTER_STRUCT & 0xFFFF)
        sw t1, 0x0(t2)
        lui t0, (K76PrivateMatchStorage.p6_visibility_latch >> 16)
        ori t0, t0, (K76PrivateMatchStorage.p6_visibility_latch & 0xFFFF)
        lbu t2, 0x0(t0)
        bnez t2, private_history_calculate_p5_visibility
        nop
        lui t3, (P6_SAVED_NATIVE_HUD_RECORD >> 16)
        ori t3, t3, (P6_SAVED_NATIVE_HUD_RECORD & 0xFFFF)
        lbu t2, 0x69(t3)
        beqz t2, private_history_calculate_p5_visibility
        nop
        addiu t2, r0, 0x1
        sb t2, 0x0(t0)
    private_history_calculate_p5_visibility:
        or t3, r0, r0
        beqz t2, private_history_store_p5_visibility
        nop
        beqz t1, private_history_store_p5_visibility
        nop
        lb t4, 0x14(t1)
        nop
        bltz t4, private_history_store_p5_visibility
        nop
        addiu t3, r0, 0x1
    private_history_store_p5_visibility:
        lui t0, (NATIVE_HUD_RECORD >> 16)
        ori t0, t0, (NATIVE_HUD_RECORD & 0xFFFF)
        sb t3, 0x69(t0)
        or t3, r0, r0
        beqz t2, private_history_store_p6_visibility
        nop
        lui t0, (P6_STATE_RECORD >> 16)
        ori t0, t0, (P6_STATE_RECORD & 0xFFFF)
        lw t1, 0x24(t0)
        beqz t1, private_history_store_p6_visibility
        nop
        lb t4, 0x14(t1)
        bltz t4, private_history_store_p6_visibility
        nop
        addiu t3, r0, 0x1
        nop
    private_history_store_p6_visibility:
        lui t0, (P6_PRIVATE_HUD_RECORD >> 16)
        ori t0, t0, (P6_PRIVATE_HUD_RECORD & 0xFFFF)
        sb t3, 0x69(t0)
        lui t0, (K76PrivateMatchStorage.p6_saved_scene_word >> 16)
        ori t0, t0, (K76PrivateMatchStorage.p6_saved_scene_word & 0xFFFF)
    if pc() - p6_enter_native_hud_context_ != 0x214 {
        error "p6_leave_native_hud_context_ recovered size changed"
    }

    // Existing HUD callback, restore and reset entries; retains the exact private/native context switch.
    p6_hud_context_callbacks_:
        lw t1, 0x0(t0)
        lui t2, ((K76BRResultsPositions.five_port_x + 16) >> 16)
        ori t2, t2, ((K76BRResultsPositions.five_port_x + 16) & 0xFFFF)
        sw t1, 0x0(t2)
        jr ra
        nop
    p6_hud_callback:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw a0, 0x18(sp)
        nop
        nop
        lw a0, 0x18(sp)
        jal PrivateP6HudLifecycle.p6_damage_hud_result_callback_
        nop
        jal p6_stockhead_builder_and_clear_
        nop
        jal p6_stockhead_palette_hooks_
        nop
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        jr ra
        nop
        legacy_hud_build_callback: // original emitted word; overlapping legacy references preserved
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw a0, 0x18(sp)
        nop
        nop
        lw a0, 0x18(sp)
        jal PrivateP6HudLifecycle.p6_damage_sprite_callback_
        nop
        jal p6_stockhead_builder_and_clear_
        nop
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        jr ra
        nop
    p6_hud_reset_callback:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, private_history_clear_p6_hud_latches
        nop
        nop
        nop
        jal K76NativeMatchHistory.private_hud_construct_p5_objects_
        nop
        jal p6_create_private_hud_
        nop
    private_history_reset_callback_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
        nop
    private_history_clear_p6_hud_latches:
        sw r0, K76PrivateMatchStorage.p6_visibility_latch & 0xFFFF(t0)
        sw r0, K76PrivateP6State.hud_object & 0xFFFF(t0)
        b private_history_reset_callback_return
        nop
    if pc() - p6_enter_native_hud_context_ != 0x2F4 {
        error "p6_hud_context_callbacks_ recovered size changed"
    }

    // Existing constructor for the private player HUD object and sprite, registers callback and stockhead builder.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    p6_create_private_hud_:
        addiu sp, sp, -0x50
        sw ra, 0x4c(sp)
        sw s0, 0x48(sp)
        sw s1, 0x44(sp)
        sw s2, 0x40(sp)
        sw s3, 0x3c(sp)
        lui t0, (P6_STATE_RECORD >> 16)
        ori t0, t0, (P6_STATE_RECORD & 0xFFFF)
        lw t1, 0x38(t0)
        bnez t1, private_history_build_p6_stockhead
        nop
        lw t1, 0x14(t0)
        nop
        beqz t1, private_history_create_hud_return
        nop
        lw s2, 0x24(t0)
        bnez s2, private_history_initialize_p6_hud_record
        nop
        b private_history_create_hud_return
        nop
        nop
        nop
        nop
        nop
        nop
        nop
    private_history_initialize_p6_hud_record:
        lui t0, (P6_PRIVATE_HUD_RECORD >> 16)
        ori t0, t0, (P6_PRIVATE_HUD_RECORD & 0xFFFF)
        addiu t1, r0, 0x1b
    private_history_clear_p6_hud_words:
        sw r0, 0x0(t0)
        addiu t0, t0, 0x4
        addiu t1, t1, -0x1
        bnez t1, private_history_clear_p6_hud_words
        nop
        addiu a0, r0, 0x3f8
        or a1, r0, r0
        addiu a2, r0, 0xb
        lui a3, 0x8000
        jal Render.CREATE_OBJECT_
        nop
        or s0, v0, r0
        beqz s0, private_history_create_hud_return
        nop
        lui t0, (P6_STATE_RECORD >> 16)
        ori t0, t0, (P6_STATE_RECORD & 0xFFFF)
        sw s0, 0x38(t0)
        lui t0, (P6_PRIVATE_HUD_RECORD >> 16)
        ori t0, t0, (P6_PRIVATE_HUD_RECORD & 0xFFFF)
        sw s0, 0x60(t0)
        addiu t1, r0, -0x1
        sw t1, 0x10(sp)
        or a0, s0, r0
        lui a1, ((K76PrivateFighterHistory.legacy_hud_build_callback) >> 16)
        ori a1, a1, ((K76PrivateFighterHistory.legacy_hud_build_callback) & 0xFFFF)
        addiu a2, r0, 0x17
        lui a3, 0x8000
        jal Render.DISPLAY_INIT_
        nop
        or a0, s0, r0
        or a1, s2, r0
        jal K76NativeMatchHistory.private_stockhead_sprite_copy_
        nop
        lui s3, 0x8013
        ori s3, s3, 0xd48
        lw s3, 0x0(s3)
        addiu s3, s3, 0x148
        lui s1, (P6_PRIVATE_HUD_RECORD >> 16)
        ori s1, s1, (P6_PRIVATE_HUD_RECORD & 0xFFFF)
        or a0, s0, r0
        or a1, s3, r0
        jal Render.TEXTURE_INIT_
        nop
        addiu t0, s1, 0x10
        sw t0, 0x54(v0)
        or a0, s0, r0
        or a1, s3, r0
        jal Render.TEXTURE_INIT_
        nop
        addiu t0, s1, 0x24
        sw t0, 0x54(v0)
        or a0, s0, r0
        or a1, s3, r0
        jal Render.TEXTURE_INIT_
        nop
        addiu t0, s1, 0x38
        sw t0, 0x54(v0)
        or a0, s0, r0
        or a1, s3, r0
        jal Render.TEXTURE_INIT_
        nop
        addiu t0, s1, 0x4c
        sw t0, 0x54(v0)
        lw t0, 0x2c(s2)
        sw t0, 0x0(s1)
        sw r0, 0x4(s1)
        sw r0, 0x8(s1)
        lui t0, 0x8013
        ori t0, t0, 0xc64
        lw t0, 0x0(t0)
        sw t0, 0xc(s1)
        sb r0, 0x65(s1)
        addiu t0, r0, 0xb4
        sb t0, 0x68(s1)
        sb r0, 0x69(s1)
        addiu t0, r0, 0x5
        sw t0, 0x84(s0)
        or a0, s0, r0
        jal p6_hud_callback
        nop
        or a0, s0, r0
        lui a1, (p6_hud_callback >> 16)
        ori a1, a1, (p6_hud_callback & 0xFFFF)
        addiu a2, r0, 0x1
        or a3, r0, r0
        jal Render.REGISTER_OBJECT_ROUTINE_
        nop
    private_history_build_p6_stockhead:
        jal p6_stockhead_builder_and_clear_
        nop
    private_history_create_hud_return:
        lw s3, 0x3c(sp)
        lw s2, 0x40(sp)
        lw s1, 0x44(sp)
        lw s0, 0x48(sp)
        lw ra, 0x4c(sp)
        addiu sp, sp, 0x50
        jr ra
        nop
    if pc() - p6_create_private_hud_ != 0x1F8 {
        error "p6_create_private_hud_ recovered size changed"
    }

    // Existing native transition stockhead builder and clear entry; later readable source remains authoritative.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    p6_stockhead_builder_and_clear_:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw s0, 0x28(sp)
        sw s1, 0x24(sp)
        sw s2, 0x20(sp)
        lui s1, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(s1)
        beqz t1, private_history_stockhead_layout_return
        nop
        lw s0, K76PrivateMatchStorage.p6_stockhead_object & 0xFFFF(s1)
        j PrivateDamageHUD.p6_validate_existing_stockhead
        nop
    p6_stockhead_allocate:
        addiu a0, r0, 0x3f8
        daddu a1, r0, r0
        addiu a2, r0, 0xb
        lui a3, 0x8000
        jal Render.CREATE_OBJECT_
        nop
        daddu s0, r0, v0
        beqz s0, private_history_stockhead_layout_return
        nop
        addiu t0, r0, -0x1
        sw t0, 0x10(sp)
        daddu a0, r0, s0
        lui a1, (private_stockhead_display_and_index_hooks_ >> 16)
        ori a1, a1, (private_stockhead_display_and_index_hooks_ & 0xFFFF)
        addiu a2, r0, 0x17
        lui a3, 0x8000
        jal Render.DISPLAY_INIT_
        nop
        addiu t1, r0, 0x5
        sw t1, 0x84(s0)
        sw s0, K76PrivateMatchStorage.p6_stockhead_object & 0xFFFF(s1)
    p6_stockhead_existing_object:
        lw t1, 0x74(s0)
        bnez t1, private_history_stockhead_layout_return
        nop
        lw t1, K76PrivateP6State.fighter_ready & 0xFFFF(s1)
        beqz t1, private_history_stockhead_layout_return
        nop
        lw s2, K76PrivateP6State.fighter & 0xFFFF(s1)
        beqz s2, private_history_stockhead_layout_return
        nop
        lw t1, 0x9c8(s2)
        beqz t1, private_history_stockhead_layout_return
        nop
        lw s1, 0x340(t1)
        beqz s1, private_history_stockhead_layout_return
        nop
        lw a1, 0x0(s1)
        beqz a1, private_history_stockhead_layout_return
        daddu a0, r0, s0
        jal Render.TEXTURE_INIT_
        nop
        beqz v0, private_history_stockhead_layout_return
        lw t1, 0x4(s1)
        j PrivateCostumePalette.palette_p6_copied_
        nop
        sll t2, t2, 0x2
    p6_stockhead_apply_palette:
        addu t1, t1, t2
        lw t1, 0x0(t1)
        sw t1, 0x30(v0)
    p6_stockhead_sprite_layout:
        addiu t1, r0, 0x201
        sh t1, 0x24(v0)
        lui t1, 0x4390
        ori t1, t1, 0x8000
        sw t1, 0x58(v0)
        lui t1, 0x4339
        sw t1, 0x5c(v0)
    private_history_stockhead_layout_return:
        lw s2, 0x20(sp)
        lw s1, 0x24(sp)
        lw s0, 0x28(sp)
        lw ra, 0x2c(sp)
        jr ra
        addiu sp, sp, 0x30
        nop
        nop
        nop
    private_history_select_native_hud_record:
        lui t2, (NATIVE_HUD_RECORD >> 16)
        ori t2, t2, (NATIVE_HUD_RECORD & 0xFFFF)
        j private_history_clear_stockhead_visibility
        nop
    p6_clear_stockhead_entry:
        lui t2, (P6_PRIVATE_HUD_RECORD >> 16)
        ori t2, t2, (P6_PRIVATE_HUD_RECORD & 0xFFFF)
    private_history_clear_stockhead_visibility:
        sb r0, 0x69(t2)
        jr ra
        nop
    if pc() - p6_stockhead_builder_and_clear_ != 0x158 {
        error "p6_stockhead_builder_and_clear_ recovered size changed"
    }

    // Resolve actual fighter and stockhead handles and route stockhead palette updates.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
}
fill 0x1C, 0 // original zero padding
scope R25NativeStockheadLifecycle {
    r25_refresh_existing_stockhead_:
    lui     t0, (K76PrivateMatchStorage.p6_stockhead_object >> 16)
    ori     t0, t0, (K76PrivateMatchStorage.p6_stockhead_object & 0xFFFF)
    lw      t0, 0x0000(t0)
    beq     t0, r0, _done
    nop

    j       PrivateP6HudLifecycle.p6_stockhead_check_object_sprite // guarded SObj access
    nop
    _fighter_pointer_resume:
    ori     t1, t1, (K76PrivateP6State.fighter & 0xFFFF)
    lw      t1, 0x0000(t1)             // actual P6 fighter FTStruct
    beq     t1, r0, _done
    nop

    j       PrivateP6HudLifecycle.p6_stockhead_check_fighter_resources // guarded resource chain
    nop
    nop

    // gcAddSObjForGObj copied the 0x44-byte Sprite by value. Refresh that
    // same 17-word payload in place so allocation/destruction order is unchanged.
    _sprite_copy_setup:
    addiu   t4, t0, 0x0010
    addiu   t5, r0, 0x0011
_copy_sprite:
    lw      t6, 0x0000(t3)
    sw      t6, 0x0000(t4)
    addiu   t3, t3, 0x0004
    addiu   t4, t4, 0x0004
    addiu   t5, t5, -0x0001
    bne     t5, r0, _copy_sprite
    nop

    // Use P6's real costume palette if one is available.
    lw      t2, 0x0004(t2)
    beq     t2, r0, _layout
    nop
    j PrivateCostumePalette.palette_p6_refresh_
    nop
    _palette_resume:
    addu    t2, t2, t3
    lw      t2, 0x0000(t2)
    sw      t2, 0x0030(t0)

_layout:
    addiu   t2, r0, 0x0201
    sh      t2, 0x0024(t0)
    lui     t2, 0x4390
    ori     t2, t2, 0x8000
    sw      t2, 0x0058(t0)
    lui     t2, 0x4339
    sw      t2, 0x005C(t0)
_done:
    jr      ra
    nop

}
fill 0xC, 0 // original gap after refresh helper
scope K76PrivateFighterHistory {
    p6_stockhead_palette_hooks_:
        lui t0, (P6_STATE_RECORD >> 16)
        ori t0, t0, (P6_STATE_RECORD & 0xFFFF)
        lw t4, 0x38(t0)
        beqz t4, private_history_palette_return
        nop
        lw t4, 0x74(t4)
        beqz t4, private_history_palette_return
        nop
        lw t4, 0x0(t4)
        beqz t4, private_history_palette_return
        nop
        lui t0, (P6_PRIVATE_HUD_RECORD >> 16)
        ori t0, t0, (P6_PRIVATE_HUD_RECORD & 0xFFFF)
        lw t2, 0x0(t0)
        sltiu t1, t2, 0x3e8
        bnez t1, private_history_choose_two_digit_positions
        nop
        addiu t2, r0, 0x3e7
    private_history_choose_two_digit_positions:
        sltiu t1, t2, 0xa
        beqz t1, private_history_choose_three_digit_positions
        nop
        lui t3, (hud_digit_positions_2 >> 16)
        ori t3, t3, (hud_digit_positions_2 & 0xFFFF)
        addiu a2, r0, 0x2
        b private_history_initialize_digit_sprite
        nop
    private_history_choose_three_digit_positions:
        sltiu t1, t2, 0x64
        beqz t1, private_history_choose_four_digit_positions
        nop
        lui t3, (hud_digit_positions_3 >> 16)
        ori t3, t3, (hud_digit_positions_3 & 0xFFFF)
        addiu a2, r0, 0x3
        b private_history_initialize_digit_sprite
        nop
    private_history_choose_four_digit_positions:
        lui t3, (hud_digit_positions_4 >> 16)
        ori t3, t3, (hud_digit_positions_4 & 0xFFFF)
        addiu a2, r0, 0x4
    private_history_initialize_digit_sprite:
        lw t5, 0x54(t4)
        addiu t7, r0, 0xa
        sb t7, 0x10(t5)
        lw t4, 0x0(t4)
        addiu t0, r0, 0xa
        divu t2, t0
        mfhi t7
        mflo v1
        lw t5, 0x54(t4)
        sb t7, 0x10(t5)
        addiu t1, r0, 0x2
        beq a2, t1, private_history_select_p6_sprite_record
        legacy_damage_digit_delay_word: // original emitted word; overlapping legacy references preserved
        nop
        lw t4, 0x0(t4)
        divu v1, t0
        mfhi t7
        mflo v1
        lw t5, 0x54(t4)
        sb t7, 0x10(t5)
        addiu t1, r0, 0x3
        beq a2, t1, private_history_select_p6_sprite_record
        nop
        lw t4, 0x0(t4)
        lw t5, 0x54(t4)
        sb v1, 0x10(t5)
    private_history_select_p6_sprite_record:
        lui t0, (P6_STATE_RECORD >> 16)
        ori t0, t0, (P6_STATE_RECORD & 0xFFFF)
        lw t4, 0x38(t0)
        lw t4, 0x74(t4)
        lw t4, 0x0(t4)
        lui a0, 0xfffb
        ori a0, a0, 0xffff
        lui a1, 0x4
        or v0, r0, r0
    private_history_apply_digit_positions:
        lw t5, 0x54(t4)
        lwc1 f0, 0x0(t3)
        lwc1 f2, 0x4(t3)
        lwc1 f4, 0x8(t3)
        lwc1 f6, 0xc(t3)
        swc1 f0, 0x0(t5)
        swc1 f2, 0x58(t4)
        swc1 f4, 0x4(t5)
        swc1 f6, 0x5c(t4)
        lw t6, 0x24(t4)
        and t6, t6, a0
        sltu t1, v0, a2
        bnez t1, private_history_update_digit_sprite_loop
        nop
        or t6, t6, a1
    private_history_update_digit_sprite_loop:
        sw t6, 0x24(t4)
        lw t4, 0x0(t4)
        addiu t3, t3, 0x10
        addiu v0, v0, 0x1
        sltiu t1, v0, 0x4
        bnez t1, private_history_apply_digit_positions
        nop
    private_history_palette_return:
        jr ra
        nop
    if pc() - p6_stockhead_palette_hooks_ != 0x17C {
        error "p6_stockhead_palette_hooks_ recovered size changed"
    }

    // P6 private match/constructor path, fills native fighter descriptor and keeps existing lifecycle gates.
}

fill 0x64, 0 // existing zero padding between named owners
scope K76PrivateFighterHistory {
    hud_digit_positions_2:
        float32 296.25, 291.5, 210.0, 206.0
        float32 288.75, 285.0, 210.0, 205.25
        float32 0.0, 0.0, 210.0, 205.25
        float32 0.0, 0.0, 210.0, 205.25
    hud_digit_positions_3:
        float32 300.0, 295.25, 210.0, 206.0
        float32 292.5, 288.75, 210.0, 205.25
        float32 285.5, 281.25, 210.0, 205.25
        float32 0.0, 0.0, 210.0, 205.25
    hud_digit_positions_4:
        float32 302.5, 297.75, 210.0, 206.0
        float32 294.75, 290.75, 210.0, 205.25
        float32 287.5, 283.25, 210.0, 205.25
        float32 281.5, 278.75, 210.0, 205.25
}

scope P6MirrorP5SparseFix {
    clear_private_hud_and_owner_:
    lui     t0, (((K76PrivateP6State.fighter) + 0x8000) >> 16)
    nop                           // Phase22: native P5 reuses its existing stockhead GObj; common scene invalidation clears it
    sw      r0, K76PrivateP6State.fighter & 0xFFFF(t0)       // P6 private FTStruct
    sb      r0, K76PrivateMatchStorage.p6_private_visibility & 0xFFFF(t0)       // P6 private visibility
    j       K76NativeHudCamera.p5_stockhead_build_         // tail-call native; preserves caller ra
    sw r0, K76PrivateP6State.fighter_ready & 0xFFFF(t0) // clear private P6 owner-active in tail-call delay slot
    // The retired wrapper body is non-executable. Keep it inert so stale
    // intra-wrapper entries fail harmlessly, rather than re-entering builder.
    fill    0x28, 0x00

}
include "P6HUDRecords.asm"
