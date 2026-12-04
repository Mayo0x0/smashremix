// @ Description
// Tap Jump toggle: human fighters use button-only jump checks when disabled.
// CPU fighters and the enabled setting resume the native prologues.
scope K76ResidualRoutines {
    jump_check_first_:
        lbu t2, 0x23(a0)
        bnez t2, first_jump_native_prologue
        nop
        lui t2, (((Toggles.entry_tap_jump + 4) + 0x8000) >> 16)
        lw t2, Toggles.entry_tap_jump + 4 & 0xFFFF(t2)
        beqz t2, first_jump_tap_callback
        nop
    first_jump_native_prologue:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j 0x8013F47C
        nop
    first_jump_tap_callback:
        lui t3, 0x8013
        ori t3, t3, 0xf450
        j jump_callback_
        nop
    if pc() - jump_check_first_ != 0x3C {
        error "jump_check_first_ recovered size changed"
    }

    // Existing second input entry.
    jump_check_second_:
        lbu t2, 0x23(a0)
        bnez t2, second_jump_native_prologue
        nop
        lui t2, (((Toggles.entry_tap_jump + 4) + 0x8000) >> 16)
        lw t2, Toggles.entry_tap_jump + 4 & 0xFFFF(t2)
        beqz t2, second_jump_tap_callback
        nop
    second_jump_native_prologue:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j 0x8013F544
        nop
    second_jump_tap_callback:
        lui t3, 0x8013
        ori t3, t3, 0xf450
        j jump_callback_
        nop
    if pc() - jump_check_second_ != 0x3C {
        error "jump_check_second_ recovered size changed"
    }

    // Existing third input entry.
    jump_check_third_:
        lbu t2, 0x23(a0)
        bnez t2, third_jump_native_prologue
        nop
        lui t2, (((Toggles.entry_tap_jump + 4) + 0x8000) >> 16)
        lw t2, Toggles.entry_tap_jump + 4 & 0xFFFF(t2)
        beqz t2, third_jump_tap_callback
        nop
    third_jump_native_prologue:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        j 0x80140158
        nop
    third_jump_tap_callback:
        lui t3, 0x8014
        ori t3, t3, 0x12c
        j jump_callback_
        nop
    if pc() - jump_check_third_ != 0x3C {
        error "jump_check_third_ recovered size changed"
    }

    // Call original input callback and preserve return convention.
    jump_callback_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        jalr t3
        nop
        lw ra, 0x4(sp)
        addiu sp, sp, 0x10
        beqz v0, jump_callback_return_false
        nop
        jr ra
        addiu v0, r0, 0x2
    jump_callback_return_false:
        jr ra
        or v0, r0, r0
    if pc() - jump_callback_ != 0x30 {
        error "jump_callback_ recovered size changed"
    }

}


// Existing K76 engine hook: jump_check_first_
OS.patch_start(0x000B9EB4, 0x8013F474)
    j K76ResidualRoutines.jump_check_first_
    nop
OS.patch_end()

// Existing K76 engine hook: jump_check_second_
OS.patch_start(0x000B9F7C, 0x8013F53C)
    j K76ResidualRoutines.jump_check_second_
    nop
OS.patch_end()

// Existing K76 engine hook: jump_check_third_
OS.patch_start(0x000BAB90, 0x80140150)
    j K76ResidualRoutines.jump_check_third_
    nop
OS.patch_end()
