scope BRP5P6DefaultCPULevel {
    br_default_cpu_level_:
    lui     v0, (((Toggles.entry_default_cpu_level + 4) + 0x8000) >> 16)
    lw      v0, Toggles.entry_default_cpu_level + 4 & 0xFFFF(v0)             // Toggles.entry_default_cpu_level + 4
    bnez    v0, _return
    nop
    addiu   v0, r0, 0x0003             // DEFAULT -> vanilla level 3
    _return:
    jr      ra
    nop

}
