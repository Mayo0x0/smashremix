// Existing boss floor helper directly following the native Random module.
scope K76ResidualRoutines {

    // Scene gate for existing boss floor adjustment.
    boss_scene_gate_:
        lui t6, ((Global.current_screen + 0x8000) >> 16)
        lb t6, Global.current_screen & 0xFFFF(t6)
        ori t7, r0, 0x16
        beq t6, t7, boss_floor_adjustment_
        nop
        ori t7, r0, 0x36
        bne t6, t7, continue_stock_icon_dispatch
        addiu t7, r0, 0x2
    if pc() - boss_scene_gate_ != 0x20 {
        error "boss_scene_gate_ recovered size changed"
    }

    // Call native floor update and preserve the existing coordinate bounds checks.
    // a0 = fighter object; preserve ra and s0 around the native update.
    // Apply the original vertical correction only after all pointer, sign, and magnitude checks.
    boss_floor_adjustment_:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        or s0, a0, r0
        beqz s0, continue_native_null_owner_path
        nop
        or a0, s0, r0
        jal Global.native_entry.boss.floor_adjustment_native_call
        nop
        lw t0, 0x84(s0)
        beqz t0, restore_floor_helper_frame
        nop
        lw t1, 0x74(s0)
        beqz t1, restore_floor_helper_frame
        nop
        lw t2, 0xec(t0)
        bltz t2, restore_floor_helper_frame
        nop
        lw t3, 0xf0(t0)
        bgez t3, restore_floor_helper_frame
        nop
        sll t4, t3, 0x1
        srl t4, t4, 0x1
        lui t5, 0x47c3
        ori t5, t5, 0x5000
        sltu at, t5, t4
        bnez at, restore_floor_helper_frame
        nop
        lwc1 f0, 0x20(t1)
        mtc1 t3, f2
        lui t6, 0x453b
        ori t6, t6, 0x8000
        mtc1 t6, f4
        add.s f6, f2, f4
        add.s f0, f0, f6
        mfc1 t7, f0
        sll t8, t7, 0x1
        srl t8, t8, 0x1
        sltu at, t5, t8
        bnez at, restore_floor_helper_frame
        nop
        swc1 f0, 0x20(t1)
        sw t6, 0xf0(t0)
    restore_floor_helper_frame:
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        jr ra
        addiu sp, sp, 0x20
    continue_native_null_owner_path:
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        j Global.native_entry.boss.floor_null_owner_resume
        nop
    continue_stock_icon_dispatch:
        j K76TagStockIcons.stock_icon_dispatch_
        nop
    if pc() - boss_floor_adjustment_ != 0xD8 {
        error "boss_floor_adjustment_ recovered size changed"
    }

    // Existing first input entry; route CPU and toggle state through native continuation.
}
