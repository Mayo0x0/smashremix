    // -----------------------------------------------------------------
    // br_results_presentation_helper_1: relocated exact RC9 semantics at 0x805B4700.
    // Readable source form; exact promoted-release binary parity is enforced by the
    // deterministic build/hash gate.
    // -----------------------------------------------------------------
        br_results_presentation_helper_1:
    addiu   sp, sp, -0x20
    sw      ra, 0x001C(sp)
    lui     t8, (VersusModeState.br_mode_flag >> 16)
    ori     t8, t8, (VersusModeState.br_mode_flag & 0xFFFF)
    lw      t8, 0x0000(t8)
    beqz    t8, _results1_tail
    nop

    // Existing P5 presentation pass.
    lui     t0, 0x4234
    sw      t0, 0x0010(sp)
    lui     a0, (PrivateMatchResults.p5_results_resource_header >> 16)
    ori     a0, a0, (PrivateMatchResults.p5_results_resource_header & 0xFFFF)
    lui     a1, (p5_results_snapshot_state >> 16)
    ori     a1, a1, (p5_results_snapshot_state & 0xFFFF)
    lui     a2, 0x4360
    lui     a3, 0x4351
    jal     br_results_shared_helper
    nop

    // P6 presentation pass uses relocated private snapshot/static state.
    lui     t0, 0x4254
    sw      t0, 0x0010(sp)
    lui     a0, (PrivateStockheadResults.p6_results_resource_header >> 16)
    ori     a0, a0, (PrivateStockheadResults.p6_results_resource_header & 0xFFFF)
    lui     a1, (PrivateStockheadResults.p6_snapshot_state >> 16)
    ori     a1, a1, (PrivateStockheadResults.p6_snapshot_state & 0xFFFF)
    lui     a2, 0x4380
    lui     a3, 0x4371
    jal     br_results_shared_helper
    nop

_results1_tail:
    lw      ra, 0x001C(sp)
    addiu   sp, sp, 0x20
    lw      ra, 0x005C(sp)
    ldc1    f20, 0x0020(sp)
    j       Global.native_entry.results.presentation_resume
    fill 0xC0, 0 // existing zero gap between resident routines

    // -----------------------------------------------------------------
    // br_results_helper_2: relocated exact RC9 semantics at 0x805B4840.
    // Readable source form; exact promoted-release binary parity is enforced by the
    // deterministic build/hash gate.
    // -----------------------------------------------------------------
        br_results_helper_2:
    lui     t0, (VersusModeState.br_mode_flag >> 16)
    ori     t0, t0, (VersusModeState.br_mode_flag & 0xFFFF)
    lw      t0, 0x0000(t0)
    beqz    t0, _results2_native
    nop
    sll     t0, s2, 2
    lui     t1, ((PrivateStockheadResults.results_y_scale_constants) >> 16)
    ori     t1, t1, ((PrivateStockheadResults.results_y_scale_constants) & 0xFFFF)
    addu    t1, t1, t0
    lw      t0, 0x0000(t1)
    sw      t0, 0x005C(s0)
    jr      ra
    nop
_results2_native:
    swc1    f22, 0x005C(s0)
    jr      ra
    nop
    fill 0x20, 0 // existing zero gap between resident routines

    // -----------------------------------------------------------------
    // br_results_shared_helper: relocated exact RC9 semantics at 0x805B48A0.
    // Readable source form; exact promoted-release binary parity is enforced by the
    // deterministic build/hash gate.
    // -----------------------------------------------------------------
        br_results_shared_helper:
    addiu   sp, sp, -0x30
    sw      ra, 0x002C(sp)
    sw      a0, 0x0010(sp)
    sw      a1, 0x0014(sp)
    sw      a2, 0x0018(sp)
    sw      a3, 0x001C(sp)

    // First Results object.
    addiu   a0, s6, 0
    lw      a1, 0x0010(sp)
    jal     Render.TEXTURE_INIT_
    nop
    beqz    v0, _results_shared_second
    nop
    lw      t0, 0x0018(sp)
    sw      t0, 0x0058(v0)
    lw      t0, 0x0040(sp)
    sw      t0, 0x005C(v0)
    addiu   a0, v0, 0
    jal     Global.native_entry.results.presentation_native_call
    nop

_results_shared_second:
    lw      t1, 0x0014(sp)
    lw      t0, 0x0008(t1)
    beqz    t0, _results_shared_exit
    nop
    lw      a1, 0x0000(t1)
    beqz    a1, _results_shared_exit
    nop
    addiu   a0, s6, 0
    jal     Render.TEXTURE_INIT_
    nop
    beqz    v0, _results_shared_exit
    nop
    lw      t1, 0x0014(sp)
    lw      t0, 0x0004(t1)
    sw      t0, 0x0030(v0)
    addiu   t0, r0, 0x0201
    sh      t0, 0x0024(v0)
    lw      t0, 0x001C(sp)
    sw      t0, 0x0058(v0)
    lw      t0, 0x0040(sp)
    sw      t0, 0x005C(v0)

_results_shared_exit:
    lw      ra, 0x002C(sp)
    addiu   sp, sp, 0x30
    jr      ra
    nop


    // -----------------------------------------------------------------
    // br_results_presentation_helper_3: relocated exact RC9 semantics at 0x805B4950.
    // Readable source form; exact promoted-release binary parity is enforced by the
    // deterministic build/hash gate.
    // -----------------------------------------------------------------
        br_results_presentation_helper_3:
    lui     t8, (VersusModeState.br_mode_flag >> 16)
    ori     t8, t8, (VersusModeState.br_mode_flag & 0xFFFF)
    lw      t8, 0x0000(t8)
    beqz    t8, _results3_tail
    nop

    // P5 pass.
    addiu   a0, r0, 4
    jal     PrivateMatchResults.results_ko_count_lookup_
    nop
    addu    t7, v0, r0
    addiu   a0, r0, 4
    jal     Global.native_entry.results.get_column_x
    nop
    mfc1    a1, f0
    lw      a0, 0x005C(sp)
    lw      a2, 0x004C(sp)
    addu    a3, t7, r0
    addiu   t9, r0, 4
    sw      t9, 0x0010(sp)
    jal     Global.native_entry.results.draw_number
    nop

    // P6 pass.
    addiu   a0, r0, 5
    jal     PrivateMatchResults.results_ko_count_lookup_
    nop
    addu    t7, v0, r0
    addiu   a0, r0, 5
    jal     Global.native_entry.results.get_column_x
    nop
    mfc1    a1, f0
    lw      a0, 0x005C(sp)
    lw      a2, 0x004C(sp)
    addu    a3, t7, r0
    addiu   t9, r0, 4
    sw      t9, 0x0010(sp)
    jal     Global.native_entry.results.draw_number
    nop

_results3_tail:
    lw      ra, 0x0044(sp)
    ldc1    f20, 0x0038(sp)
    lw      s0, 0x0040(sp)
    jr      ra
    addiu   sp, sp, 0x60
