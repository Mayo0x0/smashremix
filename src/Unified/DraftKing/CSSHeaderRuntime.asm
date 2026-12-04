scope DraftKingCSSHeaderFix {
    before_native_toggle_:
        // Exact original instructions at native toggle entry.
        addiu sp, sp, -0x0038
        lui t7, 0x8014
        // Nested frame preserves all caller-visible volatile state.
        addiu sp, sp, -0x0020
        sw t0, 0x00(sp)
        sw t1, 0x04(sp)
        sw t2, 0x08(sp)
        sw t3, 0x0C(sp)
        sw t4, 0x10(sp)
        sw t5, 0x14(sp)
        sw t6, 0x18(sp)
        sw t8, 0x1C(sp)

        lui t0, (((VersusModeState.draft_selected) + 0x8000) >> 16)
        lw t1, VersusModeState.draft_selected & 0xFFFF(t0)   // Draft King
        lw t2, VersusModeState.wanted_selected & 0xFFFF(t0)   // WANTED: Bounty Rush
        nop                 // MIPS load/use interlock
        or t1, t1, t2       // either native title must survive Team toggle
        beqz t1, _before_done
        nop
        lui t1, 0x8014
        lw t1, 0xBDB0(t1)   // CSS title GObj
        beqz t1, _before_done
        nop
        lw t2, 0x0074(t1)   // CSS title SObj
        beqz t2, _before_done
        nop
        lw t3, 0x0044(t2)   // active native IA4 texture pointer
        // Native FFA/Team descriptors must not be captured as a custom asset.
        lui t4, 0x801B
        ori t4, t4, 0x6B70
        beq t3, t4, _before_clear
        nop
        addiu t4, t4, 0x0260
        beq t3, t4, _before_clear
        nop
        sw t3, WantedCSSTitleCache.sprite_pointer & 0xFFFF(t0)  // sprite pointer
        sw t2, WantedCSSTitleCache.sprite_identity & 0xFFFF(t0)  // SObj identity
        lw t5, 0x003C(t2)  // native descriptor state
        sw t5, WantedCSSTitleCache.descriptor_state & 0xFFFF(t0)
        lw t5, 0x0014(t2)  // CSS texture width and height (112x11)
        sw t5, WantedCSSTitleCache.texture_geometry & 0xFFFF(t0)
        b _before_done
        nop
    _before_clear:
        sw r0, WantedCSSTitleCache.sprite_pointer & 0xFFFF(t0)
        sw r0, WantedCSSTitleCache.sprite_identity & 0xFFFF(t0)
        sw r0, WantedCSSTitleCache.descriptor_state & 0xFFFF(t0)
        sw r0, WantedCSSTitleCache.texture_geometry & 0xFFFF(t0)
    _before_done:
        lw t0, 0x00(sp)
        lw t1, 0x04(sp)
        lw t2, 0x08(sp)
        lw t3, 0x0C(sp)
        lw t4, 0x10(sp)
        lw t5, 0x14(sp)
        lw t6, 0x18(sp)
        lw t8, 0x1C(sp)
        addiu sp, sp, 0x0020
        j Global.native_entry.css.header_setup_resume     // next original instruction: sw ra,0x14(sp)
        nop

    after_native_toggle_:
        addiu sp, sp, -0x60
        sw ra, 0x5C(sp)
        sw v0, 0x00(sp)
        sw v1, 0x04(sp)
        sw a0, 0x08(sp)
        sw a1, 0x0C(sp)
        sw a2, 0x10(sp)
        sw a3, 0x14(sp)
        sw t0, 0x18(sp)
        sw t1, 0x1C(sp)
        sw t2, 0x20(sp)
        sw t3, 0x24(sp)
        sw t4, 0x28(sp)
        sw t5, 0x2C(sp)
        sw t6, 0x30(sp)
        sw t7, 0x34(sp)
        sw t8, 0x38(sp)
        sw t9, 0x3C(sp)

        lui t0, (((VersusModeState.draft_selected) + 0x8000) >> 16)
        lw t1, VersusModeState.draft_selected & 0xFFFF(t0)   // Draft King
        lw t0, VersusModeState.wanted_selected & 0xFFFF(t0)   // WANTED: Bounty Rush
        nop                 // MIPS load/use interlock
        or t0, t0, t1
        beqz t0, _done
        nop
        lui t1, 0x8014
        lw t1, 0xBDB0(t1)
        beqz t1, _done
        nop
        lw t2, 0x0074(t1)
        beqz t2, _done
        nop
        // Restore the *same* game-native sprite and geometry that were actually rendered
        // immediately before the native FFA/team-color toggle.
        lui t0, (((WantedCSSTitleCache.sprite_pointer) + 0x8000) >> 16)
        lw t3, WantedCSSTitleCache.sprite_pointer & 0xFFFF(t0)
        beqz t3, _fallback
        nop
        lw t4, WantedCSSTitleCache.sprite_identity & 0xFFFF(t0)
        bne t4, t2, _fallback
        nop
        lw t5, WantedCSSTitleCache.descriptor_state & 0xFFFF(t0)
        sw t5, 0x003C(t2)
        lw t5, WantedCSSTitleCache.texture_geometry & 0xFFFF(t0)
        sw t5, 0x0014(t2) // preserve CSS title dimensions on Team toggle
        sw t3, 0x0044(t2)
        b _done
        nop
    _fallback:
        // Unexpected CSS state: proven BR allocation path remains available.
        // It accepts only native FFA descriptor, not native Team descriptor.
        lw t3, 0x0044(t2)
        lui t4, 0x801B
        ori t4, t4, 0x6DD0
        bne t3, t4, _allocate
        nop
        addiu t4, t4, -0x0260
        sw t4, 0x0044(t2)
    _allocate:
        jal K76RemixMenuDispatch.remix_dispatch_render_private_button_entry
        nop
    _done:
        lw v0, 0x00(sp)
        lw v1, 0x04(sp)
        lw a0, 0x08(sp)
        lw a1, 0x0C(sp)
        lw a2, 0x10(sp)
        lw a3, 0x14(sp)
        lw t0, 0x18(sp)
        lw t1, 0x1C(sp)
        lw t2, 0x20(sp)
        lw t3, 0x24(sp)
        lw t4, 0x28(sp)
        lw t5, 0x2C(sp)
        lw t6, 0x30(sp)
        lw t7, 0x34(sp)
        lw t8, 0x38(sp)
        lw t9, 0x3C(sp)
        lw ra, 0x5C(sp)
        jr ra
        addiu sp, sp, 0x0060


}
