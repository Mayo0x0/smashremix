scope K76NativeMatchHistory {
    tag_tug_title_resource_selection_:
        lui t9, (((SinglePlayer.load_extended_high_score_table_._loop + 0x1C) + 0x8000) >> 16)
        lw t9, SinglePlayer.load_extended_high_score_table_._loop + 0x1C & 0xFFFF(t9)
        beqz t9, tag_tug_title_use_default_title_resource
        nop
        addiu t9, r0, 0x3248
        b tag_tug_title_store_title_resource_indices
        nop
    tag_tug_title_use_default_title_resource:
        addiu t9, r0, 0x2738
    tag_tug_title_store_title_resource_indices:
        sw t9, 0x0(at)
        sw t9, 0x4(at)
        j TagTeam.resume_tag_stockmode_table_copy
        nop
    if pc() - tag_tug_title_resource_selection_ != 0x30 {
        error "tag_tug_title_resource_selection_ recovered size changed"
    }

    // Capture P5 private active/FT and match record fields instead of writing past native slots.
}
