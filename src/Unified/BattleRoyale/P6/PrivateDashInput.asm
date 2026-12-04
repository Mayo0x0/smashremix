    // -----------------------------------------------------------------
    // p5_p6_ftstruct_publishers: relocated read-only pointer table at 0x805B4580.
    // -----------------------------------------------------------------
        p5_p6_ftstruct_publishers:
    dw P5_FIGHTER_STRUCT, P6_FIGHTER_STRUCT
    fill 0x8, 0 // existing zero gap between resident routines

    // -----------------------------------------------------------------
    // p5_p6_dash_run_helper: relocated exact RC9 semantics at 0x805B4590.
    // Readable source form; exact promoted-release binary parity is enforced by the
    // deterministic build/hash gate.
    // -----------------------------------------------------------------
        p5_p6_dash_run_helper:
    // Preserve the native word replaced by the per-frame jump hook.
    sw      t6, 0xCB30(at)

    // Exact inherited register-preserving helper semantics. This remains
    // stack-based for exact RC9 behavior parity in the promoted repair; the
    // corruption evidence now points at unsafe AA ownership, not this frame.
    addiu   sp, sp, -0x20
    sw      t0, 0x0000(sp)
    sw      t1, 0x0004(sp)
    sw      t2, 0x0008(sp)
    sw      t3, 0x000C(sp)
    sw      t4, 0x0010(sp)
    sw      t5, 0x0014(sp)
    sw      t6, 0x0018(sp)

    lui     t5, ((Global.current_screen + 0x8000) >> 16)
    lbu     t5, Global.current_screen & 0xFFFF(t5)
    addiu   t4, r0, Global.screen.VS_BATTLE
    beq     t5, t4, _dash_battle
    nop

    // Outside battle, clear private previous-stick state.
    lui     t1, (PrivateStockheadResults.p5_p6_previous_stick_state >> 16)
    ori     t1, t1, (PrivateStockheadResults.p5_p6_previous_stick_state & 0xFFFF)
    sw      r0, 0x0000(t1)
    b       _dash_restore
    nop

_dash_battle:
    lui     t0, (PrivateStockheadResults.p5_p6_ftstruct_publishers >> 16)
    ori     t0, t0, (PrivateStockheadResults.p5_p6_ftstruct_publishers & 0xFFFF)
    lui     t1, (PrivateStockheadResults.p5_p6_previous_stick_state >> 16)
    ori     t1, t1, (PrivateStockheadResults.p5_p6_previous_stick_state & 0xFFFF)
    addiu   t5, r0, 0

_dash_loop:
    // Read the FTStruct POINTER from the cache word. The table holds
    // addresses of cache words, not fighter pointers themselves.
    lw      t2, 0x0000(t0)
    addiu   t0, t0, 4
    lw      t2, 0x0000(t2)
    beqz    t2, _dash_next
    srl     t4, t2, 23    // branch delay is safe even with null pointer

    // Validate RDRAM FT pointer class before any fighter field reads.
    addiu   t3, r0, 0x0100
    bne     t4, t3, _dash_next
    nop
    // The pointer came from the indexed private FT owner table; t5
    // itself denotes logical player 4 or 5. FT+0x0D is the physical
    // surrogate port, not the player ID. Skip eliminated fighters by
    // using the same signed status FT+0x14 predicate as native HUD.
    lb      t4, 0x0014(t2)
    bltz    t4, _dash_next
    nop
    nop                         // retain exact original helper layout

    lb      t3, 0x01C2(t2)
    lbu     t6, 0x000F(t2)
    sltiu   t6, t6, 5
    beqz    t6, _dash_crossing
    nop

    // Low-level CPU exact +/-40 request -> full +/-80 request.
    addiu   t4, r0, 40
    beq     t3, t4, _dash_snap_positive
    addiu   t4, r0, -40
    bne     t3, t4, _dash_crossing
    nop
    addiu   t3, r0, -80
    b       _dash_store_snap
    nop
_dash_snap_positive:
    addiu   t3, r0, 80
_dash_store_snap:
    sb      t3, 0x01C2(t2)
    sb      t3, 0x01C8(t2)

_dash_crossing:
    lb      t4, 0x0000(t1)
    sb      t3, 0x0000(t1)
    slti    t6, t3, 56
    bnez    t6, _dash_negative
    nop
    slti    t6, t4, 56
    beqz    t6, _dash_next
    nop
    sb      r0, 0x0268(t2)
    b       _dash_next
    nop
_dash_negative:
    slti    t6, t3, -55
    beqz    t6, _dash_next
    nop
    slti    t6, t4, -55
    bnez    t6, _dash_next
    nop
    sb      r0, 0x0268(t2)

_dash_next:
    addiu   t1, t1, 1
    addiu   t5, t5, 1
    sltiu   t6, t5, 2
    bnez    t6, _dash_loop
    nop

_dash_restore:
    lw      t0, 0x0000(sp)
    lw      t1, 0x0004(sp)
    lw      t2, 0x0008(sp)
    lw      t3, 0x000C(sp)
    lw      t4, 0x0010(sp)
    lw      t5, 0x0014(sp)
    lw      t6, 0x0018(sp)
    addiu   sp, sp, 0x20
    j       Global.native_entry.input.dash_input_resume
    lui     at, 0x8004
    fill 0x1C, 0 // existing zero gap between resident routines

