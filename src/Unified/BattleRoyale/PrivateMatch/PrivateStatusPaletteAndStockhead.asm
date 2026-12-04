scope K76NativeMatchHistory {
    private_match_status_1p_gate_:
        beqz t7, private_status_resume_native_init
        nop
        lw t3, 0x24(sp)
        lui t4, 0x800d
        ori t4, t4, 0x86b4
        bne t3, t4, private_status_skip_native_init
        nop
        lui t4, 0x800a
        lbu t3, 0x4ad0(t4)
        addiu t3, t3, -0x16
        bnez t3, private_status_skip_native_init
        nop
        lbu t3, 0x4ae0(t4)
        bnez t3, private_status_skip_native_init
        nop
        or t7, r0, r0
        j CharacterSelectDebugMenu.Damage.char_init_.initial_damage_read_current_screen
        lui t4, 0x800a
    private_status_resume_native_init:
        j CharacterSelectDebugMenu.Damage.char_init_.initial_damage_read_current_screen
        lui t4, 0x800a
    private_status_skip_native_init:
        j CharacterSelectDebugMenu.Damage.char_init_._end
        nop
    if pc() - private_match_status_1p_gate_ != 0x58 {
        error "private_match_status_1p_gate_ recovered size changed"
    }

    // Route private palette port to existing native lookup.
    OS.align(64) // preserve verified original alignment
    private_palette_port_adapter_:
        addiu at, r0, 0x4
        bne a1, at, private_palette_blastzone_native_toggle
        nop
        or a1, r0, r0
    private_palette_blastzone_native_toggle:
        lui t7, (Toggles.entry_blastzone_gfx >> 16)
        ori t7, t7, (Toggles.entry_blastzone_gfx & 0xFFFF)
        j Accessibility.blastzone_explode_gfx.blastzone_read_gfx_setting
        nop
    if pc() - private_palette_port_adapter_ != 0x20 {
        error "private_palette_port_adapter_ recovered size changed"
    }

    // Existing constructor caller/scene checks, BR private versus native record store.
    p5_match_record_update_dispatch_:
        lw t0, 0x24(sp)
        lui t1, 0x800d
        ori t1, t1, 0x86b4
        bne t0, t1, private_palette_match_record_return
        nop
        lui t1, 0x800a
        lbu t0, 0x4ad0(t1)
        addiu t0, t0, -0x16
        bnez t0, private_palette_match_record_return
        nop
        lbu t0, 0x4ae0(t1)
        bnez t0, private_palette_match_record_return
        lui t1, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
        lw t1, VersusModeState.br_mode_flag & 0xFFFF(t1)
        beqz t1, private_palette_match_record_native_update
        lui t1, 0x800a
        j p5_match_record_capture_
    private_palette_match_record_native_update:
        lbu t0, 0xd(v1)
        lw t1, 0x50e8(t1)
        beqz t1, private_palette_match_record_return
        sll t2, t0, 0x3
        subu t2, t2, t0
        sll t2, t2, 0x2
        addu t2, t2, t0
        sll t2, t2, 0x2
        addu t1, t1, t2
        sw t7, 0x6c(t1)
        nop
    private_palette_match_record_return:
        jr ra
        lw a2, 0x9c8(v1)
    if pc() - private_palette_port_adapter_ != 0x98 {
        error "p5_match_record_update_dispatch_ recovered size changed"
    }

    // Build stockhead sprite from fighter resource, set scale, colors and flags; retains fallback.
    private_stockhead_sprite_copy_:
        addiu sp, sp, -0x18
        sw ra, 0x14(sp)
        sw s0, 0x10(sp)
        or s0, a0, r0
        lw t0, 0x9c8(a1)
        beqz t0, private_palette_stockhead_native_copy
        nop
        lw t0, 0x340(t0)
        beqz t0, private_palette_stockhead_native_copy
        nop
        lw a1, 0x8(t0)
        beqz a1, private_palette_stockhead_native_copy
        nop
        jal Render.TEXTURE_INIT_
        or a0, s0, r0
        jal K76NativeHudCamera.br_stockhead_zero_gate_
        lh t2, 0x14(v0)
        lui t0, 0x3f80
        sw t0, 0x18(v0)
        sw t0, 0x1c(v0)
        lui t0, 0x8013
        lw t0, 0x1300(t0)
        lbu t1, 0x50(t0)
        sb t1, 0x28(v0)
        lbu t1, 0x51(t0)
        sb t1, 0x29(v0)
        lbu t1, 0x52(t0)
        sb t1, 0x2a(v0)
        addiu t1, r0, 0x201
        sh t1, 0x24(v0)
        b private_palette_stockhead_copy_return
        nop
    private_palette_stockhead_native_copy:
        or a0, s0, r0
        or a1, r0, r0
        jal Global.native_entry.hud.stockhead_sprite_copy_native_call
        nop
        addiu t0, r0, 0x4
        sh t0, 0x24(v0)
    private_palette_stockhead_copy_return:
        lw s0, 0x10(sp)
        lw ra, 0x14(sp)
        jr ra
        addiu sp, sp, 0x18
    if pc() - private_palette_port_adapter_ != 0x140 {
        error "private_stockhead_sprite_copy_ recovered size changed"
    }

    // Existing active/stock predicate for stockhead continuation.
    private_stockhead_native_continuation_:
        sltiu at, t6, 0x2
        beqz at, private_palette_stockhead_native_index_gate
        lui k0, (((K76PrivateMatchStorage.p5_active) + 0x8000) >> 16)
        lw k1, K76PrivateMatchStorage.p5_active & 0xFFFF(k0)
        beqz k1, private_palette_stockhead_resume_vs_dispatch
        lw k1, K76PrivateMatchStorage.p5_fighter_struct & 0xFFFF(k0)
        lb k1, 0x14(k1)
        bltz k1, private_palette_stockhead_resume_vs_dispatch
        nop
        bnez t6, private_palette_stockhead_native_continuation
    private_palette_stockhead_resume_vs_dispatch:
        nop
        j K76VsMode.versus_menu_resume_native_descriptor
    private_palette_stockhead_native_index_gate:
        nop
    private_palette_stockhead_native_continuation:
        j Global.native_entry.hud.stockhead_port_adapter_resume
    if pc() - private_palette_port_adapter_ != 0x178 {
        error "private_stockhead_native_continuation_ recovered size changed"
    }

    // Keep the original P5 special index path and native shift.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    private_port_table_index_hook_:
        sw at, 0x0(sp)
        ori at, r0, 0x4
        beq t2, at, private_palette_cpu_weight_return_zero
        nop
        lw at, 0x0(sp)
        sll t2, t2, 0x2
        j K76ResidualRoutines.falcon_cpu_read_port_attack_weight
        nop
    private_palette_cpu_weight_return_zero:
        lw at, 0x0(sp)
        j K76ResidualRoutines.cpu_attack_weight_return_zero
        nop
    if pc() - private_port_table_index_hook_ != 0x2C {
        error "private_port_table_index_hook_ recovered size changed"
    }

    // Existing player identity override and stockhead positioning loop.
}
