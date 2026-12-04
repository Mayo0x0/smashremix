scope Size {
    historical_tag_swap_cooldown:
    dw 0
    // @ Description
    // Size multipliers
    multiplier_table:
    fill 16, 0 // relocated size state

    base_multiplier_table:
    fill 16, 0 // relocated size state

    // @ Description
    // These state values are used to force a character into a predefined size through the match.
    // This always corresponds to the menu's values.
    // See state scope below.
    state_table:
    dw 0, 0, 0 // retired state storage; fourth word belongs to TagTeam.tag_setup_helper_

}
scope TagTeam {
    tag_setup_helper_:
        addiu sp, sp, -0x60
        sw ra, 0x4(sp)
        sw a0, 0x8(sp)
        sw a1, 0xc(sp)
        sw a2, 0x10(sp)
        sw a3, 0x14(sp)
        sw t0, 0x18(sp)
        sw t1, 0x1c(sp)
        sw t2, 0x20(sp)
        sw t3, 0x24(sp)
        sw t4, 0x28(sp)
        sw t5, 0x2c(sp)
        sw t6, 0x30(sp)
        sw t7, 0x34(sp)
        sw t8, 0x38(sp)
        sw t9, 0x3c(sp)
        swc1 f2, 0x40(sp)
        swc1 f4, 0x44(sp)
        swc1 f6, 0x48(sp)
        swc1 f12, 0x4c(sp)
        swc1 f14, 0x50(sp)
        ori t9, r0, 0x0
    tag_setup_iterate_size_state:
        lui t0, ((Size.state_table + 8) >> 16)
        ori t0, t0, ((Size.state_table + 8) & 0xFFFF)
        addu t0, t0, t9
        lbu t1, 0x0(t0)
        beqz t1, tag_setup_advance_native_port
        nop
        ori t2, r0, 0x1
        beq t1, t2, tag_setup_select_native_match_record
        nop
        addiu t1, t1, -0x1
        sb t1, 0x0(t0)
        b tag_setup_advance_native_port
        nop
    tag_setup_select_native_match_record:
        lui t2, (0x800A4D28 >> 16)
        ori t2, t2, (0x800A4D28 & 0xFFFF)
        ori t3, r0, 0x74
        multu t9, t3
        mflo t3
        addu t2, t2, t3
        lw t2, 0x58(t2)
        beqz t2, tag_setup_advance_native_port
        nop
        lw t3, 0x84(t2)
        bgez t3, tag_setup_advance_native_port
        nop
        lbu t4, 0xd(t3)
        bne t4, t9, tag_setup_advance_native_port
        nop
        lw t4, 0x8(t3)
        ori t5, r0, 0xc
        beq t4, t5, tag_setup_select_native_hud_record
        nop
        sb r0, 0x0(t0)
        b tag_setup_advance_native_port
        nop
    tag_setup_select_native_hud_record:
        lui t4, 0x8013
        ori t4, t4, 0x1598
        ori t5, r0, 0x6c
        multu t9, t5
        mflo t5
        addu t4, t4, t5
        lw t4, 0x60(t4)
        beqz t4, tag_setup_advance_native_port
        nop
        lw t4, 0x74(t4)
        beqz t4, tag_setup_advance_native_port
        nop
        lw t5, 0x9c8(t3)
        beqz t5, tag_setup_advance_native_port
        nop
        lui t7, 0x8000
        sltu t8, t5, t7
        bnez t8, tag_setup_advance_native_port
        lui t7, 0x8080
        sltu t8, t5, t7
        beqz t8, tag_setup_advance_native_port
        nop
        lw t5, 0x340(t5)
        beqz t5, tag_setup_advance_native_port
        nop
        lui t7, 0x8000
        sltu t8, t5, t7
        bnez t8, tag_setup_advance_native_port
        lui t7, 0x8080
        sltu t8, t5, t7
        beqz t8, tag_setup_advance_native_port
        nop
        lw t6, 0x8(t5)
        beqz t6, tag_setup_advance_native_port
        nop
        lui t7, 0x8000
        sltu t8, t6, t7
        bnez t8, tag_setup_advance_native_port
        lui t7, 0x8080
        sltu t8, t6, t7
        beqz t8, tag_setup_advance_native_port
        nop
        lw t7, 0x34(t6)
        beqz t7, tag_setup_advance_native_port
        nop
        lui t5, 0x8000
        sltu t8, t7, t5
        bnez t8, tag_setup_advance_native_port
        lui t5, 0x8080
        sltu t8, t7, t5
        beqz t8, tag_setup_advance_native_port
        nop
        lh a0, 0x14(t4)
        lh a1, 0x16(t4)
        sw t7, 0x44(t4)
        lh a2, 0x4(t6)
        bnezl a0, tag_setup_check_zero_size_value
        sh a2, 0x14(t4)
    tag_setup_check_zero_size_value:
        beqzl a0, tag_setup_copy_size_fields
        sw r0, 0x18(t4)
    tag_setup_copy_size_fields:
        lh a3, 0x6(t6)
        sh a3, 0x16(t4)
        mtc1 a0, f2
        cvt.s.w f2, f2
        mtc1 a1, f4
        cvt.s.w f4, f4
        mtc1 a2, f12
        cvt.s.w f12, f12
        mtc1 a3, f14
        cvt.s.w f14, f14
        lui t7, 0x3f00
        mtc1 t7, f6
        sub.s f2, f2, f12
        sub.s f4, f4, f14
        mul.s f2, f2, f6
        mul.s f4, f4, f6
        lwc1 f12, 0x58(t4)
        lwc1 f14, 0x5c(t4)
        add.s f2, f12, f2
        add.s f4, f14, f4
        swc1 f2, 0x58(t4)
        swc1 f4, 0x5c(t4)
        lw t7, 0x2c(t6)
        sw t7, 0x3c(t4)
        lhu t7, 0x24(t4)
        andi t7, t7, 0xfffb
        sh t7, 0x24(t4)
        sb r0, 0x0(t0)
    tag_setup_advance_native_port:
        addiu t9, t9, 0x1
        sltiu t1, t9, 0x4
        bnez t1, tag_setup_iterate_size_state
        nop
        lwc1 f14, 0x50(sp)
        lwc1 f12, 0x4c(sp)
        lwc1 f6, 0x48(sp)
        lwc1 f4, 0x44(sp)
        lwc1 f2, 0x40(sp)
        lw t9, 0x3c(sp)
        lw t8, 0x38(sp)
        lw t7, 0x34(sp)
        lw t6, 0x30(sp)
        lw t5, 0x2c(sp)
        lw t4, 0x28(sp)
        lw t3, 0x24(sp)
        lw t2, 0x20(sp)
        lw t1, 0x1c(sp)
        lw t0, 0x18(sp)
        lw a3, 0x14(sp)
        lw a2, 0x10(sp)
        lw a1, 0xc(sp)
        lw a0, 0x8(sp)
        lw ra, 0x4(sp)
        addiu sp, sp, 0x60
        jr ra
        nop
    if pc() - tag_setup_helper_ != 0x2B0 {
        error "tag_setup_helper_ recovered size changed"
    }

    include "../../SinglePlayer/MasterHandIdleGuard.asm"
    initial_slots:
    db 0, 1, 2, 3, 4, 5
    db 0, 1, 2, 3, 4, 5
    db 0, 1, 2, 3, 4, 5
    db 0, 1, 2, 3, 4, 5
}
