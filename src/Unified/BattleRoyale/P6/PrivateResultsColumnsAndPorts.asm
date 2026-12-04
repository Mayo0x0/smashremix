    // Exact instruction and typed-data recovery. Existing page placement retained.
    include "NativeResultsColumnAndKO.asm"
    p5_private_port_pointer_:
    lbu k0, 0xd(s1)
    addiu k0, k0, -0x4
    beqz k0, private_results_p5_command_storage
    nop
    lw at, 0x0(at)
    j Command.hitbox_compute_record_index
    nop
    private_results_p5_command_storage:
    lui at, ((K76RecoveredState.legacy_command_hitbox_storage) >> 16)
    ori at, at, ((K76RecoveredState.legacy_command_hitbox_storage) & 0xFFFF)
    j Command.hitbox_compute_record_index
    nop
    p5_p6_private_port_pointer_:
    lbu k0, 0xd(s2)
    addiu k0, k0, -0x4
    beqz k0, private_results_p5_p6_command_storage
    nop
    lui t0, (CommandCollisionState.port_record_table >> 16)
    ori t0, t0, (CommandCollisionState.port_record_table & 0xFFFF)
    lbu t1, 0xd(s2)
    sll t1, t1, 0x2
    addu t0, t0, t1
    lw t0, 0x0(t0)
    j Command.hitbox_direction_resume
    nop
    private_results_p5_p6_command_storage:
    lui t0, ((K76RecoveredState.legacy_command_hitbox_storage) >> 16)
    ori t0, t0, ((K76RecoveredState.legacy_command_hitbox_storage) & 0xFFFF)
    j Command.hitbox_direction_resume
    results_draw_private_port_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    beqz t8, private_results_draw_private_restore_registers
    nop
    addiu a0, r0, 0x4
    jal Global.native_entry.results.get_column_x
    nop
    mfc1 a1, f0
    lw a0, 0x5c(sp)
    lw a2, 0x4c(sp)
    lui t8, (K76PrivateFighterHistory.private_results_state_record >> 16)
    ori t8, t8, (K76PrivateFighterHistory.private_results_state_record & 0xFFFF)
    lbu a3, 0x4(t8)
    addiu t9, r0, 0x4
    sw t9, 0x10(sp)
    jal Global.native_entry.results.draw_number
    nop
    private_results_draw_private_restore_registers:
    lw ra, 0x44(sp)
    ldc1 f20, 0x38(sp)
    lw s0, 0x40(sp)
    jr ra
    addiu sp, sp, 0x60
    fill 0x40, 0 // retained padding / retired space
    private_index_guard_:
    addiu at, r0, 0x10
    beq t2, at, private_results_item_skip_private_index
    addu t1, t1, t2
    lw a1, 0x0(t1)
    j Item.match_begin_with_item_.starting_item_check_selection
    nop
    private_results_item_skip_private_index:
    j Item.match_begin_with_item_._next
    results_sprite_scale_gate_:
    lui t8, ((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t8, VersusModeState.br_mode_flag & 0xFFFF(t8)
    beqz t8, private_results_sprite_scale_resume_iteration
    nop
    beqz s2, private_results_sprite_scale_resume_iteration
    lui t8, 0x3f33
    ori t8, t8, 0x3333
    sw t8, 0x18(s2)
    sw t8, 0x1c(s2)
    private_results_sprite_scale_resume_iteration:
    beq s0, s4, private_results_sprite_scale_exit
    addiu s1, s1, 0x4
    j Global.native_entry.results.scale_sprite_next
    nop
    private_results_sprite_scale_exit:
    j Global.native_entry.results.scale_sprite_exit
    fill 0x2C, 0 // retained padding / retired space
