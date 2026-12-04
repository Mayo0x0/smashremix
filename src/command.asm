// Command.asm (Fray)

// This file adds support for new commands in the moveset microcode

include "OS.asm"

scope Command {
    constant HITBOX_STRUCT_BASE(0x294)
    constant HITBOX_STRUCT_SIZE(0xC4)

    // @ Description
    // function which executes a custom moveset command (0xD0-0xFF)
    // commands 0xD0-0xFF are usually unsupported, which means they can be used as custom commands
    scope load_command_: {
        // s2 = player struct
        // v0 = current commmand offset
        // 0x86C = current command in struct
        OS.save_registers()                 // full register save
        lbu     a3, 0x0000(v0)              // a3 = command byte
        addiu   t0, a3, -0x00D0             // ~
        bltz    t0, _skip                   // skip if command < 0xD0
        nop

        _load:
        sll     t1, t0, 0x2                 // t1 = offset ((command - 0xD0) * 4))
        li      t2, command_table           // t2 = command_table
        addu    t1, t1, t2                  // t1 = command_table + offset
        lw      t1, 0x0000(t1)              // t1 = command asm address
        beq     t1, r0, _end                // skip if t1 = NULL
        ori     t8, r0, 0x0004              // next command = 0x0004
        jalr    t1                          // jump to custom command
        nop

        _end:
        // t8 = next command offset/current command length
        // v0 = current command
        lw      v0, 0x0008(sp)              // ~
        lw      s0, 0x0048(sp)              // load v0, s0
        addu    v0, v0, t8                  // v0 = next command
        sw      v0, 0x0004(s0)              // store next command in player struct
        sw      v0, 0x0008(sp)              // store next command in stack

        _skip:
        OS.restore_registers()              // full register load
        lw      a3, 0x0000(v0)              // original line 1
        srl     a3, a3, 0x1A                // original line 2
        jr      ra                          // return
        nop
    }

    // @ Description
    // function which executes a custom moveset command (0xD0-0xFF), excludes certain commands
    // commands 0xD0-0xFF are usually unsupported, which means they can be used as custom commands
    scope load_command_2_: {
        // s2 = player struct
        // v0 = current commmand offset
        // 0x86C = current command in struct
        OS.save_registers()                 // full register save
        lbu     a3, 0x0000(v0)              // a3 = command byte
        addiu   t0, a3, -0x00D0             // ~
        bltz    t0, _skip                   // skip if command < 0xD0
        nop

        _load:
        sll     t1, t0, 0x2                 // t1 = offset ((command - 0xD0) * 4))
        li      t2, command_table_2         // t2 = command_table
        addu    t1, t1, t2                  // t1 = command_table + offset
        lw      t1, 0x0000(t1)              // t1 = command asm address
        beq     t1, r0, _end                // skip if t1 = NULL
        ori     t8, r0, 0x0004              // next command = 0x0004
        jalr    t1                          // jump to custom command
        nop

        _end:
        // t8 = next command offset/current command length
        // v0 = current command
        lw      v0, 0x0008(sp)              // ~
        lw      s0, 0x0048(sp)              // load v0, s0
        addu    v0, v0, t8                  // v0 = next command
        sw      v0, 0x0004(s0)              // store next command in player struct
        sw      v0, 0x0008(sp)              // store next command in stack

        _skip:
        OS.restore_registers()              // full register load
        lw      a3, 0x0000(v0)              // original line 1
        srl     a3, a3, 0x1A                // original line 2
        jr      ra                          // return
        nop
    }

    // @ Description
    // General purpose. Runs when a character changes actions.
    // Existing K76 native command handlers, collision records, and action reset.
    change_action_and_reset_:
    change_action_: // existing native command entry
        sw s1, 0x18(sp)
        sw s0, 0x14(sp)
        addiu sp, sp, -0x70
        sw at, 0x4(sp)
        sw v0, 0x8(sp)
        sw v1, 0xc(sp)
        sw a0, 0x10(sp)
        sw a1, 0x14(sp)
        sw a2, 0x18(sp)
        sw a3, 0x1c(sp)
        sw t0, 0x20(sp)
        sw t1, 0x24(sp)
        sw t2, 0x28(sp)
        sw t3, 0x2c(sp)
        sw t4, 0x30(sp)
        sw t5, 0x34(sp)
        sw t6, 0x38(sp)
        sw t7, 0x3c(sp)
        sw t8, 0x40(sp)
        sw t9, 0x44(sp)
        sw s0, 0x48(sp)
        sw s1, 0x4c(sp)
        sw s2, 0x50(sp)
        sw s3, 0x54(sp)
        sw s4, 0x58(sp)
        sw s5, 0x5c(sp)
        sw s6, 0x60(sp)
        sw s7, 0x64(sp)
        sw s8, 0x68(sp)
        sw ra, 0x6c(sp)
        include "Unified/Gameplay/FalconRemix/Runtime/CommandActionObserver.asm"
        lw a0, 0x10(sp)
        lw t3, 0x84(a0)
        lui t0, (K76RecoveredState.command_multiplier >> 16)
        ori t0, t0, (K76RecoveredState.command_multiplier & 0xFFFF)
        lbu t1, 0xd(t3)
        sll t1, t1, 0x2
        addu t0, t0, t1
        lui t2, 0x3f80
        sw t2, 0x0(t0)
        lui t0, (K76RecoveredState.env_moveset >> 16)
        ori t0, t0, (K76RecoveredState.env_moveset & 0xFFFF)
        lw t3, 0x84(a0)
        lbu t1, 0xd(t3)
        sll t1, t1, 0x2
        addu t0, t0, t1
        sw r0, 0x0(t0)
        lui t0, ((Global.current_screen) >> 16)
        ori t0, t0, (Global.current_screen & 0xFFFF)
        lbu t0, 0x0(t0)
        ori t1, r0, 0x36
        bne t0, t1, change_action_restore_item_and_registers
        nop
        lui t0, (Training.action_control_object >> 16)
        ori t0, t0, (Training.action_control_object & 0xFFFF)
        lw t0, 0x0(t0)
        beqz t0, change_action_restore_item_and_registers
        lw t3, 0x84(a0)
        lbu t1, 0xd(t3)
        sll t1, t1, 0x2
        addu t0, t0, t1
        addiu t3, r0, -0x1
        sh t3, 0x30(t0)
    change_action_restore_item_and_registers:
        jal Item.respawn_with_item_
        nop
        lw at, 0x4(sp)
        lw v0, 0x8(sp)
        lw v1, 0xc(sp)
        lw a0, 0x10(sp)
        lw a1, 0x14(sp)
        lw a2, 0x18(sp)
        lw a3, 0x1c(sp)
        lw t0, 0x20(sp)
        lw t1, 0x24(sp)
        lw t2, 0x28(sp)
        lw t3, 0x2c(sp)
        lw t4, 0x30(sp)
        lw t5, 0x34(sp)
        lw t6, 0x38(sp)
        lw t7, 0x3c(sp)
        lw t8, 0x40(sp)
        lw t9, 0x44(sp)
        lw s0, 0x48(sp)
        lw s1, 0x4c(sp)
        lw s2, 0x50(sp)
        lw s3, 0x54(sp)
        lw s4, 0x58(sp)
        lw s5, 0x5c(sp)
        lw s6, 0x60(sp)
        lw s7, 0x64(sp)
        lw s8, 0x68(sp)
    end_hitbox_: // existing native command entry
        lw ra, 0x6c(sp)
        addiu sp, sp, 0x70
        j Command._change_action_return
        nop
    if pc() - change_action_and_reset_ != 0x188 {
        error "change_action_and_reset_ recovered size changed"
    }

    // Reset the existing collision and per-port ownership state after the character-specific helper.
    reset_fighter_collision_state_:
        lw v0, 0x84(a0)
        addiu sp, sp, -0x20
        sw t0, 0x4(sp)
        sw t1, 0x8(sp)
        sw a0, 0xc(sp)
        sw v1, 0x10(sp)
        sw ra, 0x14(sp)
        jal K76FalconRemix.kick_remix_enabled_
        or a0, v0, r0
        bnez v1, reset_collision_restore_frame
        nop
        lui t0, (CommandCollisionState.port_record_table >> 16)
        ori t0, t0, (CommandCollisionState.port_record_table & 0xFFFF)
        j K76PrivateFighterHistory.private_collision_reset_gate
        lbu t1, 0xd(v0)
        collision_index_resume:
        addu t0, t0, t1
        lw t0, 0x0(t0)
        collision_store_resume:
        sw r0, 0x0(t0)
        sw r0, 0x4(t0)
        sw r0, 0x8(t0)
        sw r0, 0xc(t0)
        j K76PrivateFighterHistory.private_hitbox_create_gate
        nop
    create_hitbox_: // existing native command entry
        addu t0, t0, t1
        lw t0, 0x0(t0)
        hitbox_create_resume:
        addiu t1, r0, -0x1
        sw t1, 0x0(t0)
        sw t1, 0x4(t0)
        lbu t0, 0x18c(v0)
        andi t0, t0, 0xff7f
        sw r0, 0x358(v0)
        sw r0, 0x41c(v0)
        sw r0, 0x4e0(v0)
        sw r0, 0x294(v0)
        sb t0, 0x18c(v0)
    reset_collision_restore_frame:
        lw ra, 0x14(sp)
        lw v1, 0x10(sp)
        lw a0, 0xc(sp)
        lw t1, 0x8(sp)
        lw t0, 0x4(sp)
        jr ra
        addiu sp, sp, 0x20
    if pc() - reset_fighter_collision_state_ != 0xA8 {
        error "reset_fighter_collision_state_ recovered size changed"
    }

    // Existing hitbox and texture dispatch paths.
    create_hitbox_and_texture_hooks_:
        addiu sp, sp, -0x10
        sw t0, 0x4(sp)
        sw t1, 0x8(sp)
        lui t0, (CommandCollisionState.port_record_table >> 16)
        ori t0, t0, (CommandCollisionState.port_record_table & 0xFFFF)
        j K76PrivateFighterHistory.private_hitbox_index_gate
        lbu t1, 0xd(s1)
        addu t0, t0, t1
        lw t0, 0x0(t0)
        hitbox_index_resume:
        sll t1, a1, 0x2
        addu t0, t0, t1
        sw r0, 0x0(t0)
        lui t0, (K76RecoveredState.hitbox_fgm_table >> 16)
        ori t0, t0, (K76RecoveredState.hitbox_fgm_table & 0xFFFF)
        j K76PrivateFighterHistory.private_texture_index_gate
        lbu t1, 0xd(s1)
        addu t0, t0, t1
        lw t0, 0x0(t0)
        texture_index_resume:
        sll t1, a1, 0x1
        addu t0, t0, t1
        addiu t1, r0, -0x1
        sh t1, 0x0(t0)
        lw t0, 0x4(sp)
        lw t1, 0x8(sp)
        addiu sp, sp, 0x10
        multu a1, t3
        mflo t6
        j Global.native_entry.command.texture_index_resume
        nop
    texture_form_fix_: // existing native command entry
        lw v0, 0x84(a0)
        sll t8, a1, 0x2
        lw t6, 0x8(v0)
        ori t9, r0, 0xd
        beq t6, t9, texture_form_return
        nop
        j Global.native_entry.command.texture_form_resume
        nop
    texture_form_return:
        jr ra
        nop
    if pc() - create_hitbox_and_texture_hooks_ != 0x9C {
        error "create_hitbox_and_texture_hooks_ recovered size changed"
    }

    // Existing finite-state, armor and hitbox-state command handlers.
    command_fsm_and_state_helpers_:
    fsm_: // existing native command entry
        addiu sp, sp, -0x8
        sw ra, 0x4(sp)
        lbu t0, 0x1(v0)
        beqz t0, fsm_load_sound_command_and_return
        lw a0, 0x4(s2)
        lw t0, 0x74(a0)
        addiu a0, t0, -0x64
        lw t1, 0x78(t0)
        lui t2, 0x3f80
        ori t2, t2, 0x0
        bne t1, t2, fsm_load_sound_command_and_return
        nop
        addiu t1, t2, 0x1
        sw t1, 0x78(t0)
    fsm_load_sound_command_and_return:
        lhu a1, 0x2(v0)
        jal Global.native.animation_fsm_
        sll a1, a1, 0x10
        lw ra, 0x4(sp)
        addiu sp, sp, 0x8
        ori t8, r0, 0x4
        jr ra
        nop
    armour_: // existing native command entry
        lhu t0, 0x2(v0)
        sll t0, t0, 0x10
        sw t0, 0x7e8(s2)
        ori t8, r0, 0x4
        jr ra
        nop
    include "Unified/Gameplay/FalconRemix/Runtime/ArmorCommand.asm"
    y_velocity_: // existing native command entry
        lhu t0, 0x2(v0)
        sll t0, t0, 0x10
        sw t0, 0x4c(s2)
        ori t8, r0, 0x4
        jr ra
        nop
    fast_fall_: // existing native command entry
        lbu t0, 0x3(v0)
        bnez t0, fast_fall_set_fighter_flag
        lbu t0, 0x18d(s2)
        andi t1, t0, 0x7
        b fast_fall_return_command_size
        sb t1, 0x18d(s2)
    fast_fall_set_fighter_flag:
        ori t1, t0, 0x8
        sb t1, 0x18d(s2)
    fast_fall_return_command_size:
        jr ra
        ori t8, r0, 0x4
    play_sfx_random_: // existing native command entry
        addiu sp, sp, -0x20
        lw t0, 0x190(s2)
        sll t0, t0, 0x4
        bltz t0, random_sfx_restore_frame
        sw ra, 0x8(sp)
        sw v0, 0xc(sp)
        jal Global.get_random_int_
        ori a0, r0, 0x64
        daddu t0, r0, v0
        lw v0, 0xc(sp)
        lbu t1, 0x1(v0)
        sltu t0, t0, t1
        beqz t0, random_sfx_restore_frame
        nop
        jal Global.get_random_int_
        lbu a0, 0x3(v0)
        sll t0, v0, 0x1
        lw v0, 0xc(sp)
        lw t1, 0x4(v0)
        addu t1, t1, t0
        lhu t7, 0x0(t1)
        lbu t0, 0x2(v0)
        ori t1, r0, 0x1
        beq t0, t1, random_sfx_call_voice_routine
        nop
        jal Global.native.play_fgm_
        or a0, r0, t7
        b random_sfx_restore_frame
        nop
    random_sfx_call_voice_routine:
        or a0, r0, s2
        jal Global.native_entry.fighter.play_voice_effect
        or a1, r0, t7
    random_sfx_restore_frame:
        lw ra, 0x8(sp)
        addiu sp, sp, 0x20
        jr ra
        ori t8, r0, 0x8
    L_voice_sfx: // existing native command entry
        addiu sp, sp, -0x20
        sw ra, 0x8(sp)
        sw v0, 0xc(sp)
        lw v0, 0xc(sp)
        lh t7, 0x2(v0)
        lh t0, 0x1ba(s2)
        lh t1, 0x1bc(s2)
        and t1, t1, t0
        beqz t1, voice_sfx_play_and_return
        nop
        lh t7, 0x6(v0)
    voice_sfx_play_and_return:
        or a0, r0, s2
        jal Global.native_entry.fighter.play_voice_effect
        or a1, r0, t7
        lw ra, 0x8(sp)
        addiu sp, sp, 0x20
        jr ra
        ori t8, r0, 0x8
    set_kinetic_: // existing native command entry
        lbu t0, 0x3(v0)
        bnez t0, set_kinetic_airborne_fields
        nop
        sb r0, 0x148(s2)
        sw r0, 0x14c(s2)
        b set_kinetic_return
        nop
    set_kinetic_airborne_fields:
        ori t0, r0, 0x1
        sb t0, 0x148(s2)
        sw t0, 0x14c(s2)
    set_kinetic_return:
        jr ra
        nop
    switch_direction_: // existing native command entry
        lw t0, 0x44(s2)
        addiu t1, r0, -0x2
        xor t0, t0, t1
        sw t0, 0x44(s2)
        jr ra
        nop
    hitbox_direction_: // existing native command entry
        j K76PrivateFighterHistory.private_hitbox_callback_gate
        nop
        lbu t1, 0xd(s2)
        sll t1, t1, 0x2
        addu t0, t0, t1
        lw t0, 0x0(t0)
        hitbox_direction_resume:
        lbu t1, 0x3(v0)
        lbu t2, 0x2(v0)
        sll t2, t2, 0x2
        addu t0, t0, t2
        sw t1, 0x0(t0)
        ori t8, r0, 0x4
        jr ra
        nop
    if pc() - command_fsm_and_state_helpers_ != 0x26C {
        error "command_fsm_and_state_helpers_ recovered size changed"
    }

    // Original hitbox direction and related per-fighter command application.
    apply_hitbox_direction_:
    apply_hitbox_direction_entry_: // existing native command entry
        addiu sp, sp, -0x70
        sw at, 0x4(sp)
        sw v0, 0x8(sp)
        sw v1, 0xc(sp)
        sw a0, 0x10(sp)
        sw a1, 0x14(sp)
        sw a2, 0x18(sp)
        sw a3, 0x1c(sp)
        sw t0, 0x20(sp)
        sw t1, 0x24(sp)
        sw t2, 0x28(sp)
        sw t3, 0x2c(sp)
        sw t4, 0x30(sp)
        sw t5, 0x34(sp)
        sw t6, 0x38(sp)
        sw t7, 0x3c(sp)
        sw t8, 0x40(sp)
        sw t9, 0x44(sp)
        sw s0, 0x48(sp)
        sw s1, 0x4c(sp)
        sw s2, 0x50(sp)
        sw s3, 0x54(sp)
        sw s4, 0x58(sp)
        sw s5, 0x5c(sp)
        sw s6, 0x60(sp)
        sw s7, 0x64(sp)
        sw s8, 0x68(sp)
        sw ra, 0x6c(sp)
        include "Unified/Gameplay/FalconRemix/Runtime/CommandContactObserver.asm"
        lw at, 0x4(sp)
        lw v0, 0x8(sp)
        lw v1, 0xc(sp)
        lw a0, 0x10(sp)
        lw a1, 0x14(sp)
        lw a2, 0x18(sp)
        lw a3, 0x1c(sp)
        lw t0, 0x20(sp)
        lw t1, 0x24(sp)
        lw t2, 0x28(sp)
        lw t3, 0x2c(sp)
        lw t4, 0x30(sp)
        lw t5, 0x34(sp)
        lw t6, 0x38(sp)
        lw t7, 0x3c(sp)
        lw t8, 0x40(sp)
        lw t9, 0x44(sp)
        lw s0, 0x48(sp)
        lw s1, 0x4c(sp)
        lw s2, 0x50(sp)
        lw s3, 0x54(sp)
        lw s4, 0x58(sp)
        lw s5, 0x5c(sp)
        lw s6, 0x60(sp)
        lw s7, 0x64(sp)
        lw s8, 0x68(sp)
        lw ra, 0x6c(sp)
        addiu sp, sp, 0x70
        lui at, (CommandCollisionState.port_record_table >> 16)
        ori at, at, (CommandCollisionState.port_record_table & 0xFFFF)
        lbu a0, 0xd(s1)
        sll a0, a0, 0x2
        addu at, at, a0
        j K76PrivateFighterHistory.private_hitbox_application_gate
        subu a0, s0, s1
        hitbox_compute_record_index:
        addiu a0, a0, -0x294
        ori t8, r0, 0xc4
        divu a0, t8
        mflo a0
        sll a0, a0, 0x2
        addu at, at, a0
        lw a0, 0x0(at)
        beqz a0, command_resume_native_action_load
        nop
        lw at, 0x44(s1)
        ori t8, r0, 0x2
        beql a0, t8, command_resume_native_action_load
        sw at, 0x7fc(s5)
        ori t8, r0, 0x1
        bne a0, t8, command_resume_native_action_load
        nop
        addiu t8, r0, -0x2
        xor at, at, t8
        sw at, 0x7fc(s5)
    command_resume_native_action_load:
        lw t8, 0x18(s2)
        addiu at, r0, -0x401
        j Global.native_entry.command.hitbox_action_load_resume
        nop
    collision_port_table:
        dw collision_port_1, collision_port_2, collision_port_3, collision_port_4
    collision_port_1:
        fill 16, 0
    collision_port_2:
        fill 16, 0
    collision_port_3:
        fill 16, 0
    collision_port_4:
        fill 16, 0
    translation_multiplier_: // existing native command entry
        lui t2, (K76RecoveredState.command_multiplier >> 16)
        ori t2, t2, (K76RecoveredState.command_multiplier & 0xFFFF)
        lbu t1, 0xd(s2)
        sll t1, t1, 0x2
        addu t2, t2, t1
        lhu t0, 0x2(v0)
        sll t0, t0, 0x10
        sw t0, 0x0(t2)
        ori t8, r0, 0x4
        jr ra
        nop
    if pc() - apply_hitbox_direction_ != 0x1E8 {
        error "apply_hitbox_direction_ recovered size changed"
    }

    OS.patch_start(0x63D2C, 0x800E852C)
        sw r0, 0x04E0(v0)
        sw r0, 0x0294(v0)
    OS.patch_end()
    OS.patch_start(0x5A9F0, 0x800DF1F0)
        j create_hitbox_and_texture_hooks_
        nop
    OS.patch_end()
    OS.patch_start(0x64E2C, 0x800E962C)
        j texture_form_fix_
        nop
    OS.patch_end()
    OS.patch_start(0x5FC6C, 0x800E446C)
        j apply_hitbox_direction_entry_
        nop
    OS.patch_end()
    OS.patch_start(0x63D18, 0x800E8518)
        j reset_fighter_collision_state_
        nop
    OS.patch_end()

    scope translation_multiplier_ {
        constant POISON_MULT(0x3fcc)
        constant SUPER_MULT(0x3f19)
        constant COMMAND_LENGTH(0x4)
        scope apply_ground_z_: {
            OS.patch_start(0x5442C, 0x800D8C2C)
            j       apply_ground_z_
            nop
            _return:
            OS.patch_end()

            // v0 = player struct
            addiu   sp, sp,-0x0020          // allocate stack space
            sw      t0, 0x0014(sp)          // ~
            sw      t1, 0x0018(sp)          // store t0, t1
            li      t0, K76RecoveredState.command_multiplier // t0 = multiplier_table
            lbu     t1, 0x000D(v0)          // t1 = player port
            sll     t1, t1, 0x2             // ~
            addu    t0, t0, t1              // t0 = multiplier_table + (port * 4)

            _load_multiplier:
            lwc1    f10, 0x0048(t6)         // f10 = bone size multiplier (original line 1)
            lwc1    f4, 0x0000(t0)          // f4 = translation multiplier
            mul.s   f10, f10, f4            // apply translation multiplier

			li      t0, K76RecoveredState.size_multiplier // t0 = size.multiplier_table
            lbu     t1, 0x000D(v0)          // t1 = port
            sll     t1, t1, 0x0002          // t1 = index = port * 4
            addu    t0, t0, t1              // t0 = &multiplier_table[index]
            lwc1    f16, 0x0000(t0)         // f16 = size multiplier (s)
            lui     t1, 0x3f80              // t1= 1
			mtc1    t1, f4					// move 1(fp) to f4 register
			c.eq.s	f4, f16					// if size multiplier is 1 (ie. normal)
			bc1t	_end					// then jump to end
			lui		t1, SUPER_MULT			// load giant size multiplier
			c.le.s	f16, f4					// if less than 1
			bc1t	_poison					// use poison multiplier
			mtc1    t1, f4					// move 0.6(fp) to f4 register

			beq		r0, r0, _end
			mul.s   f10, f4, f10            // apply super multiplier

			_poison:
			lui		t1, POISON_MULT			// load poison size multiplier
			mtc1    t1, f4					// move 1.8(fp) to f4 register
			mul.s   f10, f4, f10            // apply poison multiplier

			_end:
			lwc1    f4, 0x0024(v1)          // original line 2
            lw      t0, 0x0014(sp)          // ~
            lw      t1, 0x0018(sp)          // load t0, t1
            addiu   sp, sp, 0x0020          // deallocate stack space
            j       _return
            nop
        }

        scope apply_ground_x_: {
            OS.patch_start(0x54468, 0x800D8C68)
            j       apply_ground_x_
            nop
            _return:
            OS.patch_end()

            // v0 = player struct
            addiu   sp, sp,-0x0020          // allocate stack space
            sw      t0, 0x0014(sp)          // ~
            sw      t1, 0x0018(sp)          // store t0, t1
            li      t0, K76RecoveredState.command_multiplier // t0 = multiplier_table
            lbu     t1, 0x000D(v0)          // t1 = player port
            sll     t1, t1, 0x2             // ~
            addu    t0, t0, t1              // t0 = multiplier_table + (port * 4)

            _load_multiplier:
            lwc1    f18, 0x0040(t8)         // f18 = bone size multiplier (original line 1)
            lwc1    f16, 0x0000(t0)         // f16 = translation multiplier
            mul.s   f18, f18, f16           // apply translation multiplier

			li      t0, K76RecoveredState.size_multiplier // t0 = size.multiplier_table
            lbu     t1, 0x000D(v0)          // t1 = port
            sll     t1, t1, 0x0002          // t1 = index = port * 4
            addu    t0, t0, t1              // t0 = &multiplier_table[index]
            lwc1    f16, 0x0000(t0)         // f16 = size multiplier (s)
            lui     t1, 0x3f80              // t1= 1
			mtc1    t1, f4					// move 1(fp) to f4 register
			c.eq.s	f4, f16					// if size multiplier is 1 (ie. normal)
			bc1t	_end					// then jump to end
			lui		t1, SUPER_MULT			// load giant size multiplier
			c.le.s	f16, f4					// if less than 1
			bc1t	_poison					// use poison multiplier
			mtc1    t1, f4					// move 0.6(fp) to f4 register

			beq		r0, r0, _end
			mul.s   f18, f4, f18            // apply super multiplier

			_poison:
			lui		t1, POISON_MULT			// load poison size multiplier
			mtc1    t1, f4					// move 1.8(fp) to f4 register
			mul.s   f18, f4, f18            // apply poison multiplier

			_end:
			mul.s   f16, f6, f10            // original line 2
            lw      t0, 0x0014(sp)          // ~
            lw      t1, 0x0018(sp)          // load t0, t1
            addiu   sp, sp, 0x0020          // deallocate stack space
            j       _return
            nop
        }

        scope apply_air_z_: {
            OS.patch_start(0x54A94, 0x800D9294)
            j       apply_air_z_
            nop
            _return:
            OS.patch_end()

            // a0 = player struct
            addiu   sp, sp,-0x0020          // allocate stack space
            sw      t0, 0x0014(sp)          // ~
            sw      t1, 0x0018(sp)          // store t0, t1
            li      t0, K76RecoveredState.command_multiplier // t0 = multiplier_table
            lbu     t1, 0x000D(a0)          // t1 = player port
            sll     t1, t1, 0x2             // ~
            addu    t0, t0, t1              // t0 = multiplier_table + (port * 4)

            _load_multiplier:
            lwc1    f4, 0x0048(v1)          // f4 = bone size multiplier (original line 1)
            lwc1    f18, 0x0000(t0)         // f18 = translation multiplier
            mul.s   f4, f4, f18             // apply translation multiplier

			li      t0, K76RecoveredState.size_multiplier // t0 = size.multiplier_table
            lbu     t1, 0x000D(a0)          // t1 = port
            sll     t1, t1, 0x0002          // t1 = index = port * 4
            addu    t0, t0, t1              // t0 = &multiplier_table[index]
            lwc1    f6, 0x0000(t0)          // f6 = size multiplier (s)
            lui     t1, 0x3f80              // t1= 1
			mtc1    t1, f18					// move 1(fp) to f4 register
			c.eq.s	f18, f6					// if size multiplier is 1 (ie. normal)
			bc1t	_end					// then jump to end
			lui		t1, SUPER_MULT			// load giant size multiplier
			c.le.s	f6, f18					// if less than 1
			bc1t	_poison					// use poison multiplier
			mtc1    t1, f18					// move 0.6(fp) to f4 register

			beq		r0, r0, _end
			mul.s   f4, f4, f18             // apply super multiplier

			_poison:
			lui		t1, POISON_MULT			// load poison size multiplier
			mtc1    t1, f18					// move 1.8(fp) to f4 register
			mul.s   f4, f4, f18             // apply poison multiplier

			_end:
			mul.s   f18, f8, f16            // original line 2
            lw      t0, 0x0014(sp)          // ~
            lw      t1, 0x0018(sp)          // load t0, t1
            addiu   sp, sp, 0x0020          // deallocate stack space
            j       _return
            nop
        }

        scope apply_air_y_: {
            OS.patch_start(0x54AB0, 0x800D92B0)
            j       apply_air_y_
            nop
            _return:
            OS.patch_end()

            // a0 = player struct
            addiu   sp, sp,-0x0020          // allocate stack space
            sw      t0, 0x0014(sp)          // ~
            sw      t1, 0x0018(sp)          // store t0, t1
            li      t0, K76RecoveredState.command_multiplier // t0 = multiplier_table
            lbu     t1, 0x000D(a0)          // t1 = player port
            sll     t1, t1, 0x2             // ~
            addu    t0, t0, t1              // t0 = multiplier_table + (port * 4)

            _load_multiplier:
            lwc1    f18, 0x0044(v1)         // f18 = bone size multiplier (original line 1)
            lwc1    f16, 0x0000(t0)         // f16 = translation multiplier
            mul.s   f18, f18, f16           // apply translation multiplier


			li      t0, K76RecoveredState.size_multiplier // t0 = size.multiplier_table
            lbu     t1, 0x000D(a0)          // t1 = port
            sll     t1, t1, 0x0002          // t1 = index = port * 4
            addu    t0, t0, t1              // t0 = &multiplier_table[index]
            lwc1    f16, 0x0000(t0)         // f16 = size multiplier (s)
            lui     t1, 0x3f80              // t1= 1
			mtc1    t1, f4					// move 1(fp) to f4 register
			c.eq.s	f4, f16					// if size multiplier is 1 (ie. normal)
			bc1t	_end					// then jump to end
			lui		t1, SUPER_MULT			// load giant size multiplier
			c.le.s	f16, f4					// if less than 1
			bc1t	_poison					// use poison multiplier
			mtc1    t1, f4					// move 0.6(fp) to f4 register

			beq		r0, r0, _end
			mul.s   f18, f4, f18            // apply super multiplier

			_poison:
			lui		t1, POISON_MULT			// load poison size multiplier
			mtc1    t1, f4					// move 1.8(fp) to f4 register
			mul.s   f18, f4, f18            // apply poison multiplier

			_end:
			sub.s   f16, f10, f8            // original line 2
            lw      t0, 0x0014(sp)          // ~
            lw      t1, 0x0018(sp)          // load t0, t1
            addiu   sp, sp, 0x0020          // deallocate stack space
            j       _return
            nop
        }

        scope apply_air_x_: {
            OS.patch_start(0x54B64, 0x800D9364)
            j       apply_air_x_
            nop
            _return:
            OS.patch_end()

            // a0 = player struct
            addiu   sp, sp,-0x0020          // allocate stack space
            sw      t0, 0x0014(sp)          // ~
            sw      t1, 0x0018(sp)          // store t0, t1
            li      t0, K76RecoveredState.command_multiplier // t0 = multiplier_table
            lbu     t1, 0x000D(a0)          // t1 = player port
            sll     t1, t1, 0x2             // ~
            addu    t0, t0, t1              // t0 = multiplier_table + (port * 4)

            _load_multiplier:
            lwc1    f18, 0x0040(v1)         // f18 = bone size multiplier (original line 1)
            lwc1    f10, 0x0000(t0)         // f10 = translation multiplier
            mul.s   f18, f18, f10           // apply translation multiplier

			li      t0, K76RecoveredState.size_multiplier // t0 = size.multiplier_table
            lbu     t1, 0x000D(a0)          // t1 = port
            sll     t1, t1, 0x0002          // t1 = index = port * 4
            addu    t0, t0, t1              // t0 = &multiplier_table[index]
            lwc1    f16, 0x0000(t0)         // f16 = size multiplier (s)
            lui     t1, 0x3f80              // t1= 1
			mtc1    t1, f4					// move 1(fp) to f4 register
			c.eq.s	f4, f16					// if size multiplier is 1 (ie. normal)
			bc1t	_end					// then jump to end
			lui		t1, SUPER_MULT			// load giant size multiplier
			c.le.s	f16, f4					// if less than 1
			bc1t	_poison					// use poison multiplier
			mtc1    t1, f4					// move 0.6(fp) to f4 register

			beq		r0, r0, _end
			mul.s   f18, f4, f18            // apply super multiplier


			_poison:
			lui		t1, POISON_MULT			// load poison size multiplier
			mtc1    t1, f4					// move 1.8(fp) to f4 register
			mul.s   f18, f4, f18            // apply poison multiplier

			_end:
			cvt.s.w f10, f6                 // original line 2
            lw      t0, 0x0014(sp)          // ~
            lw      t1, 0x0018(sp)          // load t0, t1
            addiu   sp, sp, 0x0020          // deallocate stack space
            j       _return
            nop
        }

        multiplier_table:
        float32 1.0                         // p1 translation multiplier
        float32 1.0                         // p2 translation multiplier
        float32 1.0                         // p3 translation multiplier
        float32 1.0                         // p4 translation multiplier

    }

    // @ Description
    // Enables using the given FGM instead of the one specified by the hitbox command when the hitbox makes contact
    // Also supports playing the given FGM simultaneously with the one specified by the hitbox command
    // CCXYZZZZ
    // CC   = command byte
    // X    = (boolean) if not 0, then hitbox id is ignored and the fgm_id is used for all hitboxes
    // Y    = hitbox id (0-3 = hitbox 1-4)
    // ZZZZ = fgm_id, enable highest bit to play both sounds instead of override
    scope set_hitbox_fgm_: {
        constant COMMAND_LENGTH(0x4)
        li      t0, K76RecoveredState.hitbox_fgm_table
        lbu     t1, 0x000D(s2)              // t1 = player port
        sll     t1, t1, 0x2                 // ~
        addu    t0, t0, t1                  // a0 = hitbox_fgm_table + (port * 4))
        lw      t0, 0x0000(t0)              // t0 = px_hitbox_fgm
        lh      t1, 0x0002(v0)              // t1 = fgm_id
        lbu     t2, 0x0001(v0)              // t2 = hitbox flags
        srl     t3, t2, 0x4                 // t3 = X
        bnez    t3, _set_for_all            // if flagged to apply to all hitboxes, then do so
        nop                                 // otherwise figure out which hitbox to set it for (t2 = Y (hitbox id))
        sll     t2, t2, 0x1                 // ~
        addu    t0, t0, t2                  // t2 = hitbox_fgm
        sh      t1, 0x0000(t0)              // store fgm_id
        b       _end
        nop

        _set_for_all:
        sh      t1, 0x0000(t0)              // store fgm_id for hitbox 1
        sh      t1, 0x0002(t0)              // store fgm_id for hitbox 2
        sh      t1, 0x0004(t0)              // store fgm_id for hitbox 3
        sh      t1, 0x0006(t0)              // store fgm_id for hitbox 4

        _end:
        ori     t8, r0, COMMAND_LENGTH      // set command length
        jr      ra                          // return
        nop

        // @ Description
        // Overrides the FGM for a hitbox if the corresponding hitbox FGM parameter is set
        scope apply_fgm_: {
            OS.patch_start(0x5E4A8, 0x800E2CA8)
            j       apply_fgm_
            nop
            _apply_fgm_return:
            OS.patch_end()
            // s0 = hit player struct
            // a3 = attacking player struct
            // t7 = hitbox struct
            addiu   sp, sp,-0x0038          // allocate stack space
            j K76PrivateFighterHistory.private_hitbox_direction_gate
            nop
            lbu     t1, 0x000D(a3)          // t1 = player port
            sll     t1, t1, 0x2             // ~
            addu    t0, t0, t1              // t0 = hitbox_fgm_table + (port * 4)
            lw      t0, 0x0000(t0)          // t0 = px_hitbox_fgm

            _get_hitbox_id:
            subu    t1, t7, a3              // t1 = hitbox struct offset
            subiu   t1, t1, HITBOX_STRUCT_BASE// t1 = hitbox struct offset - HITBOX_STRUCT_BASE
            ori     t8, r0, HITBOX_STRUCT_SIZE// t8 = HITBOX_STRUCT_SIZE
            divu    t1, t8                  // ~
            mflo    t1                      // t1 = hitbox id
            // hitbox id = ((hitbox struct address - player struct address) - HITBOX_STRUCT_BASE) / HITBOX_STRUCT_SIZE

            _get_fgm_id:
            sll     t1, t1, 0x1             // ~
            addu    t0, t0, t1              // t0 = px_hitbox_fgm + (hitbox id * 2)
            lh      t1, 0x0000(t0)          // t1 = hitbox fgm_id
            sw      t1, 0x0028(sp)          // 0x0028(sp) = fgm_id
            addiu   t0, r0, -0x0001         // t0 = -1
            beq     t1, t0, _original       // skip if hitbox fgm_id = -1 (don't override)
            andi    t0, t1, 0x8000          // t0 = 0 if play both flag = FALSE, else t0 = 0x8000
            bnez    t0, _play_both          // play fgm_id alongside original if flag is enabled
            nop

            _override:
            jal     0x800C8654              // original line 1
            addu    a0, r0, t1              // a0 = new fgm_id
            j       _apply_fgm_return       // return
            addiu   sp, sp, 0x0038          // deallocate stack space

            _play_both:
            sw      a1, 0x002C(sp)          // 0x002C(sp)
            jal     0x800C8654              // original line 1
            lhu     a0, 0x8D00(a0)          // original line 2
            lw      a1, 0x002C(sp)          // restore a1
            lw      a0, 0x0028(sp)          // a0 = fgm_id (with flag)
            jal     0x800C8654              // play an additional sound
            andi    a0, a0, 0x7FFF          // a0 = new fgm_id
            j       _apply_fgm_return       // return
            addiu   sp, sp, 0x0038          // deallocate stack space

            _original:
            jal     0x800C8654              // original line 1
            lhu     a0, 0x8D00(a0)          // original line 2
            j       _apply_fgm_return       // return
            addiu   sp, sp, 0x0038          // deallocate stack space

            hitbox_fgm_table:
            dw p1_hitbox_fgm
            dw p2_hitbox_fgm
            dw p3_hitbox_fgm
            dw p4_hitbox_fgm

            p1_hitbox_fgm:
            dh 0xFFFF                       // hitbox 1
            dh 0xFFFF                       // hitbox 2
            dh 0xFFFF                       // hitbox 3
            dh 0xFFFF                       // hitbox 4
            p2_hitbox_fgm:
            dh 0xFFFF                       // hitbox 1
            dh 0xFFFF                       // hitbox 2
            dh 0xFFFF                       // hitbox 3
            dh 0xFFFF                       // hitbox 4
            p3_hitbox_fgm:
            dh 0xFFFF                       // hitbox 1
            dh 0xFFFF                       // hitbox 2
            dh 0xFFFF                       // hitbox 3
            dh 0xFFFF                       // hitbox 4
            p4_hitbox_fgm:
            dh 0xFFFF                       // hitbox 1
            dh 0xFFFF                       // hitbox 2
            dh 0xFFFF                       // hitbox 3
            dh 0xFFFF                       // hitbox 4
        }
    }

    // @ Description
    // sets the character's envcolor
    // CC000000
    // XXXXXXXX
    // XXXXXXXX = EnvColor
    scope set_env_color_: {
        constant COMMAND_LENGTH(0x8)
        li      t0, K76RecoveredState.env_moveset
        lbu     t1, 0x000D(s2)              // t1 = port
        sll     t1, t1, 0x0002              // t1 = offset to env color override value
        addu    t0, t0, t1                  // t0 = address of env color override value
        lw      t1, 0x0004(v0)              // t1 = new env color
        sw      t1, 0x0000(t0)              // update env color
        _end:
        jr      ra                          // return
        ori     t8, r0, COMMAND_LENGTH      // set command length
    }

    // @ Description
    // jumps command execution to a relative offset in the parent moveset file
    // CC00XXXX
    // XXXX = offset
    scope jump_to_moveset_file_: {
        constant COMMAND_LENGTH(0x0)
        lw      t0, 0x09C4(s2)              // t0 = character struct
        lw      t0, 0x002C(t0)              // t0 = character file 2(moveset) pointer
        lw      t0, 0x0000(t0)              // t0 = moveset file address
        lhu     t1, 0x0002(v0)              // t1 = offset
        addu    v0, t0, t1                  // command address = moveset file address + offset
        sw      v0, 0x0008(sp)              // store next command in stack
        _end:
        jr      ra                          // return
        ori     t8, r0, COMMAND_LENGTH      // set command length
    }

    // @ Description
    // Blank command with size 0x8
    // TODO: find something better than this
    scope skip_size_8_: {
        constant COMMAND_LENGTH(0x8)
        jr      ra                          // return
        ori     t8, r0, COMMAND_LENGTH      // set command length
    }

    command_table:
    dw      fsm_                            // 0xD0 SET FRAME SPEED MULTIPLIER
    dw      armour_                         // 0xD1 SET ARMOUR
    dw      hitbox_direction_               // 0xD2 OVERRIDE HITBOX DIRECTION
    dw      translation_multiplier_         // 0xD3 TOPJOINT TRANSLATION MULTIPLIER
    dw      y_velocity_                     // 0xD4 SET Y VELOCITY
    dw      fast_fall_                      // 0xD5 FAST FALL
    dw      play_sfx_random_                // 0xD6 RANDOM SFX
    dw      set_kinetic_                    // 0xD7 SET KINETIC STATE
    dw      set_hitbox_fgm_                 // 0xD8 SET HITBOX FGM
    dw      set_env_color_                  // 0xD9 SET ENV COLOR
    dw      switch_direction_               // 0xDA SWITCH DIRECTION
    dw      jump_to_moveset_file_           // 0xDB GO TO MOVESET FILE
    dw      L_voice_sfx                     // 0xDC
    dw      OS.NULL                         // 0xDD
    dw      OS.NULL                         // 0xDE
    dw      OS.NULL                         // 0xDF
    dw falcon_armor_command_ // K76 command E0 handler
    dw      OS.NULL                         // 0xE1
    dw      OS.NULL                         // 0xE2
    dw      OS.NULL                         // 0xE3
    dw      OS.NULL                         // 0xE4
    dw      OS.NULL                         // 0xE5
    dw      OS.NULL                         // 0xE6
    dw      OS.NULL                         // 0xE7
    dw      OS.NULL                         // 0xE8
    dw      OS.NULL                         // 0xE9
    dw      OS.NULL                         // 0xEA
    dw      OS.NULL                         // 0xEB
    dw      OS.NULL                         // 0xEC
    dw      OS.NULL                         // 0xED
    dw      OS.NULL                         // 0xEE
    dw      OS.NULL                         // 0xEF
    dw      OS.NULL                         // 0xF0
    dw      OS.NULL                         // 0xF1
    dw      OS.NULL                         // 0xF2
    dw      OS.NULL                         // 0xF3
    dw      OS.NULL                         // 0xF4
    dw      OS.NULL                         // 0xF5
    dw      OS.NULL                         // 0xF6
    dw      OS.NULL                         // 0xF7
    dw      OS.NULL                         // 0xF8
    dw      OS.NULL                         // 0xF9
    dw      OS.NULL                         // 0xFA
    dw      OS.NULL                         // 0xFB
    dw      OS.NULL                         // 0xFC
    dw      OS.NULL                         // 0xFD
    dw      OS.NULL                         // 0xFE
    dw      OS.NULL                         // 0xFF

    command_table_2:
    dw      fsm_                            // 0xD0 SET FRAME SPEED MULTIPLIER
    dw      armour_                         // 0xD1 SET ARMOUR
    dw      hitbox_direction_               // 0xD2 OVERRIDE HITBOX DIRECTION
    dw      translation_multiplier_         // 0xD3 TOPJOINT TRANSLATION MULTIPLIER
    dw      OS.NULL                         // 0xD4 SET Y VELOCITY (SKIPPED)
    dw      OS.NULL                         // 0xD5 FAST FALL (SKIPPED)
    dw      skip_size_8_                    // 0xD6 RANDOM SFX (SKIPPED)
    dw      set_kinetic_                    // 0xD7 SET KINETIC STATE
    dw      set_hitbox_fgm_                 // 0xD8 SET HITBOX FGM
    dw      skip_size_8_                    // 0xD9 SET ENV COLOR (SKIPPED)
    dw      OS.NULL                         // 0xDA SWITCH DIRECTION (SKIPPED)
    dw      jump_to_moveset_file_           // 0xDB GO TO MOVESET FILE
    dw      skip_size_8_                    // 0xDC
    dw      OS.NULL                         // 0xDD
    dw      OS.NULL                         // 0xDE
    dw      OS.NULL                         // 0xDF
    dw falcon_armor_command_ // K76 command E0 handler
    dw      OS.NULL                         // 0xE1
    dw      OS.NULL                         // 0xE2
    dw      OS.NULL                         // 0xE3
    dw      OS.NULL                         // 0xE4
    dw      OS.NULL                         // 0xE5
    dw      OS.NULL                         // 0xE6
    dw      OS.NULL                         // 0xE7
    dw      OS.NULL                         // 0xE8
    dw      OS.NULL                         // 0xE9
    dw      OS.NULL                         // 0xEA
    dw      OS.NULL                         // 0xEB
    dw      OS.NULL                         // 0xEC
    dw      OS.NULL                         // 0xED
    dw      OS.NULL                         // 0xEE
    dw      OS.NULL                         // 0xEF
    dw      OS.NULL                         // 0xF0
    dw      OS.NULL                         // 0xF1
    dw      OS.NULL                         // 0xF2
    dw      OS.NULL                         // 0xF3
    dw      OS.NULL                         // 0xF4
    dw      OS.NULL                         // 0xF5
    dw      OS.NULL                         // 0xF6
    dw      OS.NULL                         // 0xF7
    dw      OS.NULL                         // 0xF8
    dw      OS.NULL                         // 0xF9
    dw      OS.NULL                         // 0xFA
    dw      OS.NULL                         // 0xFB
    dw      OS.NULL                         // 0xFC
    dw      OS.NULL                         // 0xFD
    dw      OS.NULL                         // 0xFE
    dw      OS.NULL                         // 0xFF

    // write changes to rom
    // load_command_ hooks
    // TODO: understand these command threads better and implement something better than load_command_2_
    pushvar origin, base
    origin  0x5BB88
    base    0x800E0388
    jal     load_command_
    nop
    origin  0x5BD48
    base    0x800E0548
    jal     load_command_2_
    nop
    origin  0x5BF2C
    base    0x800E072C
    jal     load_command_2_
    nop
    // change_action_ hook
    origin  0x6272C
    base    0x800E6F2C
    j       change_action_
    nop
    _change_action_return:
    pullvar base, origin
}


// K76 command collision-state extension. Placement remains transitional.
scope CommandCollisionState {
    constant PORT_1(Command.collision_port_1)
    constant STRIDE(0x10)
}
