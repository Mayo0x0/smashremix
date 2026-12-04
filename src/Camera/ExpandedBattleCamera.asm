// Included inside Camera; original resident emission order.
    // Master Hand camera gate. a0 = fighter GObj; result v0 is 1 only in VS,
    // with a negative fighter-record pointer, character BOSS and >=3 eligible objects.
    // Walk the native fighter GObj list via +4; +0x84 is the fighter record.
    // The low nibble of fighter+0x190 excludes value 1. No extra state is allocated.
    // Scratch: t0-t4, v0; no callee-saved registers are modified.
    should_expand_boss_camera_:
        lui t0, ((Global.current_screen) >> 16)
        ori t0, t0, (Global.current_screen & 0xFFFF)
        lbu t0, 0x0(t0)
        ori t1, r0, Global.screen.VS_BATTLE
        bne t0, t1, boss_camera_return_no_expansion
        nop
        beqz a0, boss_camera_return_no_expansion
        nop
        lw t0, 0x84(a0)
        bgez t0, boss_camera_return_no_expansion
        nop
        lw t1, 0x8(t0)
        ori t2, r0, Character.id.BOSS
        bne t1, t2, boss_camera_return_no_expansion
        nop
        lui t0, 0x8004
        ori t0, t0, 0x66fc
        lw t0, 0x0(t0)
        or t1, r0, r0
    boss_camera_count_fighter_loop:
        beqz t0, boss_camera_check_minimum_fighters
        nop
        lw t2, 0x84(t0)
        bgez t2, boss_camera_count_next_fighter
        nop
        lhu t3, 0x190(t2)
        andi t3, t3, 0xf
        ori t4, r0, 0x1
        beq t3, t4, boss_camera_count_next_fighter
        nop
        addiu t1, t1, 0x1
    boss_camera_count_next_fighter:
        lw t0, 0x4(t0)
        b boss_camera_count_fighter_loop
        nop
    boss_camera_check_minimum_fighters:
        sltiu t0, t1, 0x3
        bnez t0, boss_camera_return_no_expansion
        nop
        ori v0, r0, 0x1
        jr ra
        nop
    boss_camera_return_no_expansion:
        or v0, r0, r0
        jr ra
        nop

    // First native camera entry: preserve ra around the gate. On true, invoke
    // native mode reselection from the stored camera selector; on false replay
    // the displaced stack/ra prologue before resuming 0x8010CF4C.
    boss_camera_hook_1_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        jal should_expand_boss_camera_
        nop
        lw ra, 0x14(sp)
        addiu sp, sp, 0x18
        beqz v0, boss_camera_hook_1_native_prologue
        nop
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        jal Global.native_entry.camera.boss_camera_expanded_update
        nop
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    boss_camera_hook_1_native_prologue:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j Global.native_entry.camera.boss_first_hook_resume
        nop

    // Second native camera entry: same gate and frame; its normal continuation
    // writes a different native camera record (see native interface contracts).
    boss_camera_hook_2_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        jal should_expand_boss_camera_
        nop
        lw ra, 0x14(sp)
        addiu sp, sp, 0x18
        beqz v0, boss_camera_hook_2_native_prologue
        nop
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        jal Global.native_entry.camera.boss_camera_expanded_update
        nop
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    boss_camera_hook_2_native_prologue:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j Global.native_entry.camera.boss_second_hook_resume
        nop

    // a0/a1 = native XYZ bounds pointers. In VS with >=3 eligible fighter
    // GObjs, use stage bounds instead; otherwise forward both original pointers.
    // Preserve ra and argument slots across the count; no local result consumed.
    battle_camera_dispatch_:
        addiu sp, sp, -0x28
        sw ra, 0x1c(sp)
        sw a0, 0x20(sp)
        sw a1, 0x24(sp)
        lui t0, ((Global.current_screen) >> 16)
        ori t0, t0, (Global.current_screen & 0xFFFF)
        lbu t0, 0x0(t0)
        ori t1, r0, Global.screen.VS_BATTLE
        bne t0, t1, battle_camera_call_native
        nop
        lui t0, 0x8004
        ori t0, t0, 0x66fc
        lw t0, 0x0(t0)
        or t1, r0, r0
    battle_camera_count_fighter_loop:
        beqz t0, battle_camera_choose_zoom
        nop
        lw t2, 0x84(t0)
        bgez t2, battle_camera_count_next_fighter
        nop
        lhu t3, 0x190(t2)
        andi t3, t3, 0xf
        ori t4, r0, 0x1
        beq t3, t4, battle_camera_count_next_fighter
        nop
        addiu t1, t1, 0x1
    battle_camera_count_next_fighter:
        lw t0, 0x4(t0)
        b battle_camera_count_fighter_loop
        nop
    battle_camera_choose_zoom:
        sltiu t0, t1, 0x3
        bnez t0, battle_camera_call_native
        nop
        jal zoom_to_stage_bounds_
        nop
        b battle_camera_restore_return
        nop
    battle_camera_call_native:
        lw a0, 0x20(sp)
        lw a1, 0x24(sp)
        jal Global.native_entry.camera.update_from_bounds
        nop
    battle_camera_restore_return:
        lw ra, 0x1c(sp)
        jr ra
        addiu sp, sp, 0x28

    // No input arguments. Read signed halfword bounds at ground-data +0x9A..0xA4,
    // convert to two three-float stack vectors, and pass them in a0/a1 to the
    // native camera bounds setter. Return with the original stack and ra.
    zoom_to_stage_bounds_:
        addiu sp, sp, -0x80
        sw ra, 0x7c(sp)
        addiu a0, sp, 0x68
        addiu a1, sp, 0x5c
        lui v0, 0x8013
        lw v0, 0x1300(v0)
        lh t6, 0x9a(v0)
        mtc1 t6, f4
        nop
        cvt.s.w f6, f4
        swc1 f6, 0x68(sp)
        lh t6, 0x9c(v0)
        mtc1 t6, f4
        nop
        cvt.s.w f6, f4
        swc1 f6, 0x6c(sp)
        lh t6, 0x9e(v0)
        mtc1 t6, f4
        nop
        cvt.s.w f6, f4
        swc1 f6, 0x70(sp)
        lh t6, 0xa0(v0)
        mtc1 t6, f4
        nop
        cvt.s.w f6, f4
        swc1 f6, 0x5c(sp)
        lh t6, 0xa2(v0)
        mtc1 t6, f4
        nop
        cvt.s.w f6, f4
        swc1 f6, 0x60(sp)
        lh t6, 0xa4(v0)
        mtc1 t6, f4
        nop
        cvt.s.w f6, f4
        jal Global.native_entry.camera.update_from_bounds
        swc1 f6, 0x64(sp)
        lw ra, 0x7c(sp)
        jr ra
        addiu sp, sp, 0x80
    if pc() - zoom_to_stage_bounds_ != 0xA0 {
        error "zoom_to_stage_bounds_ recovered size changed"
    }
