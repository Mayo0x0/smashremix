    // Native CSS title choice. This returns an IA4 ROM asset to the original
    // BR title DMA/SObj path; it is NOT a separate font or render hook.
    // Exactly 16 MIPS instructions in an old all-zero 0x40-byte allocation.
    // Preserves the original chooser's register contract: only a0/t0 modified.

    choose_css_title_rom_:
    if {defined BR_NATIVE_ONLY} {
        lui a0, (BattleRoyaleTitles.css_title_rom >> 16)
        jr ra
        ori a0, a0, (BattleRoyaleTitles.css_title_rom & 0xFFFF)
    } else {
        lui a0, (BattleRoyaleTitles.menu_title >> 16)
        lui t0, ((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t0, VersusModeState.wanted_selected & 0xFFFF(t0)             // WANTED mode flag
        nop                            // load/use delay
        bnez t0, _wanted_css
        ori a0, a0, (BattleRoyaleTitles.css_title & 0xFFFF)            // native BR title in delay slot
        lui t0, ((VersusModeState.draft_selected + 0x8000) >> 16)
        lw t0, VersusModeState.draft_selected & 0xFFFF(t0)             // Draft King flag
        nop                            // load/use delay
        beqz t0, _css_done
        nop
        addiu a0, a0, (BattleRoyaleTitles.draft_king_css - BattleRoyaleTitles.css_title)          // Draft King 0x02E03000
    _css_done:
        jr ra
        nop
    _wanted_css:
        // Only WANTED reaches the All Guns title chooser; the existing
        // BR, Draft King, Tag Tug, and native CSS paths remain unchanged.
        j AllGunsNative.wanted_css_title_
        nop
    }
