scope K76NativeMatchHistory {
    p5_match_record_capture_:
        beqz t0, p5_record_capture_resume_native
        sltiu t1, t0, 0x4
        bnez t1, p5_record_capture_check_match_pointer
        nop
        addiu t1, r0, 0x4
        bne t0, t1, p5_record_capture_return_native_field
        nop
        lui t1, ((K76PrivateMatchStorage.p5_active + 0x8000) >> 16)
        addiu t1, t1, (K76PrivateMatchStorage.p5_active & 0xFFFF)
        addiu t2, r0, 0x1
        sw t2, 0x0(t1)
        sw v1, 0x4(t1)
        lui t3, ((K76PrivateMatchStorage.p5_match_record + 0x8000) >> 16)
        addiu t3, t3, (K76PrivateMatchStorage.p5_match_record & 0xFFFF)
        lw t2, 0x8(v1)
        sb t2, 0x23(t3)
        lw t2, 0x20(v1)
        sb t2, 0x22(t3)
        lb t2, 0x14(v1)
        sb t2, 0x2b(t3)
        sw t7, 0x6c(t3)
        lw t2, 0x4(v1)
        sw t2, 0x78(t3)
        sb r0, 0x28(t3)
        addiu t2, r0, 0x4
        sb t2, 0x25(t3)
        b p5_record_capture_return_native_field
        nop
    p5_record_capture_resume_native:
        j K76NativeHudCamera.clear_p5_owner_and_hud_
        nop
        sw r0, 0x0(t1)
        sw r0, 0x4(t1)
    p5_record_capture_check_match_pointer:
        lui t1, ((Global.match_info + 0x8000) >> 16)
        lw t1, Global.match_info & 0xFFFF(t1)
        beqz t1, p5_record_capture_return_native_field
        nop
        sll t2, t0, 0x3
        subu t2, t2, t0
        sll t2, t2, 0x2
        addu t2, t2, t0
        sll t2, t2, 0x2
        addu t1, t1, t2
        sw t7, 0x6c(t1)
        sb r0, 0x2b(t1)
    p5_record_capture_return_native_field:
        jr ra
        lw a2, 0x9c8(v1)
    if pc() - p5_match_record_capture_ != 0xB8 {
        error "p5_match_record_capture_ recovered size changed"
    }

    // Existing private record lookup, stock, death and end-of-match lifecycle continuations.
    p5_private_match_record_and_lifecycle_:
        sltiu t0, a1, 0x4
        beqz t0, private_record_lookup_check_p5
        nop
        lui t0, ((Global.match_info + 0x8000) >> 16)
        lw t0, Global.match_info & 0xFFFF(t0)
        sll t1, a1, 0x3
        subu t1, t1, a1
        sll t1, t1, 0x2
        addu t1, t1, a1
        sll t1, t1, 0x2
        addu v0, t0, t1
        jr ra
        nop
    private_record_lookup_check_p5:
        addiu t0, r0, 0x4
        bne a1, t0, private_record_lookup_return_missing
        nop
        lui t0, ((K76PrivateMatchStorage.p5_active + 0x8000) >> 16)
        addiu t0, t0, (K76PrivateMatchStorage.p5_active & 0xFFFF)
        lw t1, 0x0(t0)
        beqz t1, private_record_lookup_return_missing
        nop
        lw t2, 0x4(t0)
        beqz t2, private_record_lookup_return_missing
        nop
        lui v0, ((K76PrivateMatchStorage.p5_match_record + 0x8000) >> 16)
        addiu v0, v0, (K76PrivateMatchStorage.p5_match_record & 0xFFFF)
        lw t3, 0x8(t2)
        sb t3, 0x23(v0)
        lw t3, 0x20(t2)
        sb t3, 0x22(v0)
        lb t3, 0x14(t2)
        sb t3, 0x2b(v0)
        lw t3, 0x2c(t2)
        sw t3, 0x6c(v0)
        lw t3, 0x4(t2)
        sw t3, 0x78(v0)
        sb r0, 0x28(v0)
        addiu t3, r0, 0x4
        sb t3, 0x25(v0)
        jr ra
        nop
    private_record_lookup_return_missing:
        or v0, r0, r0
        jr ra
        nop
    private_hud_record_dispatch_a_:
        or a1, v1, r0
        jal p5_private_match_record_and_lifecycle_
        nop
        or a1, v0, r0
        beqz a1, private_hud_record_a_native_path
        nop
        lw t4, 0x6c(a1)
        j Global.native_entry.hud.record_dispatch_a_resume
        nop
    private_hud_record_a_native_path:
        or t4, r0, r0
        j Global.native_entry.hud.record_dispatch_a_resume
        nop
    private_hud_record_dispatch_b_:
        or a1, v1, r0
        jal p5_private_match_record_and_lifecycle_
        nop
        or t8, v0, r0
        beqz t8, private_hud_record_b_p5_path
        nop
        j Global.native_entry.hud.record_dispatch_b_resume
        nop
    private_hud_record_b_p5_path:
        lui t8, ((K76PrivateMatchStorage.p5_match_record + 0x8000) >> 16)
        addiu t8, t8, (K76PrivateMatchStorage.p5_match_record & 0xFFFF)
        j Global.native_entry.hud.record_dispatch_b_resume
        nop
    private_hud_record_dispatch_c_:
        or a1, v0, r0
        jal p5_private_match_record_and_lifecycle_
        nop
        or t1, v0, r0
        beqz t1, private_hud_record_c_p5_path
        nop
        j Global.native_entry.hud.record_dispatch_c_resume
        nop
    private_hud_record_c_p5_path:
        lui t1, ((K76PrivateMatchStorage.p5_match_record + 0x8000) >> 16)
        addiu t1, t1, (K76PrivateMatchStorage.p5_match_record & 0xFFFF)
        j Global.native_entry.hud.record_dispatch_c_resume
        nop
    include "PrivateSnapshotNativeTail.asm"

    private_hud_update_a_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        jal Global.native_entry.hud.update_a_native_call
        nop
        lui t0, (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16)
        lw t1, K76PrivateMatchStorage.p5_active & 0xFFFF(t0)
        beqz t1, private_hud_update_a_restore_frame
        nop
        addiu t1, t0, ((K76BRResultsPositions.five_port_x) & 0xFFFF)
        lui t2, 0x8013
        sw t1, 0x1588(t2)
    private_hud_update_a_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
        // Build the private fifth HUD object only with an active P5 and valid
        // fighter struct. Clear the native-compatible 0x6C-byte descriptor,
        // allocate the GObj and copy stockhead/digit sprites. Existing failure
        // branches restore the caller frame; native engine addresses retained.
        private_hud_construct_p5_objects_:
        addiu sp, sp, -0x50
        sw ra, 0x4c(sp)
        sw s0, 0x48(sp)
        sw s1, 0x44(sp)
        sw s2, 0x40(sp)
        sw s3, 0x3c(sp)
        lui t0, (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16)
        lw t1, K76PrivateMatchStorage.p5_active & 0xFFFF(t0)
        beqz t1, private_hud_constructor_restore_frame
        nop
        lw s2, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(t0)
        beqz s2, private_hud_constructor_restore_frame
        nop
        lui s1, 0x8013
        addiu s1, s1, 0x1748
        or t0, s1, r0
        addiu t1, r0, 0x1b
    private_hud_clear_words_loop:
        sw r0, 0x0(t0)
        addiu t0, t0, 0x4
        addiu t1, t1, -0x1
        bnez t1, private_hud_clear_words_loop
        nop
        addiu a0, r0, 0x3f8
        or a1, r0, r0
        addiu a2, r0, 0xb
        lui a3, 0x8000
        jal Render.CREATE_OBJECT_
        nop
        or s0, v0, r0
        beqz s0, private_hud_constructor_restore_frame
        nop
        sw s0, 0x60(s1)
        addiu t0, r0, -0x1
        sw t0, 0x10(sp)
        or a0, s0, r0
        lui a1, 0x8011
        addiu a1, a1, -0x1104
        addiu a2, r0, 0x17
        lui a3, 0x8000
        jal Render.DISPLAY_INIT_
        nop
        or a0, s0, r0
        or a1, s2, r0
        jal private_stockhead_sprite_copy_
        nop
        jal p5_stockhead_layout_entry
        nop
        lui s3, 0x8013
        lw s3, 0xd48(s3)
        addiu s3, s3, 0x148
        or a0, s0, r0
        or a1, s3, r0
        jal Render.TEXTURE_INIT_
        nop
        addiu t0, s1, 0x10
        sw t0, 0x54(v0)
        or a0, s0, r0
        or a1, s3, r0
        jal Render.TEXTURE_INIT_
        nop
        addiu t0, s1, 0x24
        sw t0, 0x54(v0)
        or a0, s0, r0
        or a1, s3, r0
        jal Render.TEXTURE_INIT_
        nop
        addiu t0, s1, 0x38
        sw t0, 0x54(v0)
        or a0, s0, r0
        or a1, s3, r0
        jal Render.TEXTURE_INIT_
        nop
        addiu t0, s1, 0x4c
        sw t0, 0x54(v0)
        lw t0, 0x2c(s2)
        sw t0, 0x0(s1)
        sw r0, 0x4(s1)
        sw r0, 0x8(s1)
        lui t0, 0x8013
        lw t0, 0xc64(t0)
        sw t0, 0xc(s1)
        sb r0, 0x65(s1)
        addiu t0, r0, 0xb4
        sb t0, 0x68(s1)
        sb r0, 0x69(s1)
        addiu t0, r0, 0x4
        sw t0, 0x84(s0)
        or a0, s0, r0
        jal Global.native_entry.hud.construct_private_objects_native_call
        nop
        or a0, s0, r0
        lui a1, 0x8011
        addiu a1, a1, -0x11e8
        addiu a2, r0, 0x1
        or a3, r0, r0
        jal Render.REGISTER_OBJECT_ROUTINE_
        nop
    private_hud_constructor_restore_frame:
        lw s3, 0x3c(sp)
        lw s2, 0x40(sp)
        lw s1, 0x44(sp)
        lw s0, 0x48(sp)
        lw ra, 0x4c(sp)
        jr ra
        addiu sp, sp, 0x50
    private_hud_update_b_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        jal Global.native_entry.hud.update_b_native_call
        nop
        jal K76PrivateFighterHistory.p6_hud_reset_callback
        nop
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    private_hud_update_c_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        jal Global.native_entry.hud.display_percent
        nop
        lui t0, (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16)
        lw t1, K76PrivateMatchStorage.p5_active & 0xFFFF(t0)
        beqz t1, private_hud_update_c_restore_frame
        nop
        lui t2, 0x8013
        addiu t2, t2, 0x1748
        lw t3, 0x60(t2)
        beqz t3, private_hud_update_c_restore_frame
        nop
        addiu t3, r0, 0x1
        sb t3, 0x69(t2)
    private_hud_update_c_restore_frame:
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
        j p5_hud_setup_and_visibility_
        nop
        private_hud_lookup_match_record:
        sltiu at, t7, 0x4
        beqz at, private_hud_return_p5_match_field
        lui t9, (((K76LegacyResidentStorage.legacy_command_state_base) + 0x8000) >> 16)
        jr ra
        addiu t9, t9, ((K76LegacyResidentStorage.legacy_command_state_base) & 0xFFFF)
    private_hud_return_p5_match_field:
        jr ra
        addiu t9, t9, ((K76PrivateMatchStorage.p5_match_record + 0x28) & 0xFFFF)
        lui t3, 0x8013
        addiu t3, t3, 0x1748
        lw t2, 0x60(t3)
        bnez t2, private_hud_initialize_visibility_loop
        nop
        addiu t2, t0, 0x3ad0
        lui t3, 0x8013
        sw t2, 0x1588(t3)
        jal K76PrivateFighterHistory.p6_hud_reset_callback
        nop
    private_hud_initialize_visibility_loop:
        lui t0, 0x8013
        addiu t0, t0, 0x1598
        addiu t1, r0, 0x5
    private_hud_show_existing_slot:
        lw t2, 0x60(t0)
        beqz t2, private_hud_advance_visibility_slot
        nop
        addiu t3, r0, 0x1
        sb t3, 0x69(t0)
    private_hud_advance_visibility_slot:
        addiu t0, t0, 0x6c
        addiu t1, t1, -0x1
        bnez t1, private_hud_show_existing_slot
        nop
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
        nop
    if pc() - p5_match_record_capture_ != 0x4EC {
        error "p5_private_match_record_and_lifecycle_ recovered size changed"
    }
}
