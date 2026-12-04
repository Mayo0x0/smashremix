// Existing K76 native engine hook: K76FalconRemix.scale_throw_damage_.
OS.patch_start(0x0005E5E4, 0x800E2DE4)
    jal K76FalconRemix.scale_throw_damage_
OS.patch_end()

// Existing K76 native engine hook: K76FalconRemix.scale_direct_damage_.
OS.patch_start(0x000C5B64, 0x8014B124)
    jal K76FalconRemix.scale_direct_damage_
    lw a0, 0x0068(sp)
OS.patch_end()

