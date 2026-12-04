scope K76RecoveredState {
    command_multiplier:
    float32 1.0, 1.0, 1.0, 1.0, 1.0

    OS.align(16) // preserve verified original alignment
    // Additional K76 state ownership. These locations are temporary layout anchors.
    hitbox_fgm_p5:
    dh 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF

    OS.align(16) // preserve verified original alignment
    hitbox_fgm_table:
    dw Command.set_hitbox_fgm_.apply_fgm_.p1_hitbox_fgm, Command.set_hitbox_fgm_.apply_fgm_.p2_hitbox_fgm, Command.set_hitbox_fgm_.apply_fgm_.p3_hitbox_fgm, Command.set_hitbox_fgm_.apply_fgm_.p4_hitbox_fgm, hitbox_fgm_p5
    dw K76PrivateP6State.record + 0x50 // existing P6 hitbox FGM scratch block

    OS.align(16) // preserve verified original alignment
    reflect_last_hazard_direction:
    fill 5, 0

    OS.align(16) // preserve verified original alignment
    air_dash_player_port_array:
    fill 16, 0

    wario_special_jim_flag:
    fill 16, 0

    wolf_button_press_buffer:
    fill 16, 0

    sheik_button_press_buffer:
    fill 16, 0

// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
}
