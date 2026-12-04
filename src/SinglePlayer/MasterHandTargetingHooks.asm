// Native target callback installation, inside SinglePlayerModes.
    OS.patch_start(0x000D2B20, 0x801580E0)
    j mh_target_position_
    nop
    OS.patch_end()

    OS.patch_start(0x000D32BC, 0x8015887C)
    j mh_refresh_target_hook_
    nop
    OS.patch_end()
