scope K76FalconActionGate {
    dispatch_:
    addiu at, r0, 0xF2
    beq a1, at, _skip
    addiu at, r0, Action.CAPTAIN.FalconDiveCatch
    beq a1, at, _skip
    nop
    j Global.native_entry.fighter.action_dispatch_native_resume
    addiu sp, sp, -8
    _skip:
    j Global.native_entry.fighter.action_dispatch_skip_resume
    addiu sp, sp, -8
}
