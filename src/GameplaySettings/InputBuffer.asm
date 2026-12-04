scope InputBuffer {
// Global Input Buffering gameplay toggle.
// The original +Extra mechanics are retained, but enable/disable is now a
// single Gameplay Settings toggle rather than a per-player CSS debug option.

// Every frame, start by saving the current input to our buffer.
scope buffer_update: {
    OS.patch_start(0x5CA70, 0x800E1270)
    jal buffer_update
    nop
    _return:
    OS.patch_end()

    // a2 = player struct
    Toggles.read(entry_InputBuffering, t0)
    beqz t0, _end
    nop
    // Preserve +Extra's human-only semantics: a global toggle enables the
    // feature for all human players, but does not alter CPU input behavior.
    lbu at, 0x0023(a2)
    bnez at, _end
    nop

    // Do not update buffer on the first frame of an action; this avoids
    // buffering the inputs that led to the current action.
    lw at, 0x1C(a2)
    beqz at, _end
    nop

    // Locate this fighter's ordinal in the live player-struct list.
    or t0, r0, r0
    scope _loop_players: {
        OS.read_word(Global.p_struct_head, at)
        _loop:
        lw t1, 0x4(at)
        beqz t1, _next
        nop
        beq t1, a0, _end
        nop
        _next:
        lw at, 0x0(at)
        bnez at, _loop
        addiu t0, t0, 0x1
        _end:
    }
    // Hard bound the private table even if an unexpected object/list state
    // is encountered. P1-P8 are the only supported storage slots.
    sltiu at, t0, 8
    beqz at, _end
    nop
    li at, table.pointers
    sll t0, t0, 2
    addu t0, t0, at
    lw t9, 0x0(t0)

    _check_buttons:
    lh t0, 0x1BE(a2)
    bnez t0, _update_buffer
    nop

    _check_stick:
    lb at, 0x0(t9)
    beq at, r0, _check_stick_continue
    nop

    lh t1, 0x8(t9)
    bnez t1, _decrease_buffer_time
    nop

    _check_stick_continue:
    scope stick_x: {
        lb t0, 0x1C2(a2)
        lb t1, 0x1C4(a2)
        beqz t0, _end
        nop
        beq t0, t1, _end
        nop
        lb t2, 0x5(t9)
        xor at, t0, t2
        andi at, at, 0x80
        bnez at, _update_buffer
        nop
        abs t0, t0
        abs t2, t2
        slt at, t2, t0
        bnez at, _update_buffer
        nop
        _end:
    }

    scope stick_y: {
        lb t0, 0x1C3(a2)
        lb t1, 0x1C5(a2)
        beqz t0, _end
        nop
        beq t0, t1, _end
        nop
        lb t2, 0x6(t9)
        xor at, t0, t2
        andi at, at, 0x80
        bnez at, _update_buffer
        nop
        abs t0, t0
        abs t2, t2
        slt at, t2, t0
        bnez at, _update_buffer
        nop
        _end:
    }

    _decrease_buffer_time:
    lbu t1, 0x0(t9)
    beq t1, r0, _end
    nop
    addiu t1, t1, -1
    sb t1, 0x0(t9)
    _end:
    lw v0, 0x18c(a2)
    j _return
    sll v0, v0, 0x1E

    scope _update_buffer: {
        lli at, 10
        lb t0, 0x0(t9)
        beq t0, at, _end
        nop
        sb at, 0x0(t9)
        lb at, 0x1C2(a2); sb at, 0x5(t9)
        lb at, 0x1C3(a2); sb at, 0x6(t9)
        lb at, 0x268(a2); sb at, 0x1(t9)
        lb at, 0x269(a2); sb at, 0x2(t9)
        lb at, 0x26A(a2); sb at, 0x3(t9)
        lb at, 0x26B(a2); sb at, 0x4(t9)
        lh at, 0x1BE(a2); sh at, 0x8(t9)
        b _end
        nop
    }
}

// Apply/clear buffered state during action transitions.
scope on_action_change: {
    OS.patch_start(0x632AC, 0x800E7AAC)
    j on_action_change
    nop
    _return:
    OS.patch_end()

    lw a0, 0x4(s1)
    Toggles.read(entry_InputBuffering, t0)
    beqz t0, _end
    nop
    // Global setting, human fighters only (same applicability as +Extra).
    lbu at, 0x0023(s1)
    bnez at, _end
    nop

    // These actions intentionally preserve the buffer.
    lw t0, 0x24(s1)
    lli t1, Action.JumpSquat
    beq t0, t1, _end
    lli t1, Action.ShieldJumpSquat
    beq t0, t1, _end
    lli t1, Action.LandingLight
    beq t0, t1, _end
    lli t1, Action.LandingHeavy
    beq t0, t1, _end
    lli t1, Action.LandingSpecial
    beq t0, t1, _end
    lli t1, Action.LandingAirN
    beq t0, t1, _end
    lli t1, Action.LandingAirF
    beq t0, t1, _end
    lli t1, Action.LandingAirB
    beq t0, t1, _end
    lli t1, Action.LandingAirU
    beq t0, t1, _end
    lli t1, Action.LandingAirD
    beq t0, t1, _end
    lli t1, Action.LandingAirX
    beq t0, t1, _end
    lli t1, Action.ShieldDrop
    beq t0, t1, _end
    lli t1, Action.Turn
    beq t0, t1, _end
    nop

    or t0, r0, r0
    scope _loop_players: {
        OS.read_word(Global.p_struct_head, at)
        _loop:
        lw t1, 0x4(at)
        beqz t1, _next
        nop
        beq t1, a0, _end
        nop
        _next:
        lw at, 0x0(at)
        bnez at, _loop
        addiu t0, t0, 0x1
        _end:
    }
    sltiu at, t0, 8
    beqz at, _end
    nop
    li at, table.pointers
    sll t0, t0, 2
    addu t0, t0, at
    lw t0, 0x0(t0)
    lbu t1, 0x0(t0)
    beq t1, r0, _clear_buffer
    nop

    lb at, 0x5(t0); sb at, 0x1C2(s1)
    lb at, 0x6(t0); sb at, 0x1C3(s1)
    lb at, 0x1(t0); sb at, 0x268(s1)
    lb at, 0x2(t0); sb at, 0x269(s1)
    lb at, 0x3(t0); sb at, 0x26A(s1)
    lb at, 0x4(t0); sb at, 0x26B(s1)
    lh at, 0x8(t0)
    lh t1, 0x1BE(s1)
    or at, at, t1
    sh at, 0x1BE(s1)
    lh t1, 0x1BC(s1)
    or at, at, t1
    sh at, 0x1BC(s1)

    _clear_buffer:
    sb r0, 0x0(t0)
    sb r0, 0x1(t0)
    sb r0, 0x2(t0)
    sb r0, 0x3(t0)
    sb r0, 0x4(t0)
    sb r0, 0x5(t0)
    sb r0, 0x6(t0)
    sh r0, 0x8(t0)

    _end:
    lw s1, 0x18(sp)
    jr ra
    addiu sp, sp, 0x90
}

}
