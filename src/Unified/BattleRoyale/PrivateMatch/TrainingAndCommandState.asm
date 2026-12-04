scope K76RecoveredState {
    training_port_5:
    dw 0, 2, 0, 0, 0
    float32 0, 0
    dw -1, -1

    training_port_table:
    dw Training.struct.port_1, Training.struct.port_2, Training.struct.port_3, Training.struct.port_4, training_port_5

    OS.align(16) // preserve verified original alignment
    sonic_select_anim_frame:
    fill 20, 0

    fill 0xC, 0
    legacy_command_hitbox_storage: // existing K76 zero-filled storage
    fill 0x10, 0
    // Two existing initial-state sentinels; consumer not yet established.
    unidentified_pair_initial_values:
    dw -1, -1

    OS.align(16) // preserve verified original alignment
    taunt_spawn_item:
    fill 20, 0

    OS.align(8) // preserve verified original alignment
    falco_button_press_buffer:
    fill 5, 0

}
