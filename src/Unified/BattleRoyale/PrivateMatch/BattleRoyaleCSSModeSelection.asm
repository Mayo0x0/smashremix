scope K76NativeMatchHistory {
    br_css_title_and_mode_selection_:
        addiu sp, sp, -0x10
        sw ra, 0xc(sp)
        jal K76RemixMenuDispatch.remix_dispatch_render_private_button_entry
        nop
        lw ra, 0xc(sp)
        addiu sp, sp, 0x10
        jr ra
        lw at, 0x4(sp)
        lui t0, ((Global.current_screen + 0x8000) >> 16)
        lb t0, Global.current_screen & 0xFFFF(t0)
        ori t1, r0, 0x16
        bne t0, t1, br_css_resume_native_title
        nop
        lw t0, 0x84(a0)
        beqz t0, br_css_resume_native_title
        nop
        lw t1, 0x8(t0)
        ori t2, r0, 0xc
        bne t1, t2, br_css_resume_native_title
        nop
        j Global.native_entry.boss.action_dispatch_boss_path
        nop
    br_css_resume_native_title:
        j Global.native_entry.boss.action_dispatch_native_path
        nop
}
