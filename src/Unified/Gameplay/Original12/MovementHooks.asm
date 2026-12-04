// Existing K76 native engine hook: K76Original12MovementRecovery.movement_scaling_hook_.
OS.patch_start(0x0005485C, 0x800D905C)
    jal K76Original12MovementRecovery.movement_scaling_hook_
OS.patch_end()

// Existing K76 native engine hook: K76Original12MovementRecovery.jump_and_falcon_attributes_.
OS.patch_start(0x000BA3A8, 0x8013F968)
    j K76Original12MovementRecovery.jump_and_falcon_attributes_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76Original12MovementRecovery.jump_calculation_hook_.
OS.patch_start(0x000BA8B8, 0x8013FE78)
    j K76Original12MovementRecovery.jump_calculation_hook_
    nop
OS.patch_end()


