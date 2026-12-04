scope PrivateDamageHUD {
    // CSS model-load hook: clear the published P5/P6 owners and HUD handles.
    // The original character-model loader is the continuation; the final store is its delay slot.
    reset_private_owners_and_load_character_:
    lui t0, (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16)
    sw r0, K76PrivateMatchStorage.p5_active & 0xFFFF(t0)
    sw r0, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t0)
    sw r0, K76PrivateMatchStorage.p5_stockhead_object & 0xFFFF(t0)
    sw r0, K76PrivateP6State.fighter & 0xFFFF(t0)
    sw r0, K76PrivateP6State.field_0C & 0xFFFF(t0)
    sw r0, K76PrivateMatchStorage.p6_stockhead_object & 0xFFFF(t0)
    sw r0, K76PrivateP6State.hud_object & 0xFFFF(t0)
    sw r0, K76PrivateMatchStorage.p6_private_hud_record + 0x60 & 0xFFFF(t0)
    sw r0, K76PrivateMatchStorage.p6_visibility_latch & 0xFFFF(t0)
    j CharacterSelect.load_character_model_
    sw r0, K76PrivateP6State.fighter_ready & 0xFFFF(t0) // clear P6 owner-active in reset delay slot

    fill 0x20, 0 // existing zero padding between recovered blocks
    // s0 = stockhead object; s1 supplies the high half of the resident state page.
    // Reject null, unaligned, out-of-range and wrong-port object/owner pointers.
    // Invalid fighter owners are cleared without discarding a valid stockhead object.
    validate_p5_stockhead_:
    beqz s0, restart_p5_stockhead_constructor

    nop // original zero instruction
    srl t0, s0, 0x18
    addiu t1, r0, 0x80
    bne t0, t1, clear_p5_invalid_stockhead

    nop // original zero instruction
    lui t0, 0x807f
    ori t0, t0, 0xff00
    sltu t1, s0, t0

    beqz t1, clear_p5_invalid_stockhead

    nop
    andi t1, s0, 0x3

    bnez t1, clear_p5_invalid_stockhead

    nop
    lw t0, 0x84(s0)
    addiu t1, r0, 0x4

    bne t0, t1, clear_p5_invalid_stockhead

    nop
    lw t0, K76PrivateMatchStorage.p5_active & 0xFFFF(s1)

    beqz t0, continue_p5_existing_stockhead

    nop
    lw t0, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(s1)

    beqz t0, clear_p5_invalid_fighter

    nop
    srl t1, t0, 0x18
    addiu t2, r0, 0x80

    bne t1, t2, clear_p5_invalid_fighter

    nop
    lui t1, 0x807f
    ori t1, t1, 0xff00

    sltu t1, t0, t1

    beqz t1, clear_p5_invalid_fighter
    nop

    andi t1, t0, 0x3

    bnez t1, clear_p5_invalid_fighter
    nop
    lbu t1, 0xd(t0)

    addiu t0, r0, 0x4

    bne t1, t0, clear_p5_invalid_fighter

    nop // original zero instruction
    continue_p5_existing_stockhead:
    j K76NativeHudCamera.hud_p5_check_existing_stockhead // continue native P5 stockhead constructor
    nop
    clear_p5_invalid_fighter:
    sw r0, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(s1)

    sw r0, K76PrivateMatchStorage.p5_active & 0xFFFF(s1)

    j K76NativeHudCamera.hud_p5_check_existing_stockhead // continue native P5 stockhead constructor
    nop
    clear_p5_invalid_stockhead:
    sw r0, K76PrivateMatchStorage.p5_stockhead_object & 0xFFFF(s1)
    sw r0, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(s1)

    sw r0, K76PrivateMatchStorage.p5_active & 0xFFFF(s1)
    restart_p5_stockhead_constructor:
    j Global.native_entry.hud.restart_p5_stockhead_constructor // restart native P5 stockhead constructor

    nop // original zero instruction
    nop // original zero instruction
    // Same object/owner validation for zero-based port 5 (P6).
    // Keep the original native construction continuations and delay slots.
    p6_validate_existing_stockhead:
    beqz s0, allocate_p6_stockhead

    nop // original zero instruction
    srl t0, s0, 0x18
    addiu t1, r0, 0x80
    bne t0, t1, clear_p6_invalid_stockhead

    nop // original zero instruction
    lui t0, 0x807f
    ori t0, t0, 0xff00
    sltu t1, s0, t0

    beqz t1, clear_p6_invalid_stockhead

    nop
    andi t1, s0, 0x3

    bnez t1, clear_p6_invalid_stockhead

    nop
    lw t0, 0x84(s0)
    addiu t1, r0, 0x5

    bne t0, t1, clear_p6_invalid_stockhead

    nop // original zero instruction
    lw t0, K76PrivateP6State.fighter_ready & 0xFFFF(s1) // published P6 owner-active
    beqz t0, continue_p6_existing_stockhead

    nop // original zero instruction
    nop // original zero instruction
    nop // original zero instruction
    nop
    lw t0, K76PrivateP6State.fighter & 0xFFFF(s1)

    beqz t0, clear_p6_invalid_fighter

    nop
    srl t1, t0, 0x18
    addiu t2, r0, 0x80

    bne t1, t2, clear_p6_invalid_fighter

    nop
    lui t1, 0x807f
    ori t1, t1, 0xff00

    sltu t1, t0, t1

    beqz t1, clear_p6_invalid_fighter
    nop

    andi t1, t0, 0x3

    bnez t1, clear_p6_invalid_fighter
    nop
    lbu t1, 0xd(t0)

    addiu t0, r0, 0x5

    bne t1, t0, clear_p6_invalid_fighter

    nop // original zero instruction
    continue_p6_existing_stockhead:
    j K76PrivateFighterHistory.p6_stockhead_existing_object
    nop
    clear_p6_invalid_fighter:
    sw r0, K76PrivateP6State.fighter & 0xFFFF(s1)
    sw r0, K76PrivateP6State.fighter_ready & 0xFFFF(s1) // clear P6 owner-active on invalid fighter
    j K76PrivateFighterHistory.p6_stockhead_existing_object
    nop
    clear_p6_invalid_stockhead:
    sw r0, K76PrivateMatchStorage.p6_stockhead_object & 0xFFFF(s1)
    sw r0, K76PrivateP6State.fighter & 0xFFFF(s1)

    sw r0, K76PrivateP6State.fighter_ready & 0xFFFF(s1)
    allocate_p6_stockhead:
    j K76PrivateFighterHistory.p6_stockhead_allocate

}
