scope DraftKingTitleCSSWrapper {
    entry_:
    // The original Battle Royale native CSS title SObj/IA4 DMA is used for
    // all three modes, without adding another screen/render/allocator hook.
    // Reuse only the registers the BR wrapper already clobbered (t8/t9, at);
    // at is restored from the caller's native frame in the JR delay slot.
    lui     t9, ((VersusModeState.draft_selected + 0x8000) >> 16)
    lw      t8, VersusModeState.draft_selected & 0xFFFF(t9)          // Draft King selected
    lw      at, VersusModeState.wanted_selected & 0xFFFF(t9)          // WANTED: Bounty Rush selected
    lw      t9, VersusModeState.br_mode_flag & 0xFFFF(t9)          // Battle Royale active
    nop                             // WANTED has its own primary native title, not this late texture swap
    or      t9, t9, t8              // this fallback remains BR / Draft King only
    beqz    t9, K76NativeMatchHistory.br_css_title_and_mode_selection_ + 0x18
    nop
}
