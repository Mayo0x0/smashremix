scope K76NativeMatchHistory {
    // at = zero-based fighter port; s0 = fighter record.
    // Native ports use the badge flag table. P5 compares its active hitbox pointer.
    // Other private ports return zero; all paths resume the native AI projectile check.
    p5_ai_input_callback_check_:
        sltiu v0, at, 0x4
        bnez v0, read_native_franklin_flag
        nop
        addiu v0, at, -0x4
        bnez v0, return_no_franklin_flag
        nop
        lw v0, 0x850(s0)
        lui at, (Item.FranklinBadge.reflect_hitbox_struct >> 16)
        ori at, at, (Item.FranklinBadge.reflect_hitbox_struct & 0xFFFF)
        xor v0, v0, at
        sltiu v0, v0, 0x1
        j AI.remix_ignore_projectiles_.projectile_resume_badge_check
    read_native_franklin_flag:
        nop
        lui v0, (((Item.FranklinBadge.players_with_franklin_badge) + 0x8000) >> 16)
        sll at, at, 0x2
        addu v0, v0, at
        lw v0, Item.FranklinBadge.players_with_franklin_badge & 0xFFFF(v0)
        j AI.remix_ignore_projectiles_.projectile_resume_badge_check
    return_no_franklin_flag:
        nop
        or v0, r0, r0
        j AI.remix_ignore_projectiles_.projectile_resume_badge_check
        nop
    if pc() - p5_ai_input_callback_check_ != 0x58 {
        error "p5_ai_input_callback_check_ recovered size changed"
    }

    // Existing scene and player condition guarding the original callback.
}
