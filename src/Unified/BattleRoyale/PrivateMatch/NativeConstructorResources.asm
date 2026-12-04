    // @ Arguments: a0 = native character-file setup argument, preserved between
    // calls to 0x800D786C and 0x800D78B4. Native ABI is retained; ra saved.
    prepare_p5_character_files_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        jal Global.native.setup_fighter_kind_files_
        nop
        lw a0, 0x10(sp)
        jal Global.native.allocate_fighter_animation_heap_
        nop
        lw ra, 0x14(sp)
        addiu sp, sp, 0x18
        jr ra
        nop
    if pc() - prepare_p5_character_files_ != 0x30 {
        error "prepare_p5_character_files_ recovered size changed"
    }

    // Existing character resource bridge before the native constructor.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    // Same input and saved-frame contract as prepare_p5_character_files_,
    // with the additional native 0x800D782C call between file setup steps.
    private_character_resource_bridge_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        sw a0, 0x10(sp)
        jal Global.native.setup_fighter_kind_files_
        nop
        jal Global.native.setup_all_playable_fighter_files_
        nop
        lw a0, 0x10(sp)
        jal Global.native.allocate_fighter_animation_heap_
        nop
        lw ra, 0x14(sp)
        addiu sp, sp, 0x18
        jr ra
        nop
        nop
        nop
    if pc() - private_character_resource_bridge_ != 0x40 {
        error "private_character_resource_bridge_ recovered size changed"
    }

