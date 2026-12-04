// Existing K76 resident source; emitted in the original layout order.
scope K76RemixMenuDispatch {
    // Existing second-page menu label positions: pairs of high-half floats.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
}
include "../BattleRoyale/PrivateMatch/BattleRoyaleState.asm"
scope K76RemixMenuDispatch {
    remix_menu_positions:
        dh 0x42F0, 0x41B0
        dh 0x42CC, 0x425C
        dh 0x42A8, 0x42B0
        dh 0x4284, 0x42F2
        dh 0x4240, 0x431A
        dh 0x41F0, 0x433B
    // Same native descriptor schema as VsRemixMenu.menu_button_table.
    remix_menu_descriptors:
        dw 0; db 0x10, 1, 1, 1; dh 0x4304, 0x41D8; dw 0x00006760
        dw 0; db 0x10, 2, 1, 0; dh 0x430A, 0x4268; dw 0x00007D38
    br_parent_descriptor:
        dw br_menu_button_render_; db 0x09, 0, 2, 0; dh 0x0000, 0x0000; dw 0x00000000
        dw 0; db 0x10, 3, 1, 0; dh 0x429A, 0x42F8; dw 0x000084B8
        dw 0; db 0x10, 4, 1, 0; dh 0x4288, 0x431D; dw 0x00008C38
    tug_parent_descriptor:
        dw 0; db 0x09, 0, 2, 0; dh 0x4268, 0x433E; dw 0x000093B8

    // Select existing native/BR/other menu descriptors and title resources.
    vs_menu_descriptor_and_title_dispatch_:
        j WantedNativeSubmenu.select_table_
        nop
    menu_descriptor_select:
        beqz t7, remix_dispatch_select_native_descriptors
        ori t8, r0, 0x1
        beq t7, t8, remix_dispatch_select_remix_descriptors
        nop
        lui at, (VsRemixMenu.tug_menu_button_table >> 16)
        ori at, at, (VsRemixMenu.tug_menu_button_table & 0xFFFF)
        jr ra
        nop
    remix_dispatch_select_remix_descriptors:
        lui at, (remix_menu_descriptors >> 16)
        ori at, at, (remix_menu_descriptors & 0xFFFF)
        jr ra
        nop
    remix_dispatch_select_native_descriptors:
        lui at, (VsRemixMenu.menu_button_table >> 16)
        ori at, at, (VsRemixMenu.menu_button_table & 0xFFFF)
        jr ra
        nop
    menu_title_select:
        lui t7, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t7, VsRemixMenu.page_flag & 0xFFFF(t7)
        ori t8, r0, 0x1
        beq t7, t8, remix_dispatch_select_remix_positions
        nop
        lui at, 0x8013
        ori at, at, 0x2154
        jr ra
        nop
    remix_dispatch_select_remix_positions:
        lui at, (remix_menu_positions >> 16)
        ori at, at, (remix_menu_positions & 0xFFFF)
        jr ra
        nop
    menu_button_setup_adapter_:
        lui t0, 0x8013
        ori t0, t0, 0x4940
        sw t0, 0x10(t6)
        lui t0, 0x8013
        ori t0, t0, 0x4944
        sw t0, 0x14(t6)
        jr ra
        addiu v1, v1, 0x4980
    if pc() - remix_menu_positions != 0x114 {
        error "vs_menu_descriptor_and_title_dispatch_ recovered size changed"
    }

    // Return original mode-dependent row/count bounds.
    vs_menu_count_dispatch_:
        lui t8, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t8, VsRemixMenu.page_flag & 0xFFFF(t8)
        beqz t8, remix_dispatch_button_count_four
        ori t9, r0, 0x1
        beq t8, t9, remix_dispatch_button_count_five
        nop
        j WantedNativeSubmenu.up_wrap_
        nop
    remix_dispatch_button_count_five:
        jr ra
        ori t7, r0, 0x5
    remix_dispatch_button_count_four:
        jr ra
        ori t7, r0, 0x4
    menu_secondary_row_count:
        lui t8, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t8, VsRemixMenu.page_flag & 0xFFFF(t8)
        beqz t8, remix_dispatch_secondary_count_four
        ori t9, r0, 0x1
        beq t8, t9, remix_dispatch_secondary_count_five
        nop
        j WantedNativeSubmenu.max_cursor_
        nop
    remix_dispatch_secondary_count_five:
        jr ra
        ori at, r0, 0x5
    remix_dispatch_secondary_count_four:
        jr ra
        ori at, r0, 0x4
    menu_last_row_index:
        lui t8, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t8, VsRemixMenu.page_flag & 0xFFFF(t8)
        beqz t8, remix_dispatch_last_index_three
        ori t9, r0, 0x1
        beq t8, t9, remix_dispatch_last_index_four
        nop
        j WantedNativeSubmenu.scroll_cursor_
        nop
    remix_dispatch_last_index_four:
        jr ra
        ori at, r0, 0x4
    remix_dispatch_last_index_three:
        jr ra
        ori at, r0, 0x3
    menu_mode_write_adapter_:
        j WantedNativeSubmenu.select_mode_
        nop
    if pc() - remix_menu_positions != 0x1AC {
        error "vs_menu_count_dispatch_ recovered size changed"
    }

    // Update original mode and Tag Tug/BR flags from selected descriptor.
    vs_mode_flag_selection_:
        sw a0, 0x0(v0)
        lui t0, (K76NativeMatchHistory.VS_MODE_FLAG >> 16)
        ori t0, t0, (K76NativeMatchHistory.VS_MODE_FLAG & 0xFFFF)
        sw r0, 0x0(t0)
        lui t1, (VsRemixMenu.tag_tug_button_record >> 16)
        ori t1, t1, (VsRemixMenu.tag_tug_button_record & 0xFFFF)
        bne at, t1, remix_dispatch_clear_br_mode_flag
        nop
        ori t2, r0, 0x1
        sw t2, 0x0(t0)
    remix_dispatch_clear_br_mode_flag:
        lui t0, (K76NativeMatchHistory.BR_MODE_FLAG >> 16)
        ori t0, t0, (K76NativeMatchHistory.BR_MODE_FLAG & 0xFFFF)
        sw r0, 0x0(t0)
        lui t1, ((K76RemixMenuDispatch.br_parent_descriptor) >> 16)
        ori t1, t1, ((K76RemixMenuDispatch.br_parent_descriptor) & 0xFFFF)
        bne at, t1, remix_dispatch_mode_selection_return
        nop
        ori t2, r0, 0x1
        sw t2, 0x0(t0)
    remix_dispatch_mode_selection_return:
        jr ra
        nop
    if pc() - remix_menu_positions != 0x200 {
        error "vs_mode_flag_selection_ recovered size changed"
    }

    // Call original mode-dependent menu setup for each existing row.
    vs_menu_mode_setup_dispatch_:
        lui t0, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.page_flag & 0xFFFF(t0)
        beqz t0, remix_dispatch_setup_native_menu
        ori t1, r0, 0x2
        beq t0, t1, remix_dispatch_setup_wanted_submenu
        nop
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x0
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x1
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x2
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x3
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x4
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x5
        j VsRemixMenu.render_menu_buttons_._finish
        nop
    remix_dispatch_setup_native_menu:
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x0
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x1
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x2
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x3
        j VsRemixMenu.render_menu_buttons_._return
        nop
    remix_dispatch_setup_wanted_submenu:
        j WantedNativeSubmenu.draw_page_
        nop
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0x1
        j VsRemixMenu.render_menu_buttons_._finish
        nop
    if pc() - remix_menu_positions != 0x290 {
        error "vs_menu_mode_setup_dispatch_ recovered size changed"
    }

    // Existing sprite and button rendering for Battle Royale mode, including original title allocation and coordinate writes.
    br_menu_button_render_:
        or a0, r0, r0
        or a1, r0, r0
        addiu a2, r0, 0x4
        jal Render.CREATE_OBJECT_
        lui a3, 0x8000
        sw v0, 0x24(sp)
        lw t6, 0x20(sp)
        sll t6, t6, 0x2
        lui t0, 0x8013
        ori t0, t0, 0x4930
        addu t0, t0, t6
        sw v0, 0x0(t0)
        lw t0, 0x18(sp)
        sw t0, 0x84(v0)
        or a0, v0, r0
        lui a1, ((Render.TEXTURE_RENDER_) >> 16)
        ori a1, a1, (Render.TEXTURE_RENDER_ & 0xFFFF)
        addiu a2, r0, 0x2
        addiu t6, r0, -0x1
        sw t6, 0x10(sp)
        jal Render.DISPLAY_INIT_
        lui a3, 0x8000
        lui at, (remix_menu_positions >> 16)
        ori at, at, (remix_menu_positions & 0xFFFF)
        lw t6, 0x20(sp)
        sll t6, t6, 0x2
        addu at, at, t6
        lw a0, 0x24(sp)
        lhu a1, 0x0(at)
        sll a1, a1, 0x10
        lhu a2, 0x2(at)
        sll a2, a2, 0x10
        jal Global.native.make_vs_menu_button_
        addiu a3, r0, 0x11
        lui t7, 0x8013
        lw t7, 0x4948(t7)
        lw a0, 0x20(sp)
        or a1, r0, r0
        beql t7, a0, remix_dispatch_render_button_780
        ori a1, r0, 0x1
    remix_dispatch_render_button_780:
        jal Global.native.update_vs_menu_button_
        lw a0, 0x24(sp)
        ori a0, r0, 0x780
        jal Global.native.allocate_heap_
        ori a1, r0, 0x10
        sw v0, 0x14(sp)
        lui a0, (BattleRoyaleTitles.menu_title >> 16)
        ori a0, a0, (BattleRoyaleTitles.menu_title & 0xFFFF)
        or a1, v0, r0
        jal Global.dma_copy_
        ori a2, r0, 0x780
        lw t0, 0x14(sp)
        sw t0, 0x738(t0)
        addiu t1, t0, 0x730
        sw t1, 0x774(t0)
        lw a0, 0x24(sp)
        jal Render.TEXTURE_INIT_
        addiu a1, t0, 0x740
        ori t2, r0, 0x201
        sh t2, 0x24(v0)
        lui t9, 0x42be
        ori t9, t9, 0x0
        sw t9, 0x58(v0)
        lui t9, 0x42b6
        ori t9, t9, 0x0
        sw t9, 0x5c(v0)
        ori t2, r0, 0xff
        sw t2, 0x28(v0)
        j VsRemixMenu.create_menu_button_._finish
        nop
    remix_dispatch_render_private_button_entry:
        addiu sp, sp, -0x30
        sw ra, 0x2c(sp)
        sw t0, 0x28(sp)
        sw t2, 0x24(sp)
        jal K76TagRosterSelection.sync_remix_match_state_
        sw v0, 0x20(sp)
        lui t3, 0x8014
        lw t3, -0x4250(t3)
        beqz t3, remix_dispatch_render_private_button_restore_registers
        nop
        lw t4, 0x74(t3)
        beqz t4, remix_dispatch_render_private_button_restore_registers
        nop
        lw t5, 0x44(t4)
        lui t6, 0x801b
        ori t6, t6, 0x6b70
        bne t5, t6, remix_dispatch_render_private_button_restore_registers
        nop
        sw t4, 0x1c(sp)
        ori a0, r0, 0x780
        jal Global.native.allocate_heap_
        ori a1, r0, 0x10
        sw v0, 0x18(sp)
        jal WantedNativeSubmenu.choose_css_title_rom_
        nop
        addu a1, v0, r0
        jal Global.dma_copy_
        ori a2, r0, 0x780
        lw t5, 0x18(sp)
        sw t5, 0x738(t5)
        lw t4, 0x1c(sp)
        lw t6, 0x744(t5)
        sw t6, 0x14(t4)
        addiu t6, t5, 0x730
        sw t6, 0x44(t4)
    remix_dispatch_render_private_button_restore_registers:
        lw t0, 0x28(sp)
        lw t2, 0x24(sp)
        lw v0, 0x20(sp)
        lw ra, 0x2c(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - remix_menu_positions != 0x44C {
        error "br_menu_button_render_ recovered size changed"
    }

    // Existing CSS title wrapper and BR/Draft King selection helpers.
}
