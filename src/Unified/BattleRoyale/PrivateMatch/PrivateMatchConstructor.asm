    // Original private P5 fighter constructor, builds fighter descriptor, calls resource bridge and native constructor.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    p5_match_constructor_:
        jal Global.native_entry.fighter.private_match_constructor_native_call
    p5_constructor_resume:
        nop
        addiu sp, sp, -0xb0
        sw s6, 0xa8(sp)
        sw s7, 0xac(sp)
        lui t0, (((VersusModeState.br_mode_flag) + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t0)
        beqz t1, private_bridge_constructor_restore_registers
        nop
        lui s7, (((K76PrivateFighterHistory.legacy_hud_scratch_tail) + 0x8000) >> 16)
        addiu s7, s7, ((K76PrivateFighterHistory.legacy_hud_scratch_tail) & 0xFFFF)
        addiu t0, r0, 0x1
        sw t0, 0x0(s7)
        lui t0, 0x800a
        lw t1, 0x4d80(t0)
        sw t1, 0x18(s7)
        beqz t1, private_bridge_constructor_default_state
        nop
        lw s6, 0x84(t1)
        beqz s6, private_bridge_constructor_default_state
        nop
        lui t0, 0x8011
        addiu t0, t0, 0x6dd0
        addiu t1, sp, 0x20
        addiu t2, r0, 0x10
    private_bridge_constructor_copy_words:
        lw t3, 0x0(t0)
        sw t3, 0x0(t1)
        addiu t0, t0, 0x4
        addiu t1, t1, 0x4
        addiu t2, t2, -0x1
        bnez t2, private_bridge_constructor_copy_words
        nop
        jal BRRandomResultsFix.random_results_resolve_full_roster_
        nop
        lw t4, 0x18(s7)
        lw t4, 0x74(t4)
        j PrivateP6HudLifecycle.p6_constructor_copy_source_field
        nop
        private_bridge_constructor_copy_source_fields:
        lw t3, 0x20(t4)
        sw t3, 0x28(sp)
        lw t3, 0x24(t4)
        sw t3, 0x2c(sp)
        addiu t3, r0, 0x1
        sw t3, 0x30(sp)
        lbu t3, 0xc(s6)
        sb t3, 0x34(sp)
        addiu t3, r0, 0x4
        sb t3, 0x35(sp)
        lbu t3, 0xe(s6)
        sb t3, 0x36(sp)
        lbu t3, 0x10(s6)
        sb t3, 0x37(sp)
        sb r0, 0x38(sp)
        lbu t3, 0x12(s6)
        sb t3, 0x39(sp)
        jal BRP5P6DefaultCPULevel.br_default_cpu_level_
        addiu t3, r0, 0x1
        sb v0, 0x3a(sp)
        sb t3, 0x3b(sp)
        addiu t3, r0, 0xc0
        sb t3, 0x3f(sp)
        sw r0, 0x44(sp)
        addiu t3, r0, 0x1
        sw t3, 0x48(sp)
        lw t3, 0x1b0(s6)
        sw t3, 0x4c(sp)
        lw a0, 0x20(sp)
        jal private_character_resource_bridge_
        nop
        sw v0, 0x58(sp)
        jal Global.native.make_fighter_
        addiu a0, sp, 0x20
        j PrivateP6HudLifecycle.p6_constructor_store_object
        nop
        nop
    private_bridge_constructor_resume_auxiliary_resource:
        lw t0, 0x84(v0)
        j PrivateP6HudLifecycle.p6_constructor_store_fighter_and_read_flags
        nop
        private_bridge_constructor_merge_flags:
        andi t2, t2, 0xf0
        ori t2, t2, 0x1
        nop
        nop
        lw t3, 0x18(v0)
    private_bridge_constructor_scan_hud_objects:
        beqz t3, private_bridge_constructor_dispatch_p6
        nop
        lw t5, 0x10(t3)
        addiu t8, r0, 0x5
        bne t5, t8, private_bridge_constructor_store_object_flag
        nop
        lui t7, (((K76PrivateFighterHistory.legacy_hud_context_entry) + 0x8000) >> 16)
        addiu t7, t7, ((K76PrivateFighterHistory.legacy_hud_context_entry) & 0xFFFF)
        sw t7, 0x1c(t3)
        sw t7, 0x20(t3)
    private_bridge_constructor_store_object_flag:
        slti t6, t5, 0x0
        sb t6, 0x15(t3)
        lw t3, 0x0(t3)
        b private_bridge_constructor_scan_hud_objects
        nop
    private_bridge_constructor_dispatch_p6:
        addiu t0, r0, 0x1e
        sw t0, 0x0(s7)
        j p6_fighter_constructor_path_
        nop
        private_bridge_constructor_set_native_state:
        addiu t0, r0, 0x3
        sw t0, 0x0(s7)
        b private_bridge_constructor_restore_registers
        nop
    private_bridge_constructor_default_state:
        addiu t0, r0, 0x6
        sw t0, 0x0(s7)
    private_bridge_constructor_restore_registers:
        lw s6, 0xa8(sp)
        lw s7, 0xac(sp)
        addiu sp, sp, 0xb0
        j Global.native_entry.fighter.private_constructor_resume
        nop
    if pc() - p5_match_constructor_ != 0x1C4 {
        error "p5_match_constructor_ recovered size changed"
    }

