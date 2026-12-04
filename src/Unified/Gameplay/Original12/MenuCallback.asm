scope K76Original12MenuCallback {
    // @ Arguments: a0 = native menu descriptor, a1 = event selector, a2 = value.
    // For event zero, write the value into the descriptor-owned state at +0x10.
    on_change_:
    bnez a1, _return
    nop
    lw t0, 0x1C(a0)
    sw a2, 0x10(t0)
    _return:
    jr ra
    nop
}
