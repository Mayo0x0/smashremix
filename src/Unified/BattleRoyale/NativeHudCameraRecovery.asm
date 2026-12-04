// Exact K76 instruction-level source recovery. Temporary layout anchors.
// Named entry points and documented state references are recovered from actual K76 callers.
// Branch labels describe the observed control flow; native field meanings may still need review.
// Fixed expansion-memory owners and duplicated native emissions still need reconciliation.
pushvar origin, base
scope K76NativeHudCamera {
    constant NATIVE_HUD_RECORD(0x80131748)

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    origin 0x00092794
    base 0x80116F94
    p5_hud_object_create_:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw v0, 0x28(sp)
        beqz v0, hud_create_resume_without_object
        nop
        addiu a0, r0, 0x3f8
        or a1, r0, r0
        addiu a2, r0, 0xc
        lui a3, 0x8000
        jal Render.CREATE_OBJECT_
        nop
        sw v0, 0x24(sp)
        or a0, v0, r0
        lui a1, 0x8013
        lw a1, 0xd40(a1)
        jal Global.native_entry.hud.create_object_for_private_hud
        addiu a1, a1, 0x30
        or a0, v0, r0
        addiu a1, r0, 0x1c
        or a2, r0, r0
        jal Global.native.apply_render_routine_
        nop
        lw t0, 0x24(sp)
        lui t1, (((K76PrivateMatchStorage.p5_match_record + 0x28) + 0x8000) >> 16)
        addiu t1, t1, ((K76PrivateMatchStorage.p5_match_record + 0x28) & 0xFFFF)
        sw t0, 0x98(t1)
        sb r0, 0x9c(t1)
        lw v0, 0x28(sp)
        lw ra, 0x2c(sp)
        jr ra
        addiu sp, sp, 0x30
    hud_create_resume_without_object:
        lw ra, 0x2c(sp)
        j K76PrivateFighterHistory.private_bridge_constructor_set_native_state
        addiu sp, sp, 0x30
    if pc() - p5_hud_object_create_ != 0x88 {
        error "p5_hud_object_create_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    br_stockhead_zero_gate_:
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, hud_stockhead_native_logo_path
        nop
        sh r0, 0x14(v0)
        jr ra
        lui a2, 0x8013
    hud_stockhead_native_logo_path:
        j DragonKingHUD.hide_series_logo_
        nop
    if pc() - br_stockhead_zero_gate_ != 0x24 {
        error "br_stockhead_zero_gate_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    native_stockhead_position_:
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, hud_native_stockhead_return
        nop
        lw t2, 0x84(a0)
        sltiu at, t2, 0x4
        beqz at, hud_native_stockhead_return
        nop
        or t6, a0, r0
        or t7, ra, r0
        or a0, t2, r0
        jal stocks_by_live_port_
        nop
        or ra, t7, r0
        or a0, t6, r0
        bltz v0, hud_hide_eliminated_stockhead
        nop
        lw t2, 0x84(a0)
        lw t3, 0x74(a0)
        beqz t3, hud_native_stockhead_return
        nop
        sll t2, t2, 0x2
        lui t4, 0x8011
        addiu t4, t4, 0x70e8
        addu t4, t4, t2
        lw t5, 0x0(t4)
        sw t5, 0x58(t3)
        lui t5, 0x4339
        sw t5, 0x5c(t3)
    hud_native_stockhead_return:
        j Render.TEXTURE_RENDER_
        nop
        jr ra
        nop
    hud_hide_eliminated_stockhead:
        addiu t3, r0, 0x6c
        multu t2, t3
        mflo t3
        lui t4, 0x8013
        addiu t4, t4, 0x1598
        addu t4, t4, t3
        sb r0, 0x69(t4)
        jr ra
        nop
    if pc() - native_stockhead_position_ != 0xA8 {
        error "native_stockhead_position_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    stockhead_positions:
    float32 24.0, 77.0, 130.0, 183.0, 236.0
    p5_stockhead_callback_:
        j K76PrivateFighterHistory.private_history_stockhead_check_p5_fighter
        nop
    if pc() - p5_stockhead_callback_ != 0x8 {
        error "p5_stockhead_callback_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    p5_stockhead_visibility_:
        bltz t1, hud_p5_visibility_clear
        nop
        lw t2, 0x74(a0)
        bnez t2, hud_p5_visibility_native_return
        nop
        j p5_stockhead_build_
        nop
    hud_p5_visibility_native_return:
        j Render.TEXTURE_RENDER_
        nop
    hud_p5_visibility_clear:
        lui t2, 0x8013
        addiu t2, t2, 0x1748
        sb r0, 0x69(t2)
        jr ra
        nop
    if pc() - p5_stockhead_visibility_ != 0x38 {
        error "p5_stockhead_visibility_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    p5_stockhead_build_:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw s0, 0x28(sp)
        sw s1, 0x24(sp)
        sw s2, 0x20(sp)
        lui s1, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(s1)
        beqz t1, hud_p5_stockhead_restore_registers
        nop
        lw s0, K76PrivateMatchStorage.p5_stockhead_object & 0xFFFF(s1)
        bnez s0, hud_p5_check_existing_stockhead
        nop
        addiu a0, r0, 0x3f8
        or a1, r0, r0
        addiu a2, r0, 0xb
        lui a3, 0x8000
        jal Render.CREATE_OBJECT_
        nop
        or s0, v0, r0
        beqz s0, hud_p5_stockhead_restore_registers
        nop
        addiu t0, r0, -0x1
        sw t0, 0x10(sp)
        or a0, s0, r0
        lui a1, (p5_stockhead_callback_ >> 16)
        ori a1, a1, (p5_stockhead_callback_ & 0xFFFF)
        addiu a2, r0, 0x17
        lui a3, 0x8000
        jal Render.DISPLAY_INIT_
        nop
        addiu t1, r0, 0x4
        sw t1, 0x84(s0)
        sw s0, K76PrivateMatchStorage.p5_stockhead_object & 0xFFFF(s1)
    hud_p5_check_existing_stockhead:
        lw t1, 0x74(s0)
        bnez t1, hud_p5_stockhead_restore_registers
        nop
        lw t1, K76PrivateMatchStorage.p5_active & 0xFFFF(s1)
        beqz t1, hud_p5_stockhead_restore_registers
        nop
        lw s2, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(s1)
        beqz s2, hud_p5_stockhead_restore_registers
        nop
        lw t1, 0x9c8(s2)
        beqz t1, hud_p5_stockhead_restore_registers
        nop
        lw s1, 0x340(t1)
        beqz s1, hud_p5_stockhead_restore_registers
        nop
        lw t2, 0x0(s1)
        beqz t2, hud_p5_stockhead_restore_registers
        sw t2, 0x18(sp)
        or a0, s0, r0
        lw a1, 0x18(sp)
        jal Render.TEXTURE_INIT_
        nop
        beqz v0, hud_p5_stockhead_restore_registers
        lw t1, 0x4(s1)
        beqz t1, hud_p5_configure_stockhead_sprite
        nop
        j PrivateCostumePalette.palette_p5_native_
        nop
        addu t1, t1, t2
        lw t1, 0x0(t1)
        sw t1, 0x30(v0)
    hud_p5_configure_stockhead_sprite:
        addiu t1, r0, 0x201
        sh t1, 0x24(v0)
        lui t1, 0x436c
        sw t1, 0x58(v0)
        lui t1, 0x4339
        sw t1, 0x5c(v0)
    hud_p5_stockhead_restore_registers:
        lw s2, 0x20(sp)
        lw s1, 0x24(sp)
        lw s0, 0x28(sp)
        lw ra, 0x2c(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - p5_stockhead_build_ != 0x130 {
        error "p5_stockhead_build_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    clear_p5_owner_and_hud_:
        lui t1, (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16)
        sw r0, K76PrivateMatchStorage.p5_active & 0xFFFF(t1)
        sw r0, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t1)
        sw r0, K76PrivateMatchStorage.p5_stockhead_object & 0xFFFF(t1)
        j K76NativeMatchHistory.p5_record_capture_check_match_pointer
        sw r0, K76BRResultsPositions.five_port_x + 0x30 & 0xFFFF(t1)
    if pc() - clear_p5_owner_and_hud_ != 0x18 {
        error "clear_p5_owner_and_hud_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    br_stockhead_scale_:
        lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
        beqz t8, hud_stockhead_native_stamina_scale
        nop
        lui t8, 0x3f00
        sw t8, 0xc(t1)
        j Stamina.stamina_dark_
        nop
    hud_stockhead_native_stamina_scale:
        j Stamina.stamina_dark_
        swc1 f14, 0xc(t1)
    if pc() - br_stockhead_scale_ != 0x28 {
        error "br_stockhead_scale_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    refresh_br_stockheads_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, hud_restore_native_stockhead_flags
        nop
        lw t1, K76PrivateMatchStorage.p5_active & 0xFFFF(t0)
        beqz t1, hud_refresh_build_p5_stockhead
        nop
        lw t2, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t0)
        beqz t2, hud_refresh_build_p5_stockhead
        nop
        lb t3, 0x14(t2)
        bltz t3, hud_refresh_build_p5_stockhead
        nop
        lui t4, 0x8013
        addiu t4, t4, 0x1748
        lw t5, 0x60(t4)
        bnez t5, hud_refresh_build_p5_stockhead
        nop
        addiu t6, t0, ((K76BRResultsPositions.five_port_x) & 0xFFFF)
        lui t7, 0x8013
        sw t6, 0x1588(t7)
        jal K76PrivateFighterHistory.p6_hud_reset_callback
        nop
    hud_refresh_build_p5_stockhead:
        jal p5_stockhead_build_
        nop
        j PrivateP6HudLifecycle.p6_setup_auxiliary_and_resume_native
        nop
        lui t6, ((Global.match_info + 0x8000) >> 16)
        lw t6, Global.match_info & 0xFFFF(t6)
        addiu t1, r0, 0x0
        addiu t2, r0, 0x5
    hud_refresh_native_stockhead_loop:
        lw t3, 0x60(t0)
        beqz t3, hud_refresh_advance_port
        nop
        lui t4, 0x3f00
        sw t4, 0xc(t0)
        addiu t5, r0, 0x4
        beq t1, t5, hud_refresh_use_p5_stock_count
        nop
        or a0, t1, r0
        jal stocks_by_live_port_
        nop
        or t7, v0, r0
        j hud_refresh_update_presence
        nop
        nop
        nop
        nop
    hud_refresh_use_p5_stock_count:
        lui t7, (((K76PrivateMatchStorage.p5_match_record + 0x2B) + 0x8000) >> 16)
        lb t7, K76PrivateMatchStorage.p5_match_record + 0x2B & 0xFFFF(t7)
    hud_refresh_update_presence:
        jal stockhead_presence_
        nop
        j hud_refresh_advance_port
        nop
    hud_refresh_advance_port:
        addiu t0, t0, 0x6c
        addiu t1, t1, 0x1
        bne t1, t2, hud_refresh_native_stockhead_loop
        nop
        b hud_refresh_return
        nop
    hud_restore_native_stockhead_flags:
        lui t0, 0x8013
        addiu t0, t0, 0x1598
        addiu t1, r0, 0x4
    hud_restore_flag_loop:
        lw t2, 0x60(t0)
        beqz t2, hud_restore_next_port
        nop
        addiu t3, r0, 0x1
        sb t3, 0x69(t0)
    hud_restore_next_port:
        addiu t0, t0, 0x6c
        addiu t1, t1, -0x1
        bnez t1, hud_restore_flag_loop
        nop
    hud_refresh_return:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    if pc() - refresh_br_stockheads_ != 0x134 {
        error "refresh_br_stockheads_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    stocks_by_live_port_:
        lui t8, 0x8004
        lw t8, 0x66fc(t8)
    hud_live_stock_search_loop:
        beqz t8, hud_live_stock_not_found
        nop
        lw t9, 0x84(t8)
        beqz t9, hud_live_stock_advance_fighter
        nop
        lbu v1, 0xd(t9)
        beq v1, a0, hud_live_stock_found
        nop
    hud_live_stock_advance_fighter:
        b hud_live_stock_search_loop
        lw t8, 0x4(t8)
    hud_live_stock_found:
        lb v0, 0x14(t9)
        jr ra
        nop
    hud_live_stock_not_found:
        addiu v0, r0, -0x1
        jr ra
        nop
    if pc() - stocks_by_live_port_ != 0x48 {
        error "stocks_by_live_port_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    stockhead_presence_:
        bltz t7, hud_presence_clear_native_flag
        nop
        addiu t4, r0, 0x1
        sb t4, 0x69(t0)
        jr ra
        nop
    hud_presence_clear_native_flag:
        addiu t5, r0, 0x4
        beq t1, t5, hud_presence_return
        nop
        sb r0, 0x69(t0)
    hud_presence_return:
        jr ra
    if pc() - stockhead_presence_ != 0x2C {
        error "stockhead_presence_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    origin 0x00092C5C
    base 0x8011745C
    native_hud_return_:
        lw ra, 0x54(sp)
        j Global.native_entry.hud.setup_native_resume
        nop
    if pc() - native_hud_return_ != 0xC {
        error "native_hud_return_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    br_private_camera_dispatch_:
        lui t9, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t9)
        beqz t1, hud_camera_skip_private_bounds
        nop
        lw t1, K76PrivateMatchStorage.p5_active & 0xFFFF(t9)
        beqz t1, hud_camera_skip_private_bounds
        lw s0, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t9)
        beqz s0, hud_camera_skip_private_bounds
        nop
        j p5_camera_bounds_
        nop
    hud_camera_skip_private_bounds:
        j hud_camera_resume_native_update
    if pc() - br_private_camera_dispatch_ != 0x30 {
        error "br_private_camera_dispatch_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    origin 0x00092CA0
    base 0x801174A0
    camera_horizontal_extents_:
        lw t1, 0x44(s0)
        addiu t2, r0, -0x1
        beq t1, t2, hud_camera_native_horizontal_extents
        nop
        sub.s f10, f2, f6
        jr ra
        add.s f12, f2, f8
    hud_camera_native_horizontal_extents:
        sub.s f10, f2, f8
        jr ra
        add.s f12, f2, f6
    if pc() - camera_horizontal_extents_ != 0x28 {
        error "camera_horizontal_extents_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    p5_camera_bounds_:
        lb t1, 0x14(s0)
        bltz t1, hud_camera_resume_native_update
        lhu t1, 0x190(s0)
        andi t1, t1, 0xf
        bnez t1, hud_camera_resume_native_update
        lw t2, 0x4(s0)
        lw t4, 0x9c8(s0)
        beqz t4, hud_camera_resume_native_update
        lw t2, 0x74(t2)
        lw t3, 0x1c(t2)
        sw t3, 0x6c(sp)
        lw t3, 0x20(t2)
        sw t3, 0x70(sp)
        lw t3, 0x24(t2)
        sw t3, 0x74(sp)
        lwc1 f4, 0x70(sp)
        lwc1 f6, 0x8c(t4)
        jal Size.adjust_camera_center_point_
        addiu v0, s0, 0x0
        add.s f4, f4, f6
        swc1 f4, 0x70(sp)
        jal Global.native_entry.camera.private_bounds_native_query
        addiu a0, sp, 0x6c
        addiu a0, s0, 0x0
        lw a1, 0xb0(sp)
        jal Global.native_entry.camera.private_bounds_native_update
        nop
        lwc1 f2, 0x6c(sp)
        lwc1 f4, 0x70(sp)
        lui at, 0x442f
        mtc1 at, f6
        mul.s f6, f6, f0
        jal camera_horizontal_extents_
        mul.s f8, f20, f0
        c.lt.s f10, f22
        nop
        bc1tl hud_camera_update_horizontal_max
        mov.s f22, f10
    hud_camera_update_horizontal_max:
        c.lt.s f24, f12
        nop
        bc1tl hud_camera_update_vertical_min
        mov.s f24, f12
    hud_camera_update_vertical_min:
        sub.s f10, f4, f6
        add.s f12, f4, f6
        c.lt.s f10, f26
        nop
        bc1tl hud_camera_update_vertical_max
        mov.s f26, f10
    hud_camera_update_vertical_max:
        c.lt.s f28, f12
        nop
        bc1tl hud_camera_resume_native_update
        mov.s f28, f12
    hud_camera_resume_native_update:
        jal K76PrivateFighterHistory.p6_constructor_resource_bridge_
        nop
        j Global.native_entry.camera.private_bounds_resume
        nop
    if pc() - p5_camera_bounds_ != 0xE0 {
        error "p5_camera_bounds_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    private_hud_continuation_:
        jal P6MirrorP5SparseFix.clear_private_hud_and_owner_
        nop
        j private_hud_finish_
    if pc() - private_hud_continuation_ != 0xC {
        error "private_hud_continuation_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    origin 0x00092DBC
    base 0x801175BC
    native_port_field_write_:
        lbu t7, 0xd(a1)
        sltiu at, t7, 0x4
        beqz at, hud_native_port_commit_field
        nop
        j MagnifyingGlass.apply_custom_zoom_
        nop
    hud_native_port_commit_field:
        jr ra
        sw t9, 0x4(v0)
    if pc() - native_port_field_write_ != 0x20 {
        error "native_port_field_write_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    private_hud_finish_:
        jal PrivateP6HudLifecycle.p6_auxiliary_resource_setup_
        nop
        if {defined BR_NATIVE_ONLY} {
            j K76BRNativeHudTail.finish_
        } else {
            j WantedBountyRushCore.stockhead_bridge_
        }
    if pc() - private_hud_finish_ != 0xC {
        error "private_hud_finish_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    origin 0x00092E00
    base 0x80117600
    br_native_table_gate_:
        lui t0, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t0, VersusModeState.br_mode_flag & 0xFFFF(t0)
        bnez t0, hud_br_table_bypass
        nop
        lui a0, (((Toggles.entry_cinematic_entry + 4) + 0x8000) >> 16)
        lw a0, Toggles.entry_cinematic_entry + 4 & 0xFFFF(a0)
        j Camera.cinematic_entry_.cinematic_apply_entry_setting
        nop
    hud_br_table_bypass:
        j Global.native_entry.hud.native_table_bypass_resume
        ori v0, r0, 0x0
    if pc() - br_native_table_gate_ != 0x28 {
        error "br_native_table_gate_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    br_mode_dispatch_gate_:
        lui t0, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t0, VersusModeState.br_mode_flag & 0xFFFF(t0)
        bnez t0, hud_br_dispatch_private_mode
        nop
        lui at, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw at, VsRemixMenu.vs_mode_flag & 0xFFFF(at)
        j K76VsMode.versus_disable_toggle_check_value
        nop
    hud_br_dispatch_private_mode:
        j K76VsMode.versus_disable_toggle_return_zero
        nop
    if pc() - br_mode_dispatch_gate_ != 0x28 {
        error "br_mode_dispatch_gate_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    br_skip_native_clear_:
        lui t0, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t0, VersusModeState.br_mode_flag & 0xFFFF(t0)
        bnez t0, hud_br_clear_bypass
        nop
        addiu sp, sp, -0x30
        sw ra, 0x4(sp)
        j CharacterSelect.check_picker_press_.picker_save_arguments
        nop
    hud_br_clear_bypass:
        jr ra
        nop
    if pc() - br_skip_native_clear_ != 0x28 {
        error "br_skip_native_clear_ recovered size changed"
    }

    // Recovered existing native HUD/camera routine; original register and branch encodings retained.
    br_native_css_gate_:
        lui t0, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t0, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t0, hud_css_native_mode_resume
        nop
        addiu a0, r0, 0x0
        sw a0, 0x38(sp)
        lui t0, 0x8014
        sw r0, -0x4280(t0)
        j TagTeam.css.adjust_current_slot_on_stock_count_change_._end
        nop
    hud_css_native_mode_resume:
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        j TagTeam.css.adjust_current_slot_on_stock_count_change_.resume_tag_stock_picker_clamp
        nop
    if pc() - br_native_css_gate_ != 0x38 {
        error "br_native_css_gate_ recovered size changed"
    }
}
pullvar base, origin

// Existing K76 native engine hook: K76NativeHudCamera.br_private_camera_dispatch_.
OS.patch_start(0x000877B8, 0x8010BFB8)
    j K76NativeHudCamera.br_private_camera_dispatch_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76NativeHudCamera.refresh_br_stockheads_.
OS.patch_start(0x00089E90, 0x8010E690)
    j K76NativeHudCamera.refresh_br_stockheads_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76NativeHudCamera.br_stockhead_scale_.
OS.patch_start(0x0008A428, 0x8010EC28)
    j K76NativeHudCamera.br_stockhead_scale_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76NativeHudCamera.private_hud_continuation_.
OS.patch_start(0x0008AF34, 0x8010F734)
    j K76NativeHudCamera.private_hud_continuation_
OS.patch_end()

// Existing K76 native engine hook: K76NativeHudCamera.native_stockhead_position_.
OS.patch_start(0x0008B510, 0x8010FD10)
    jal K76NativeHudCamera.native_stockhead_position_
OS.patch_end()
