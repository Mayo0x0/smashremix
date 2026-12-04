scope K76PrivateMatchStorage {
    p6_private_hud_record:; fill 0x69, 0 // original native HUD record prefix
    p6_private_visibility:; db 0
    fill 0x6, 0 // remainder of 27 native HUD words and alignment
    p6_saved_native_hud_record:; fill 0x70, 0
    p6_saved_p5_fighter:; dw 0
    p6_saved_scene_word:; dw 0
    p6_stockhead_object:; dw 0
    p6_visibility_latch:; db 0
    fill 3, 0 // existing alignment
    fill 0x510, 0 // original remaining reserved space
}
