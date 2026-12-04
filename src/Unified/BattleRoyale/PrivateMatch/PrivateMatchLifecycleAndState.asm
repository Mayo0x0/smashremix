    include "NativeDefaultCPULevel.asm"
fill 0x4, 0 // original zero padding
    include "NativeParticipantMask.asm"
fill 0x14, 0 // original zero padding
scope BRClosedNativeHudSlotsFinal {
    br_hud_native_slot_resolve_:
    // Native loop counter: 4=P1, 3=P2, 2=P3, 1=P4.
    sltiu   t3, t2, 0x0003
    beq     t3, r0, _active
    nop

    // Optional P3/P4: check native VS type. P1/P2 are required by BR.
    addiu   t3, t2, -0x0002
    beq     t3, r0, _p3_type
    nop

    lui     t3, (((Global.vs.p4 + Global.vs.P_TYPE) + 0x8000) >> 16)
    lbu     t3, Global.vs.p4 + Global.vs.P_TYPE & 0xFFFF(t3)             // P4 type
    b       _type_checked
    nop

_p3_type:
    lui     t3, (((Global.vs.p3 + Global.vs.P_TYPE) + 0x8000) >> 16)
    lbu     t3, Global.vs.p3 + Global.vs.P_TYPE & 0xFFFF(t3)             // P3 type

_type_checked:
    addiu   t3, t3, -0x0002
    beq     t3, r0, _closed
    nop

_active:
    // Exact inherited active-slot loads.
    lw      t3, 0x0060(t0)
    lw      t3, 0x0074(t3)
    j       K76NativeMatchHistory.stockhead_layout_apply_x_offset
    nop

_closed:
    // Mirror the skipped native loop tail without touching a missing HUD object.
    addiu   t1, t1, 0x0004
    addiu   t2, t2, -0x0001
    bnez    t2, br_hud_native_slot_resolve_
    addiu   t0, t0, 0x006C
    j       K76NativeMatchHistory.stockhead_layout_position_private_sprite
    nop

}
fill 0x18, 0 // original zero padding
scope K76PrivateFighterHistory {
    private_command_and_ai_port_hooks_:
        sltiu at, t4, 0x4
        beqz at, private_history_damage_native_index_out_of_range
        ori t3, t3, (CharacterSelectDebugMenu.Damage.state_table & 0xFFFF)
        j CharacterSelectDebugMenu.Damage.char_init_.initial_damage_read_port_setting
        nop
    private_history_damage_native_index_out_of_range:
        or t7, r0, r0
        j CharacterSelectDebugMenu.Damage.char_init_._end
        nop
        j CharacterSelectDebugMenu.Damage.char_init_._end
    private_history_franklin_first_port_gate:
        sltiu at, t2, 0x4
        bnez at, private_history_franklin_first_native_table
        nop
        sll at, t2, 0x2
        lui t2, (((K76PrivateFighterHistory.legacy_tech_reset_return_word) + 0x8000) >> 16)
        addiu t2, t2, ((K76PrivateFighterHistory.legacy_tech_reset_return_word) & 0xFFFF)
        addu at, t2, at
        lw t2, 0x0(at)
        j Item.FranklinBadge.grant_projectile_immunity_.franklin_projectile_check_badge
        nop
    private_history_franklin_first_native_table:
        lui at, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori at, at, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.grant_projectile_immunity_.franklin_projectile_read_native_badge
        nop
    private_history_franklin_second_port_gate:
        sltiu at, t7, 0x4
        bnez at, private_history_franklin_second_native_table
        nop
        sll at, t7, 0x2
        lui t7, (((K76PrivateFighterHistory.legacy_tech_reset_return_word) + 0x8000) >> 16)
        addiu t7, t7, ((K76PrivateFighterHistory.legacy_tech_reset_return_word) & 0xFFFF)
        addu at, t7, at
        lw t7, 0x0(at)
        j Item.FranklinBadge.grant_item_immunity_.franklin_item_check_badge
        nop
    private_history_franklin_second_native_table:
        lui at, (Item.FranklinBadge.players_with_franklin_badge >> 16)
        ori at, at, (Item.FranklinBadge.players_with_franklin_badge & 0xFFFF)
        j Item.FranklinBadge.grant_item_immunity_.franklin_item_read_native_badge
        nop
    if pc() - private_command_and_ai_port_hooks_ != 0x94 {
        error "private_command_and_ai_port_hooks_ recovered size changed"
    }

    // Existing private HUD update wrapper.
    OS.align(128) // preserve verified original alignment
    private_hud_update_callback_:
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw s0, 0x18(sp)
        or s0, a0, r0
        jal save_private_controller_globals_
        nop
        lui t1, 0x800a
        lbu t2, 0x4d19(t1)
        addiu t3, r0, 0x1
        bne t2, t3, private_history_hud_update_restore_registers
        nop
        lw t0, 0x84(s0)
        beqz t0, private_history_hud_update_restore_registers
        nop
        lw t1, 0x20(t0)
        addiu t2, r0, 0x1
        bne t1, t2, private_history_hud_update_restore_registers
        nop
        lbu t1, 0x18f(t0)
        andi t1, t1, 0x2
        bnez t1, private_history_hud_update_restore_registers
        nop
        lw t1, 0x24(t0)
        addiu t2, r0, 0xdd
        beq t1, t2, private_history_hud_call_native_update
        nop
        addiu t2, r0, 0xde
        bne t1, t2, private_history_hud_update_restore_registers
        nop
    private_history_hud_call_native_update:
        jal Global.native.transition_to_idle_
        or a0, s0, r0
    private_history_hud_update_restore_registers:
        lw t0, 0x84(s0)
        lw s0, 0x18(sp)
        lw ra, 0x1c(sp)
        jr ra
        addiu sp, sp, 0x20
        nop
    if pc() - private_hud_update_callback_ != 0x94 {
        error "private_hud_update_callback_ recovered size changed"
    }

    // Initialize private participant records and preserve their accepted field values.
    OS.align(64) // preserve verified original alignment
    private_slot_initialization_:
        lbu t0, 0xd(a1)
        sltiu t1, t0, 0x4
        beqz t1, private_history_slot_add_native_offset
        nop
        j AI.level_ten.cpu_di_
        nop
    private_history_slot_add_native_offset:
        addu at, at, t6
        jr ra
    include "NativeParticipantInitialization.asm"
    if pc() - private_slot_initialization_ != 0xA4 {
        error "private_slot_initialization_ recovered size changed"
    }

    // Existing native command invocation and private port table dispatches.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
}
fill 0xC, 0 // original zero padding
scope K76PrivateP6State {
    include "P6FighterRecord.asm"
    // Original private P6 pointer record, matching the P5 record schema.
    pointer_record:
    dw pointer_entries, 0, 0
    pointer_entries:
    dw K76PrivateFighterHistory.private_ai_tech_lookup_and_reset_ + 0xC, pointer_entry_3, pointer_entry_6
    pointer_entry_3:
    dw K76PrivateFighterHistory.private_ai_tech_lookup_and_reset_ + 0x20, pointer_entry_6, pointer_entries
    pointer_entry_6:
    dw K76PrivateFighterHistory.private_ai_tech_lookup_and_reset_ + 0x34, 0, pointer_entry_3
}

fill 4, 0 // original trailing pointer-record padding
