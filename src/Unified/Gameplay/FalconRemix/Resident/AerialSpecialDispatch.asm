scope K76FalconAerialUSP {
    dispatch_:
    lw t0, 0x84(a0)
    lw t1, 0x24(t0)
    ori at, r0, 0x3A
    beq t1, at, _disabled
    nop
    li t9, 0x801607B4
    jr t9
    nop
    _disabled:
    jr ra
    or v0, r0, r0
}
