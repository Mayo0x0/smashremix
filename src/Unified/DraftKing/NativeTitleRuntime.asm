scope DraftKingNativeTitles {
    include "../VersusMode/NativeResultsTitleGate.asm"

    choose_title_rom_:
        lui     a0, (BattleRoyaleTitles.menu_title >> 16)
        lui     t0, ((VersusModeState.draft_selected + 0x8000) >> 16)
        lw      t0, VersusModeState.draft_selected & 0xFFFF(t0)        // DK selected: use same sprite on CSS/Results
        nop                           // MIPS load delay before branch
        beqz    t0, _br_title
        ori     a0, a0, (BattleRoyaleTitles.css_title & 0xFFFF)        // BR fallback in the delay slot
        addiu   a0, a0, (BattleRoyaleTitles.draft_king_css - BattleRoyaleTitles.css_title)        // DK => ROM 0x02E03000; same corrected sprite as CSS
    _br_title:
        jr      ra
        nop
}
