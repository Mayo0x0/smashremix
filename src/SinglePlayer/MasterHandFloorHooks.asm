    OS.patch_start(0x0006F5D8, 0x800F3DD8)
    j mh_floor_output_hook_
    nop
    OS.patch_end()

    OS.patch_start(0x0006FC08, 0x800F4408)
    j mh_floor_query_x_
    nop
    OS.patch_end()

    OS.patch_start(0x0006FC28, 0x800F4428)
    j mh_floor_query_y_
    nop
    OS.patch_end()

    OS.patch_start(0x00077E7C, 0x800FC67C)
    j mh_floor_id_hook_
    nop
    OS.patch_end()

