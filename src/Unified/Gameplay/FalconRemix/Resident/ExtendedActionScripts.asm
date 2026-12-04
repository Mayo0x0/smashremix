scope K76FalconRemixScripts {
    action_d7:
    Moveset.HITBOX(0, 0, 0, 0, 180, -300, 300, 1, 1, 0, 0, 0, 0, 0, 0, 0, 361, 0, 0)
    dw 0xD80002B7 // custom hitbox FGM command, index 0
    Moveset.END()
    fill 4, 0 // alignment before the next script
    action_da:
    dw 0xC4000009 // native model-state command (unchanged encoding)
    Moveset.CREATE_GFX(0, 29, 0, 0, 0, 0, 0, 0)
    Moveset.CREATE_GFX(127, 33, 0, 0, 0, 0, 0, 0)
    Moveset.CREATE_GFX(0, 22, 0, 0, 0, 0, 0, 0)
    dw 0x38000001 // original native command, semantics not fully identified
    Moveset.HITBOX(0, 2, 0, 0, 180, -120, 320, 1, 1, 20, 4, 1, 1, 55, 0, 85, 80, 1, 2)
    Moveset.HITBOX(16, 0, 0, 100, 0, 0, 170, 1, 1, 20, 4, 1, 1, 55, 0, 85, 80, 1, 2)
    Moveset.HITBOX(14, 1, 0, 60, 0, 0, 145, 1, 1, 20, 4, 1, 1, 55, 0, 85, 80, 1, 2)
    dw 0xD2000001, 0xD2000101, 0xD2000201 // existing per-hitbox direction overrides
    Moveset.WAIT(6)
    Moveset.END_HITBOXES()
    Moveset.END()
    fill 4, 0
}
