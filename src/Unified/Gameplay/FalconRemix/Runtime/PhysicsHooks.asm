// Existing K76 native engine hook: K76FalconRemix.dive_velocity_scale_.
OS.patch_start(0x000DA7F4, 0x8015FDB4)
    j K76FalconRemix.dive_velocity_scale_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76FalconRemix.kick_physics_hook_.
OS.patch_start(0x000DA830, 0x8015FDF0)
    jal K76FalconRemix.kick_physics_hook_
OS.patch_end()

// Existing K76 native engine hook: K76FalconRemix.dive_velocity_restore_.
OS.patch_start(0x000DAA00, 0x8015FFC0)
    j K76FalconRemix.dive_velocity_restore_
    nop
OS.patch_end()




