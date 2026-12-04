// Built-in profiles have no stored defaults for these appended entries. Treat
// all three as OFF without advancing the original defaults pointer.
BuiltinProfileLoadValue:
    li t4, Toggles.entry_BalloonKnockback
    beq t0, t4, _builtin_load_zero
    nop
    li t4, Toggles.entry_RunningTilts
    beq t0, t4, _builtin_load_zero
    nop
    li t4, Toggles.entry_InputBuffering
    beq t0, t4, _builtin_load_zero
    nop
    lw t1, 0x0000(t2)
    sw t1, 0x0004(t0)
    jr ra
    nop
_builtin_load_zero:
    sw r0, 0x0004(t0)
    addiu t2, t2, -0x0004
    jr ra
    nop

BuiltinProfileCompareValue:
    lw t3, 0x0004(t0)
    li t5, Toggles.entry_BalloonKnockback
    beq t0, t5, _builtin_compare_zero
    nop
    li t5, Toggles.entry_RunningTilts
    beq t0, t5, _builtin_compare_zero
    nop
    li t5, Toggles.entry_InputBuffering
    beq t0, t5, _builtin_compare_zero
    nop
    lw t1, 0x0000(t2)
    jr ra
    nop
_builtin_compare_zero:
    or t1, r0, r0
    addiu t2, t2, -0x0004
    jr ra
    nop

ThreeSettingsCodeEnd:

