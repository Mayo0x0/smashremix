scope AllGunsGameplay {
    constant COOLDOWN_FRAMES(300) // 5 seconds at N64 NTSC 60 FPS
    // Called only from original game-start native callback (JAL).
    // Any non-All-Guns entry tailcalls exact original without touching state.
    match_begin_bridge_:
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.wanted_selected(t0)      // wanted_selected
        beqz t1,_delegate
        nop
        lw t1,AllGunsStatePage.all_guns_selected(t0)      // All Guns CSS title toggle
        beqz t1,_delegate
        nop
        lw t1,AllGunsStatePage.initialized(t0)      // valid bounty selection initialized
        beqz t1,_delegate
        nop
        lui t0,((Global.current_screen + 0x8000) >> 16)
        lbu t1,Global.current_screen & 0xFFFF(t0)
        addiu t0,r0,0x16       // VS_BATTLE
        bne t1,t0,_delegate
        nop
        beqz v0,_delegate     // player fighter struct (native callback)
        nop
        lbu t1,Global.fighter.PORT(v0)     // native port
        sltiu t0,t1,4
        beqz t0,_delegate
        nop

        // Save every register touched before calling Item's original
        // match-begin wrapper. This wrapper is transparent outside AG.
        addiu sp,sp,-0x50
        sw ra,0x4C(sp)
        sw v0,0x48(sp)
        sw a0,0x44(sp)
        sw a1,0x40(sp)
        sw t0,0x3C(sp)
        sw t1,0x38(sp)
        sw t2,0x34(sp)
        sw t3,0x30(sp)
        sw t4,0x2C(sp)
        sw t5,0x28(sp)
        sw t6,0x24(sp)
        sw t7,0x20(sp)

        or t4,t1,r0           // port 0..3
        sll t5,t4,2
        li t6,Item.start_with_item // canonical retained Item.start_with_item (packed owner)
        addu t6,t6,t5
        lw t7,0(t6)           // preserve existing per-port start-item option
        sw t7,0x1C(sp)

        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.wanted_port(t0)      // selected bounty port 0..3
        beq t4,t1,_is_bounty
        nop
        addiu t7,r0,0x11      // Golden Gun is entry 0x11 in Item.start_with_table_
        sw t7,0(t6)
        // The INITIAL five seconds start with player-control/GO, not CSS.
        li t0,Global.frame_counter
        lw t1,0(t0)
        addiu t1,t1,COOLDOWN_FRAMES
        li t0,next_fire_frame_
        addu t0,t0,t5
        sw t1,0(t0)
        b _call_original
        nop
    _is_bounty:
        sw r0,0(t6)           // bounty has no Golden Gun
    _call_original:
        lw v0,0x48(sp)        // exact argument original routine expects
        jal Item.match_begin_with_item_ // canonical retained match-start item routine
        lw t6, 0x24(sp)
        lw t6,0x38(sp)
        sll t6,t6,2
        li t5,Item.start_with_item // canonical retained native item table
        addu t5,t5,t6
        lw t7,0x1C(sp)
        sw t7,0(t5)           // don't leak mode item setting into VS

        lw t6,0x24(sp)
        andi t7,t6,0xFFF0  // native match-begin routine's final T7 effect
        lw t5,0x28(sp)
        lw t4,0x2C(sp)
        lw t3,0x30(sp)
        lw t2,0x34(sp)
        lw t1,0x38(sp)
        lw t0,0x3C(sp)
        lw a1,0x40(sp)
        lw a0,0x44(sp)
        lw v0,0x48(sp)
        lw ra,0x4C(sp)
        jr ra
        addiu sp,sp,0x50
    _delegate:
        j Item.match_begin_with_item_ // native original callback, verified from ROM 0x8D9F4
        nop

    // Native called once on actual Ray/Golden Gun firing attempt.
    // Returns the native ammo check T7. Never modifies AI or cooldown state
    // for a non-Golden Gun / non-hunter / non-All-Guns shot.
    // Native T8 delay slot runs before entering this function.
    fill 0x130, 0 // existing zero padding between recovered blocks
    shot_gate_:
        lhu t7,0x033E(v0)     // displaced native ammo load
        addiu sp,sp,-0x20
        sw t0,0x00(sp)
        sw t1,0x04(sp)
        sw t2,0x08(sp)
        sw t3,0x0C(sp)
        sw t4,0x10(sp)
        sw t5,0x14(sp)
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.wanted_selected(t0)
        beqz t1,_exit_gate
        nop
        lw t1,AllGunsStatePage.all_guns_selected(t0)
        beqz t1,_exit_gate
        nop
        lw t1,AllGunsStatePage.initialized(t0)
        beqz t1,_exit_gate
        nop
        lw t1,AllGunsStatePage.first_winner_latched(t0)     // match already ended: fail closed
        bnez t1,_block
        nop
        lui t0,((Global.current_screen + 0x8000) >> 16)
        lbu t1,Global.current_screen & 0xFFFF(t0)
        addiu t0,r0,0x16
        bne t0,t1,_exit_gate
        nop
        lw t1,0x000C(v0)     // held item's native ID
        addiu t0,r0,Item.GoldenGun.id
        bne t0,t1,_exit_gate
        nop
        lbu t1,Global.fighter.PORT(s0)    // shooter port
        sltiu t0,t1,4
        beqz t0,_block
        nop
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t0,AllGunsStatePage.wanted_port(t0)     // bounty cannot shoot
        beq t0,t1,_block
        nop
        sll t1,t1,2
        li t0,next_fire_frame_
        addu t0,t0,t1
        lw t2,0(t0)
        nop
        nop
        li t3,Global.frame_counter
        lw t4,0(t3)
        sltu t5,t4,t2
        nop
        nop
        nop
        nop
        addiu t7,r0,2
        sh t7,0x033E(v0)     // two before native decrement: never empty/drop
        b _exit_gate
        nop
    _block:
        // A blocked trigger must NOT enter native empty-gun/drop handling.
        // Tail-branch to a separate native-safe parent return trampoline.
        j blocked_shot_return_
        nop
    _exit_gate:
        lw t5,0x14(sp)
        lw t4,0x10(sp)
        lw t3,0x0C(sp)
        lw t2,0x08(sp)
        lw t1,0x04(sp)
        lw t0,0x00(sp)
        jr ra
        addiu sp,sp,0x20

// Existing implementation emitted in sequential recovered resident source.
}
fill 0x14, 0 // existing zero padding before release guards
scope AllGunsGameplay {
    // @ Arguments: a0 = candidate item GObj. Preserve a0 and ra.
    // A positive hunter-release guard returns v0=0 without native drop;
    // otherwise replay the displaced prologue and resume at 0x80172AF4.
    guard_drop_entry_:
        addiu sp,sp,-0x20
        sw ra,0x1C(sp)
        sw a0,0x18(sp)
        jal AllGunsInterop.hunter_release_preserve_
        nop
        lw a0,0x18(sp)
        lw ra,0x1C(sp)
        addiu sp,sp,0x20
        beqz v0,_normal_drop
        nop
        // This is an item drop/knock-away, NOT a KO: keep item attached.
        jr ra
        or v0,r0,r0
    _normal_drop:
        addiu sp,sp,-0x30 // native function's original instruction 1
        sw ra,0x1C(sp)   // native function's original instruction 2
        j Global.native_entry.item.drop_native_resume
        nop

    fill 0x10, 0 // existing zero padding between recovered blocks
    // Same candidate and return contract as guard_drop_entry_;
    // native fallback resumes at 0x80172B80.
    guard_throw_entry_:
        addiu sp,sp,-0x20
        sw ra,0x1C(sp)
        sw a0,0x18(sp)
        jal AllGunsInterop.hunter_release_preserve_
        nop
        lw a0,0x18(sp)
        lw ra,0x1C(sp)
        addiu sp,sp,0x20
        beqz v0,_normal_throw
        nop
        // Abort voluntary weapon throw before the native release routine.
        jr ra
        or v0,r0,r0
    _normal_throw:
        addiu sp,sp,-0x30 // native function's original instruction 1
        sw ra,0x1C(sp)   // native function's original instruction 2
        j Global.native_entry.item.throw_native_resume
        nop

    // Input: a0 = GoldenGun candidate GObj. Return v0=1 only for an
    // alive All Guns hunter holding THIS GoldenGun object, otherwise zero.
    // t0-t7 are scratch, no change to caller-owned a0/a1/a2/a3 or saved regs.
    OS.align(32) // preserve verified original alignment
    guard_hunter_gun_release_:
        or v0,r0,r0
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.wanted_selected(t0)     // Wanted selected
        beqz t1, AllGunsGameplay.release_guard_return_
        nop
        lw t1,AllGunsStatePage.all_guns_selected(t0)     // All Guns selected
        beqz t1, AllGunsGameplay.release_guard_return_
        nop
        lw t1,AllGunsStatePage.initialized(t0)     // valid bounty match initialized
        beqz t1, AllGunsGameplay.release_guard_return_
        nop
        lw t1,AllGunsStatePage.first_winner_latched(t0)     // finished match -> native cleanup
        bnez t1, AllGunsGameplay.release_guard_return_
        nop
        lui t2,0x800A
        lbu t3,0x4AD0(t2)
        addiu t4,r0,0x16    // versus match scene
        bne t3, t4, AllGunsGameplay.release_guard_return_
        nop
        beqz a0, AllGunsGameplay.release_guard_return_
        nop
        lw t2,Global.gobj.DATA(a0)    // item struct
        beqz t2, AllGunsGameplay.release_guard_return_
        nop
        lw t3,0x000C(t2)    // native item ID
        addiu t4,r0,Item.GoldenGun.id
        bne t3, t4, AllGunsGameplay.release_guard_return_
        nop
        lw t2,0x0008(t2)    // owner fighter GObj
        beqz t2, AllGunsGameplay.release_guard_return_
        nop
        j validate_release_owner_
        nop
        validated_release_owner_:
        beqz t2, AllGunsGameplay.release_guard_return_
        nop
        lw t3, 0x84c(t2)
        bne t3, a0, AllGunsGameplay.release_guard_return_
        nop
        lbu t3, 0xd(t2)
        sltiu t4, t3, 0x4
        beqz t4, AllGunsGameplay.release_guard_return_
        nop
        lw t4, AllGunsStatePage.wanted_port(t0)
        beq t3, t4, AllGunsGameplay.release_guard_return_
        nop
        lw t3, 0x24(t2)
        sltiu t4, t3, 0x5
        bnez t4, AllGunsGameplay.release_guard_return_
        nop
    _guard_exit:
        addiu v0, r0, 0x1
        release_guard_return_:
        jr ra
}

fill 0x14, 0 // existing zero padding between named owners
scope AllGunsGameplay {
    // @ Hook context: s7 = attacker fighter, a3 = collision record.
    // Preserve v0/v1/t0-t2. Only a validated non-bounty hunter in All Guns
    // takes the native collision-skip branch. Other paths replay lbu t7,2(a3).
    guard_direct_collision_:
        addiu sp,sp,-0x20
        sw v0,0x00(sp)
        sw v1,0x04(sp)
        sw t0,0x08(sp)
        sw t1,0x0C(sp)
        sw t2,0x10(sp)
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.wanted_selected(t0)
        beqz t1, AllGunsGameplay.direct_collision_native_
        nop
        lw t1,AllGunsStatePage.all_guns_selected(t0)
        beqz t1, AllGunsGameplay.direct_collision_native_
        nop
        lw t1,AllGunsStatePage.initialized(t0)
        beqz t1, AllGunsGameplay.direct_collision_native_
        nop
        lw t1,AllGunsStatePage.first_winner_latched(t0)
        bnez t1, AllGunsGameplay.direct_collision_native_
        nop
        lui t1,((Global.current_screen + 0x8000) >> 16)
        lbu t1,Global.current_screen & 0xFFFF(t1)
        addiu t2,r0,Global.screen.VS_BATTLE
        bne t1, t2, AllGunsGameplay.direct_collision_native_
        nop
        beqz s7, AllGunsGameplay.direct_collision_native_
        nop
        j validate_direct_attacker_
        nop
        validated_direct_attacker_:
        beqz t2, AllGunsGameplay.direct_collision_native_
        nop
        lbu t1, 0xd(s7)
        sltiu t2, t1, 0x4
        beqz t2, AllGunsGameplay.direct_collision_native_
        // All Guns hunter: no direct fighter hitboxes/grabs/capture.
        nop
        lw t2, AllGunsStatePage.wanted_port(t0)
        beq t1, t2, AllGunsGameplay.direct_collision_native_
        nop
        lw t2, 0x10(sp)
        lw t1, 0xc(sp)
        lw t0, 0x8(sp)
        lw v1, 0x4(sp)
    _direct_continue:
        lw v0, 0x0(sp)
        addiu sp, sp, 0x20
        j Global.native_entry.fighter.direct_collision_resume
        nop
        direct_collision_native_:
        lw t2, 0x10(sp)
        lw t1, 0xc(sp)
        lw t0, 0x8(sp)
        lw v1, 0x4(sp)
        lw v0, 0x0(sp)
        lbu t7, 0x2(a3)
        jr ra
        addiu sp, sp, 0x20
}

fill 0xC, 0 // existing zero padding between named owners
scope AllGunsGameplay {
    guard_projectile_collision_:
        // Recreate the native BEQL T9,T1 at 0x800E4F34, which our JAL
        // necessarily displaced.  The prior All Guns implementation did
        // not replay this branch; consequently OWN projectile collisions
        // could fall through in EVERY mode, including normal Young Link.
        // Native branch-likely semantics:
        //   equal: execute LW T9,0xB4(SP), jump to 0x800E55A0;
        //   unequal: SKIP that LW and continue at 0x800E4F3C.
        nop                   // R4300i load-use safety after JAL delay LW T1
        beq t9, t1, AllGunsGameplay.native_owner_skip_
        nop
        addiu sp,sp,-0x20
        sw v0,0x00(sp)
        sw v1,0x04(sp)
        sw t0,0x08(sp)
        sw t2,0x0C(sp)
        sw t3,0x10(sp)
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t2,AllGunsStatePage.wanted_selected(t0)
        beqz t2, AllGunsGameplay.projectile_collision_native_
        nop
        lw t2,AllGunsStatePage.all_guns_selected(t0)
        beqz t2, AllGunsGameplay.projectile_collision_native_
        nop
        lw t2,AllGunsStatePage.initialized(t0)
        beqz t2, AllGunsGameplay.projectile_collision_native_
        nop
        lw t2,AllGunsStatePage.first_winner_latched(t0)
        bnez t2, AllGunsGameplay.projectile_collision_native_
        nop
        lui t2,((Global.current_screen + 0x8000) >> 16)
        lbu t2,Global.current_screen & 0xFFFF(t2)
        addiu t3,r0,Global.screen.VS_BATTLE
        bne t2, t3, AllGunsGameplay.projectile_collision_native_
        nop
        beqz s8, AllGunsGameplay.projectile_collision_native_
        nop
        lw t2,0x000C(s8) // projectile ID
        addiu t3,r0,0x26 // GOLDENGUN_BULLET native ID from Projectile.asm
        beq t2, t3, AllGunsGameplay.projectile_collision_native_
        nop
        j validate_projectile_owner_
        or t2, t1, r0
        validated_projectile_owner_:
        beqz t2, AllGunsGameplay.projectile_collision_native_
        nop
        lbu t3, 0xd(t2)
        sltiu t2, t3, 0x4
        beqz t2, AllGunsGameplay.projectile_collision_native_
        nop
        lw t2, AllGunsStatePage.wanted_port(t0)
        beq t3, t2, AllGunsGameplay.projectile_collision_native_
        nop
        lw t3, 0x10(sp)
        // Reject this projectile-to-fighter collision, not its animation.
        lw t2, 0xc(sp)
        lw t0, 0x8(sp)
        lw v1, 0x4(sp)
        lw v0, 0x0(sp)
        addiu sp, sp, 0x20
        j Global.native_entry.fighter.projectile_owner_validation_resume
        nop
        projectile_collision_native_:
        lw t3, 0x10(sp)
    _projectile_continue:
        lw t2, 0xc(sp)
        lw t0, 0x8(sp)
        lw v1, 0x4(sp)
        lw v0, 0x0(sp)
        addiu sp, sp, 0x20
        // Do NOT return to JAL+8 (0x800E4F38).  That is the native
        // branch-likely delay slot and must be skipped when T9 != T1.
        j Global.native_entry.fighter.projectile_collision_fallthrough
        nop
        native_owner_skip_:
        j Global.native_entry.fighter.projectile_owner_skip_resume
    _native_owner_skip:
        // This path reproduces the original taken branch and its delay
        // slot using the ORIGINAL parent stack pointer (our frame was
        // never entered on this path).
        lw t9, 0xb4(sp)
        nop
}

fill 0x4, 0 // existing zero padding between named owners
scope AllGunsGameplay {
    next_fire_frame_:
        dw 0,0,0,0           // per port, initialized at GO
}

fill 0x20, 0 // original gap before WANTED CSS cache
scope WantedCSSRuntimeStorage {
    title_gobj:; dw 0
    title_sobj:; dw 0
    redraw_cache:; dw 0
    update_object:; dw 0
}
fill 0xC0, 0 // remaining original zero reservation
