scope WantedNativeSubmenu {
    // Independent page identity: set only by BR parent and Tug parent clicks;
    // an inner row leaves identity intact for CSS -> Back navigation.
    page_active_:
    dw 0
    // Native sixteens-byte-per-row descriptors. First 2 reuse precisely
    // DK's known-good row creators. Third is independent and its native
    // callback/label have unique source ownership.

    rows_:
        dw shared_child_creator_
        db 0x10, 0x00, 0x02, 0x00
        dh 0x42BE, 0x41D8
        dw 0x00000000
        dw shared_child_creator_
        db 0x10, 0x00, 0x02, 0x00
        dh 0x42BE, 0x4270
        dw 0x00000000
        dw shared_child_creator_
        db 0x10, 0x00, 0x02, 0x00
        dh 0x42BE, 0x42BA
        dw 0x00000000

    include "NativeTitleSelection.asm"

    select_table_:
        // Branch only on the native page id and WANTED page owner, not on
        // the DK row, selection or mode state.
        lui t7, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t7, VsRemixMenu.page_flag & 0xFFFF(t7)
        ori t8, r0, 2
        bne t7, t8, _original
        nop
        li t7, page_active_
        lw t7, 0(t7)
        beqz t7, _original
        nop
        li at, rows_
        jr ra
        nop
    _original:
        // Original two displaced instructions, rejoin native selector.
        lui t7, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t7, VsRemixMenu.page_flag & 0xFFFF(t7)
        j K76RemixMenuDispatch.menu_descriptor_select
        nop

    select_mode_:
        // Preserve the working native click contract and all three mode
        // flags (BR, DK, WANTED); only table pointer comparisons change.
        li v0, VsRemixMenu.vs_mode_flag
        sw a0, 0(v0)
        li t0, VsRemixMenu.tag_tug_flag
        sw r0, 0(t0)
        li t1, VsRemixMenu.tag_tug_button_record
        bne at, t1, _not_tag_tug
        nop
        ori t2, r0, 1
        sw t2, 0(t0)
    _not_tag_tug:
        li t0, VersusModeState.br_mode_flag
        sw r0, 0(t0)
        li t1, rows_
        bne at, t1, _not_br
        nop
        ori t2, r0, 1
        sw t2, 0(t0)
    _not_br:
        li t0, page_active_
        li t1, K76RemixMenuDispatch.br_parent_descriptor
        bne at, t1, _not_br_parent
        nop
        ori t2, r0, 1
        sw t2, 0(t0)
        li t3, VersusModeState.subpage_is_br
        sw t2, 0(t3)   // preserve historical non-menu flag owner
    _not_br_parent:
        li t1, K76RemixMenuDispatch.tug_parent_descriptor
        bne at, t1, _not_tug_parent
        nop
        sw r0, 0(t0)
        li t3, VersusModeState.subpage_is_br
        sw r0, 0(t3)
    _not_tug_parent:
        li t0, VersusModeState.draft_selected
        sw r0, 0(t0)
        li t1, rows_ + 0x10
        bne at, t1, _not_draft
        nop
        ori t2, r0, 1
        sw t2, 0(t0)
    _not_draft:
        li t0, VersusModeState.wanted_selected
        sw r0, 0(t0)
        li t1, rows_ + 0x20
        bne at, t1, _done
        nop
        ori t2, r0, 1
        sw t2, 0(t0)
        li t1, Global.vs.stocks
        sb r0, 0(t1)
        li t1, 0x8013BD80
        sw r0, 0(t1)
    _done:
        jr ra
        nop

    // 0x80504228..429F is an internal allocation gap; no B9 or A9 scratch used.
    // The native click return values are filtered, not the CSS redraw; a
    // rejected press does not increment/decrement or make a tick sound.

    stock_arrow_left_:
        addiu sp, sp, -0x10
        sw ra, 0x0C(sp)
        jal Global.native_entry.css.left_stock_arrow_hit_test              // original native left-arrow hit test
        nop
        b _filter_stock_arrow
        nop
    stock_arrow_right_:
        addiu sp, sp, -0x10
        sw ra, 0x0C(sp)
        jal Global.native_entry.css.right_stock_arrow_hit_test              // original native right-arrow hit test
        nop
    _filter_stock_arrow:
        sw t0, 0x08(sp)             // preserve original hit-test t0 result
        li t0, VersusModeState.wanted_selected
        lw t0, 0(t0)
        beqz t0, _stock_arrow_return
        nop
        move v0, r0                 // WANTED rejects a stock adjustment
    _stock_arrow_return:
        lw t0, 0x08(sp)
        lw ra, 0x0C(sp)
        jr ra
        addiu sp, sp, 0x10

    draw_page_:
        // Native page constructor. Choose two (Tug) vs three (BR) *once*
        // before any row is allocated. No late third-row conditional call;
        // all three BR objects are registered by the same native 80132168
        // routine, at consecutive native indices 0, 1, 2.
        li t8, page_active_
        lw t8, 0(t8)
        beqz t8, _two_rows
        nop
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 1
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 2
        j VsRemixMenu.render_menu_buttons_._finish
        nop
    _two_rows:
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 0
        jal VsRemixMenu.create_menu_button_
        ori a0, r0, 1
        j VsRemixMenu.render_menu_buttons_._finish
        nop

    max_cursor_:
        li t8, page_active_
        lw t8, 0(t8)
        beqz t8, _two
        nop
        jr ra
        ori at, r0, 2
    _two:
        jr ra
        ori at, r0, 1

    scroll_cursor_:
        li t8, page_active_
        lw t8, 0(t8)
        beqz t8, _two_scroll
        nop
        jr ra
        ori at, r0, 1
    _two_scroll:
        jr ra
        ori at, r0, 0

    up_wrap_:
        li t8, page_active_
        lw t8, 0(t8)
        beqz t8, _two_up
        nop
        jr ra
        ori t7, r0, 2
    _two_up:
        jr ra
        ori t7, r0, 1

    // Three native row constructors shared: original byte-identical prefix,
    // ROM address = 02E00000 + native row index * 0x2000, same IA4 DMA,
    // and original row-specific coordinates. Only a0/a2 and t9 are used
    // by the new calculations; native row index is already on stack+0x20.
    shared_child_creator_:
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
        lui at, (K76RemixMenuDispatch.remix_menu_positions >> 16)
        ori at, at, (K76RemixMenuDispatch.remix_menu_positions & 0xFFFF)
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
        lui t7, 0x8013
        lw t7, 0x4948(t7)
        lw a0, 0x20(sp)
        or a1, r0, r0
        beql t7, a0, wanted_child_apply_toggle
        ori a1, r0, 0x1
    wanted_child_apply_toggle:
        jal Global.native.update_vs_menu_button_
        lw a0, 0x24(sp)
        ori a0, r0, 0x780
        jal Global.native.allocate_heap_
        ori a1, r0, 0x10
        sw v0, 0x14(sp)
        lw a2,0x20(sp)
        lui a0,(BattleRoyaleTitles.menu_title >> 16)
        sll a2,a2,13
        addu a0,a0,a2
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
        lw t9,0x20(sp)
        nop
        beqz t9,_br_coords
        addiu t9,t9,-1
        beqz t9,_dk_coords
        nop
        lui t9,0x42B2
        sw t9,0x58(v0)
        b _row_y
        lui t9,0x42BA
    _br_coords:
        lui t9,0x4300
        sw t9,0x58(v0)
        b _row_y
        lui t9,0x41D8
    _dk_coords:
        lui t9,0x42DE
        sw t9,0x58(v0)
        lui t9,0x4270
    _row_y:
        sw t9,0x5C(v0)
        ori t2, r0, 0xff
        sw t2, 0x28(v0)
        j VsRemixMenu.create_menu_button_._finish
        nop // mandatory native tail-jump delay slot
    packed_end_:
}
