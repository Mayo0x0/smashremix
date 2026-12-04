scope K76PrivateFighterHistory {
    // a0 = zero-based port to retain; clear the other shield-CSS words for ports 0..4.
    // The branch-likely stores must remain in their original delay slots.
    clear_private_port_word_:
        addiu sp, sp, -0x10
        sw t0, 0x4(sp)
        sw t1, 0x8(sp)
        lui t0, (K76RecoveredState.shield_css_state >> 16)
        ori t0, t0, (K76RecoveredState.shield_css_state & 0xFFFF)
        bnezl a0, check_shield_css_port_2
        sw r0, 0x0(t0)
    check_shield_css_port_2:
        ori t1, r0, 0x1
        bnel a0, t1, check_shield_css_port_3
        sw r0, 0x4(t0)
    check_shield_css_port_3:
        ori t1, r0, 0x2
        bnel a0, t1, check_shield_css_port_4
        sw r0, 0x8(t0)
    check_shield_css_port_4:
        ori t1, r0, 0x3
        bnel a0, t1, check_shield_css_port_5
        sw r0, 0xc(t0)
    check_shield_css_port_5:
        ori t1, r0, 0x4
        bnel a0, t1, restore_shield_css_clear_frame
        sw r0, 0x10(t0)
    restore_shield_css_clear_frame:
        lw t0, 0x4(sp)
        lw t1, 0x8(sp)
        addiu sp, sp, 0x10
        jr ra
        nop
    if pc() - clear_private_port_word_ != 0x60 {
        error "clear_private_port_word_ recovered size changed"
    }

    // Original private controller mask/index and native fallback.
    OS.align(64) // preserve verified original alignment
    // Native display settings cover only ports 0..3.
    // Private-port paths bypass the native display lookup; the P5 taunt path
    // likewise bypasses the normal mask write.
    private_port_input_mask_hooks_:
        sltiu t2, t9, 0x4
        bnez t2, native_model_display_lookup
        nop
        j Costumes.force_hi_lo_poly_._return
        nop
    native_model_display_lookup:
        lui t2, ((Costumes.model_display_for_port) >> 16)
        j Costumes.force_hi_lo_poly_.model_display_load_port_setting
        nop
        addiu t3, t8, -0x4
        beqz t3, skip_p5_taunt_mask_write
        nop
        lui t3, (K76RecoveredState.taunt_mask >> 16)
        ori t3, t3, (K76RecoveredState.taunt_mask & 0xFFFF)
        j Joypad.set_taunt_mask_.taunt_load_port_mask
        nop
    skip_p5_taunt_mask_write:
        j Joypad.set_taunt_mask_._end
        nop
        private_input_swap_model_display_gate:
        sltiu t7, t6, 0x4
        bnez t7, native_swap_model_display_lookup
        nop
        j Costumes.force_hi_lo_poly_._swap_return
        nop
    native_swap_model_display_lookup:
        lui t7, (Costumes.model_display_for_port >> 16)
        ori t7, t7, (Costumes.model_display_for_port & 0xFFFF)
        j Costumes.force_hi_lo_poly_.swap_load_model_display_setting
        nop
    if pc() - private_port_input_mask_hooks_ != 0x68 {
        error "private_port_input_mask_hooks_ recovered size changed"
    }

    // Existing private participant tail dispatch before the separate DK source page.
}
