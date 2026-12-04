    // Snapshot the four original controller/global words into private storage.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    save_private_controller_globals_:
        lui t2, 0x8004
        lw t3, 0x6a64(t2)
        lw t4, 0x6a54(t2)
        lw t5, 0x6a60(t2)
        lw t6, -0x478c(t2)
        lui t7, ((K76PrivateFighterHistory.legacy_hud_scratch_next) >> 16)
        ori t7, t7, ((K76PrivateFighterHistory.legacy_hud_scratch_next) & 0xFFFF)
        sw t3, 0x0(t7)
        sw t4, 0x4(t7)
        sw t5, 0x8(t7)
        sw t6, 0xc(t7)
        jr ra
    if pc() - save_private_controller_globals_ != 0x30 {
        error "save_private_controller_globals_ recovered size changed"
    }

    // Existing native input/AI calls under temporarily selected logical-port limits, restoring prior limits.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    private_controller_context_wrappers_:
        lui t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) & 0xFFFF)
        lw t1, 0x0(t0)
        addiu t1, r0, 0x6
        sw t1, 0x0(t0)
        lw t1, 0x18(a0)
    private_bridge_resource_scan_object:
        beqz t1, private_bridge_resource_scan_complete
        nop
        lw t2, 0x10(t1)
        addiu t3, r0, 0x4
        beq t2, t3, private_bridge_resource_entry_zero
        nop
        addiu t3, r0, 0x3
        beq t2, t3, private_bridge_resource_entry_one
        nop
        addiu t3, r0, 0x2
        beq t2, t3, private_bridge_resource_entry_two
        nop
        addiu t3, r0, 0x1
        beq t2, t3, private_bridge_resource_entry_three
        nop
        beqz t2, private_bridge_resource_entry_four
        nop
    private_bridge_resource_advance_object:
        lw t1, 0x0(t1)
        b private_bridge_resource_scan_object
        nop
    private_bridge_resource_entry_zero:
        lui t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_0) >> 16)
        ori t4, t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_0) & 0xFFFF)
        sw t4, 0x1c(t1)
        sw t4, 0x20(t1)
        b private_bridge_resource_advance_object
        nop
    private_bridge_resource_entry_one:
        lui t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_1) >> 16)
        ori t4, t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_1) & 0xFFFF)
        sw t4, 0x1c(t1)
        sw t4, 0x20(t1)
        b private_bridge_resource_advance_object
        nop
    private_bridge_resource_entry_two:
        lui t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_2) >> 16)
        ori t4, t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_2) & 0xFFFF)
        sw t4, 0x1c(t1)
        sw t4, 0x20(t1)
        b private_bridge_resource_advance_object
        nop
    private_bridge_resource_entry_three:
        lui t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_3) >> 16)
        ori t4, t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_3) & 0xFFFF)
        sw t4, 0x1c(t1)
        sw t4, 0x20(t1)
        b private_bridge_resource_advance_object
        nop
    private_bridge_resource_entry_four:
        lui t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_4) >> 16)
        ori t4, t4, ((K76PrivateFighterHistory.legacy_hud_resource_entry_4) & 0xFFFF)
        sw t4, 0x1c(t1)
        sw t4, 0x20(t1)
    private_bridge_resource_scan_complete:
        j private_ai_context_and_hud_center_
        nop
        legacy_hud_resource_entry_0: // original emitted word; overlapping legacy references preserved
        lui t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) & 0xFFFF)
        lw t1, 0x0(t0)
        addiu t1, r0, 0x5
        sw t1, 0x0(t0)
        j Global.native_entry.fighter.main_proc_physics_map_default
        nop
        nop
        legacy_hud_resource_entry_1: // original emitted word; overlapping legacy references preserved
        lui t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) & 0xFFFF)
        lw t1, 0x0(t0)
        addiu t1, r0, 0x4
        sw t1, 0x0(t0)
        j Global.native_entry.fighter.main_proc_physics_map_capture
        nop
        nop
        legacy_hud_resource_entry_2: // original emitted word; overlapping legacy references preserved
        lui t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) & 0xFFFF)
        lw t1, 0x0(t0)
        addiu t1, r0, 0x3
        sw t1, 0x0(t0)
        j Global.native_entry.fighter.legacy_resource_entry_two_resume
        nop
        nop
        legacy_hud_resource_entry_3: // original emitted word; overlapping legacy references preserved
        lui t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) & 0xFFFF)
        lw t1, 0x0(t0)
        addiu t1, r0, 0x2
        sw t1, 0x0(t0)
        j Global.native_entry.fighter.legacy_resource_entry_three_resume
        nop
        nop
        legacy_hud_resource_entry_4: // original emitted word; overlapping legacy references preserved
        lui t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_hud_scratch_base) & 0xFFFF)
        lw t1, 0x0(t0)
        addiu t1, r0, 0x1
        sw t1, 0x0(t0)
        j Global.native_entry.fighter.main_proc_update_main
        nop
    if pc() - private_controller_context_wrappers_ != 0x17C {
        error "private_controller_context_wrappers_ recovered size changed"
    }

    // Existing private build tag, exact bytes retained.
    fill 0x4, 0
    legacy_hud_scratch_base: // existing K76 zero-filled storage
    fill 0x18, 0
    legacy_hud_scratch_next: // existing K76 zero-filled storage
    fill 0x28, 0
    legacy_hud_scratch_tail: // existing K76 zero-filled storage
    fill 0x14, 0
    private_build_tag:
    db "BR9F"

