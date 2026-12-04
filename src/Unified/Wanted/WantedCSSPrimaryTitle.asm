scope NativeBountyCSSPrimaryTitle {
    install_before_first_draw_:
        addiu sp, sp, -0x80
        sw ra, 0x7C(sp)
        sw v0, 0x78(sp)  // original native FFA title GObj
        sw v1, 0x74(sp)
        sw a0, 0x70(sp)
        sw a1, 0x6C(sp)
        sw a2, 0x68(sp)
        sw a3, 0x64(sp)
        sw t0, 0x60(sp)
        sw t1, 0x5C(sp)
        sw t2, 0x58(sp)
        sw t3, 0x54(sp)
        sw t4, 0x50(sp)
        sw t5, 0x4C(sp)
        sw t6, 0x48(sp)
        sw t7, 0x44(sp)
        sw t8, 0x40(sp)
        sw t9, 0x3C(sp)
        // Reproduce the displaced native SObj load before any other work.
        lw t6, 0x0074(v0)
        nop                    // load interlock
        sw t6, 0x38(sp)
        // K75: the native title constructor owns the lifetime of all CSS
        // title caches. A new native title retires the previous scene's
        // texture/SObj/process references BEFORE any custom replacement.
        // This is inline creation-time initialization, not a new teardown
        // callback. It intentionally does NOT clear the R-toggle at 530C.
        lui t0, (((WantedCSSRuntimeStorage.title_gobj) + 0x8000) >> 16)
        sw r0, WantedCSSRuntimeStorage.title_gobj & 0xFFFF(t0)
        sw r0, WantedCSSRuntimeStorage.title_sobj & 0xFFFF(t0)
        sw r0, WantedCSSRuntimeStorage.redraw_cache & 0xFFFF(t0)
        sw r0, WantedCSSRuntimeStorage.update_object & 0xFFFF(t0)
        lui t0, (((WantedCSSTitleCache.sprite_pointer) + 0x8000) >> 16)
        sw r0, WantedCSSTitleCache.sprite_pointer & 0xFFFF(t0)
        sw r0, WantedCSSTitleCache.sprite_identity & 0xFFFF(t0)
        sw r0, WantedCSSTitleCache.descriptor_state & 0xFFFF(t0)
        sw r0, WantedCSSTitleCache.texture_geometry & 0xFFFF(t0)
        lui t0, ((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t0, VersusModeState.wanted_selected & 0xFFFF(t0)      // WANTED active
        nop                    // load interlock
        beqz t0, _finish
        nop
        beqz t6, _finish
        nop
        // The same allocation, ROM-DMA, and SObj assignments that the
        // established native Battle Royale path uses, but at initial CSS
        // creation instead of after the FFA sprite has ever been displayed.
        ori a0, r0, 0x0780
        jal Global.native.allocate_heap_
        ori a1, r0, 0x0010
        beqz v0, _finish
        nop
        sw v0, 0x34(sp)
        jal WantedNativeSubmenu.choose_css_title_rom_
        nop
        move a1, v0
        jal Global.dma_copy_
        ori a2, r0, 0x0780
        lw t0, 0x34(sp)
        nop
        sw t0, 0x0738(t0)     // native image backing pointer
        lw t1, 0x0744(t0)     // native CSS sprite dimensions
        lw t6, 0x38(sp)       // native title SObj, not a new object
        nop                    // load interlock
        sw t1, 0x0014(t6)
        addiu t1, t0, 0x0730
        sw t1, 0x0044(t6)    // old FFA image replaced before first render
        // WANTED CSS scene owns its own update task: no new shared hook.
        jal AllGunsNative.register_css_refresh_
        nop
    _finish:
        lw t9, 0x3C(sp)
        lw t8, 0x40(sp)
        lw t7, 0x44(sp)
        lw t5, 0x4C(sp)
        lw t4, 0x50(sp)
        lw t3, 0x54(sp)
        lw t2, 0x58(sp)
        lw t1, 0x5C(sp)
        lw t0, 0x60(sp)
        lw a3, 0x64(sp)
        lw a2, 0x68(sp)
        lw a1, 0x6C(sp)
        lw a0, 0x70(sp)
        lw v1, 0x74(sp)
        lw v0, 0x78(sp)
        lw ra, 0x7C(sp)
        // Native caller expects t6=SObj, f4=27.0f, at=23.0f after hook.
        lw t6, 0x38(sp)
        lui at, 0x41D8
        mtc1 at, f4
        lui at, 0x41C0
        jr ra
        addiu sp, sp, 0x80
}
