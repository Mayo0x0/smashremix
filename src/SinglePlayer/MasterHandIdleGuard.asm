    // Existing mode and Master Hand check before choosing the native fighter callback.
    boss_native_entry_guard_:
        lui t6, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t6, VsRemixMenu.vs_mode_flag & 0xFFFF(t6)
        ori t7, r0, 0x2
        beq t6, t7, tag_setup_boss_check_fighter_struct
        nop
        lui t6, ((Global.current_screen + 0x8000) >> 16)
        lb t6, Global.current_screen & 0xFFFF(t6)
        ori t7, r0, 0x36
        bne t6, t7, tag_setup_boss_resume_native_entry
        nop
    tag_setup_boss_check_fighter_struct:
        lw v0, 0x84(a0)
        beqz v0, tag_setup_boss_resume_native_entry
        nop
        lw t6, 0x8(v0)
        ori t7, r0, 0xc
        bne t6, t7, tag_setup_boss_resume_native_entry
        nop
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw a0, 0x18(sp)
        jal SinglePlayerModes.mh_refresh_target_
        nop
        lw a0, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        j Global.native_entry.boss.revival_clear_resume
        nop
    tag_setup_boss_resume_native_entry:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j Global.native_entry.boss.tag_setup_native_idle_resume
        nop
        nop
    if pc() - boss_native_entry_guard_ != 0x80 {
        error "boss_native_entry_guard_ recovered size changed"
    }
