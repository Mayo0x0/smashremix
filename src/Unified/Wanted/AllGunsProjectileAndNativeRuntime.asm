scope AllGunsProjectileCooldown {
spawn_gate:
  lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
  lw t1,AllGunsStatePage.wanted_selected(t0) // WANTED mode active
  beqz t1,_vanilla
  nop
  lw t1,AllGunsStatePage.all_guns_selected(t0) // All Guns variant active
  beqz t1,_vanilla
  nop
  lw t1,AllGunsStatePage.initialized(t0) // gameplay active
  beqz t1,_vanilla
  nop
  lw t1,AllGunsStatePage.first_winner_latched(t0) // not game-ended
  bnez t1,_vanilla
  nop
  lui t1,((Global.current_screen + 0x8000) >> 16)
  lbu t1,Global.current_screen & 0xFFFF(t1)
  addiu t2,r0,Global.screen.VS_BATTLE // WANTED scene id
  bne t1,t2,_vanilla
  nop
  lw t1,0x0084(a0) // fighter structure
  beqz t1,_vanilla
  nop
  lbu t2,Global.fighter.PORT(t1) // controller port
  sltiu t3,t2,4
  beqz t3,_vanilla
  nop
  lw t4,AllGunsStatePage.wanted_port(t0) // bounty port
  beq t2,t4,_vanilla
  nop
  lw t4,0x084C(t1) // held item GObj
  beqz t4,_vanilla
  nop
  lw t4,0x0084(t4) // item structure
  beqz t4,_vanilla
  nop
  lw t5,0x000C(t4) // item kind
  addiu t6,r0,0x35 // Golden Gun
  bne t5,t6,_vanilla
  nop
  sll t2,t2,2
  lui t0,(AllGunsGameplay.next_fire_frame_ >> 16)
  ori t0,t0,(AllGunsGameplay.next_fire_frame_ & 0xFFFF)
  addu t0,t0,t2 // per-port next-shot deadline
  lw t1,0(t0)
  lui t2,(Global.frame_counter >> 16)
  ori t2,t2,(Global.frame_counter & 0xFFFF)
  lw t3,0(t2) // current global frame
  sltu t4,t3,t1 // current_frame < deadline
  bnez t4,_suppress
  nop
  addiu t5,t3,300
  sw t5,0(t0) // rearm only on actual projectile creation
  j Global.native_entry.item.golden_gun_bullet_spawn // tailcall native bullet spawn
  nop
_suppress:
  jr ra
  addu v0,r0,r0 // suppress projectile, complete native fire action (exact validated encoding)
_vanilla:
  j Global.native_entry.item.golden_gun_bullet_spawn // native behavior on other modes, items, bounty
  nop
}

fill 0xFC, 0 // existing zero padding between named owners
scope AllGunsNative {
    register_css_refresh_:
        addiu sp,sp,-0x20
        sw ra,0x1C(sp)
        sw t6,0x18(sp)
        sw t1,0x14(sp)
        // Seed current sprite identity after successful native install.
        lui t0,(((WantedCSSRuntimeStorage.title_sobj) + 0x8000) >> 16)
        sw t6,WantedCSSRuntimeStorage.title_sobj & 0xFFFF(t0)
        sw t1,WantedCSSRuntimeStorage.title_gobj & 0xFFFF(t0)
        // K69: Recreating WANTED CSS after Results must NOT clear its
        // independent All Guns selection.  K68 cleared 0x805B530C here
        // *after* the title constructor had already selected the All Guns
        // bitmap, leaving the visible title and gameplay flag out of sync.
        // Selection changes only via the existing R-button toggle.
        lui t2,((VersusModeState.wanted_selected + 0x8000) >> 16)
        nop // was sw r0,0x530C(t2); preserve selected variant
        sw r0,WantedCSSRuntimeStorage.redraw_cache & 0xFFFF(t0) // CSS redraw cache only; not gameplay selection
        addiu a0,r0,0x03F9 // unique scene-only native GObj
        li a1,css_frame_refresh_
        addiu a2,r0,0x0001 // CSS update group, match callbacks use group 0xB
        jal Render.CREATE_OBJECT_
        lui a3,0x8000
        // Register the actual GObj returned by the native allocator.
        // Retired callbacks must not toggle R or DMA into a newer CSS title.
        lui t0,(((WantedCSSRuntimeStorage.update_object) + 0x8000) >> 16)
        sw v0,WantedCSSRuntimeStorage.update_object & 0xFFFF(t0)
        lw t1,0x14(sp)
        lw t6,0x18(sp)
        lw ra,0x1C(sp)
        jr ra
        addiu sp,sp,0x20
    fill 0x44, 0 // existing zero padding between recovered blocks
    css_frame_refresh_:
        addiu sp,sp,-0x30
        sw ra,0x2C(sp)
        sw a0,0x28(sp)
        // A previous CSS scene's callback can survive an edge: only the
        // exact most-recently registered GObj may touch the sprite or R flag.
        lui t0,(((WantedCSSRuntimeStorage.update_object) + 0x8000) >> 16)
        lw t1,WantedCSSRuntimeStorage.update_object & 0xFFFF(t0)
        nop
        beqz t1,_css_return
        nop
        bne a0,t1,_css_return
        nop
        // Only the WANTED CSS scene creates this native update object.
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.wanted_selected(t0)
        beqz t1,_css_return
        nop
        li t2,Global.current_screen
        lbu t2,0(t2)
        addiu t3,r0,0x10 // VS_CHARACTER_SELECT
        bne t2,t3,_css_return
        nop
        // Native P1 controller: pressed buttons at Joypad.struct + 2.
        // R toggles this WANTED title; FFA/Team remains untouched.
        li t0,Joypad.struct
        lhu t1,0x0002(t0)
        andi t1,t1,Joypad.R
        beqz t1,_check_draw
        nop
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.all_guns_selected(t0)
        xori t1,t1,1
        sw t1,AllGunsStatePage.all_guns_selected(t0)
    _check_draw:
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.all_guns_selected(t0)
        lui t0,(((WantedCSSRuntimeStorage.redraw_cache) + 0x8000) >> 16)
        lw t2,WantedCSSRuntimeStorage.redraw_cache & 0xFFFF(t0)
        beq t1,t2,_css_return
        nop
        lw t2,WantedCSSRuntimeStorage.title_sobj & 0xFFFF(t0)
        // The saved SObj must still be owned by the *current* CSS title GObj.
        // Mere pointer range checks do not reject reused/retired SObjs.
        lui t4,0x8014
        lw t4,0xBDB0(t4)
        beqz t4,_css_return
        nop
        // Even the title GObj must pass RDRAM/alignment validation
        // before dereferencing its +0x74 native SObj pointer.
        or a0,t4,r0
        jal valid_gobj_
        nop
        beqz v0,_css_return
        nop
        lw t5,0x0074(t4)
        nop
        bne t5,t2,_css_return
        nop
        or a0,t2,r0
        jal valid_gobj_
        nop
        beqz v0,_css_return
        nop
        lui t0,(((WantedCSSRuntimeStorage.title_sobj) + 0x8000) >> 16)
        lw t2,WantedCSSRuntimeStorage.title_sobj & 0xFFFF(t0)
        lw t3,0x0044(t2)
        lw t4,WantedCSSRuntimeStorage.title_gobj & 0xFFFF(t0)
        bne t3,t4,_css_return
        nop
        // Existing native IA4 bitmap pointer in RAM. Preserve the live
        // pointer at +0x738 by DMAing ONLY the 0x268 pixel payload.
        lui t5,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t5,AllGunsStatePage.all_guns_selected(t5)
        lui a0,(BattleRoyaleTitles.menu_title >> 16)
        // MIPS delay slot must NOT OR 0x4800 into the regular title path.
        beqz t5,_title_normal
        nop
        ori a0,a0,(BattleRoyaleTitles.all_guns_css & 0xFFFF)
        b _title_dma
        nop
    _title_normal:
        ori a0,a0,(BattleRoyaleTitles.bounty_rush_css & 0xFFFF)
    _title_dma:
        addiu a1,t4,-0x0730
        jal Global.dma_copy_
        addiu a2,r0,0x0268
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.all_guns_selected(t0)
        lui t0,(((WantedCSSRuntimeStorage.redraw_cache) + 0x8000) >> 16)
        sw t1,WantedCSSRuntimeStorage.redraw_cache & 0xFFFF(t0)
    _css_return:
        lw a0,0x28(sp)
        lw ra,0x2C(sp)
        jr ra
        addiu sp,sp,0x30
}

fill 0xEC, 0 // existing zero padding between named owners
scope AllGunsNative {
    valid_gobj_:
        or v0,r0,r0
        beqz a0,_invalid
        nop
        andi t0,a0,0x0003
        bnez t0,_invalid
        nop
        srl t0,a0,23
        addiu t0,t0,-0x100
        bnez t0,_invalid
        nop
        lui t0,0x807F
        sltu t0,a0,t0
        beqz t0,_invalid
        nop
        addiu v0,r0,1
    _invalid:
        jr ra
        nop
}

fill 0x2C, 0 // existing zero padding between named owners
scope AllGunsNative {
    wanted_css_title_:
        // Called solely from WantedNativeSubmenu._wanted_css.
        // Title ROM pointer in a0; return one of the two native IA4 assets.
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t0,AllGunsStatePage.all_guns_selected(t0) // WANTED-only independent title toggle
        beqz t0,_regular
        nop
        lui a0,(BattleRoyaleTitles.menu_title >> 16)
        jr ra
        ori a0,a0,(BattleRoyaleTitles.all_guns_css & 0xFFFF) // K49 All Guns CSS title asset
    _regular:
        lui a0,(BattleRoyaleTitles.menu_title >> 16)
        jr ra
        ori a0,a0,(BattleRoyaleTitles.bounty_rush_css & 0xFFFF) // restored WANTED title
}

fill 0x98, 0 // existing zero padding between named owners
scope AllGunsInterop {
    // Original entry was JAL to native match-start wrapper (0x80453B0C).
    // MIPS call-site delay slot remains the original NOP.
    match_begin_dispatch_:
        addiu sp,sp,-0x10
        sw t0,0x00(sp)
        sw t1,0x04(sp)
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.wanted_selected(t0)
        beqz t1,_native_match
        nop
        lw t1,AllGunsStatePage.all_guns_selected(t0)
        beqz t1,_native_match
        nop
        lw t1,AllGunsStatePage.initialized(t0)
        beqz t1,_native_match
        nop
        lui t0,((Global.current_screen + 0x8000) >> 16)
        lbu t1,Global.current_screen & 0xFFFF(t0)
        addiu t0,r0,0x16
        bne t1,t0,_native_match
        nop
        beqz v0,_native_match
        nop
        lw t1,0x04(sp)
        lw t0,0x00(sp)
        addiu sp,sp,0x10
        j AllGunsGameplay.match_begin_bridge_
        nop
    _native_match:
        lw t1,0x04(sp)
        lw t0,0x00(sp)
        addiu sp,sp,0x10
        j Item.match_begin_with_item_
        nop

    fill 0x28, 0 // existing zero padding between recovered blocks
    projectile_spawn_dispatch_:
        // The original native Golden Gun JAL's delay slot still computes A1.
        // In other modes, *nothing* from the K40 gate should execute.
        addiu sp,sp,-0x10
        sw t0,0x00(sp)
        sw t1,0x04(sp)
        lui t0,((VersusModeState.wanted_selected + 0x8000) >> 16)
        lw t1,AllGunsStatePage.wanted_selected(t0)
        beqz t1,_native_spawn
        nop
        lw t1,AllGunsStatePage.all_guns_selected(t0)
        beqz t1,_native_spawn
        nop
        lw t1,AllGunsStatePage.initialized(t0)
        beqz t1,_native_spawn
        nop
        lw t1,AllGunsStatePage.first_winner_latched(t0)
        bnez t1,_native_spawn
        nop
        lui t0,((Global.current_screen + 0x8000) >> 16)
        lbu t1,Global.current_screen & 0xFFFF(t0)
        addiu t0,r0,0x16
        bne t1,t0,_native_spawn
        nop
        beqz a0,_native_spawn
        nop
        lw t1,0x04(sp)
        lw t0,0x00(sp)
        addiu sp,sp,0x10
        j AllGunsProjectileCooldown.spawn_gate
        nop
    _native_spawn:
        lw t1,0x04(sp)
        lw t0,0x00(sp)
        addiu sp,sp,0x10
        j Global.native_entry.item.golden_gun_bullet_spawn
        nop

    fill 0x3C, 0 // existing zero padding between recovered blocks
    hunter_release_preserve_:
        // Returns the exact v0 guard result; original K49 item logic unchanged.
        addiu sp,sp,-0x30
        sw ra,0x2C(sp)
        sw t0,0x00(sp)
        sw t1,0x04(sp)
        sw t2,0x08(sp)
        sw t3,0x0C(sp)
        sw t4,0x10(sp)
        jal AllGunsGameplay.guard_hunter_gun_release_
        nop
        lw t4,0x10(sp)
        lw t3,0x0C(sp)
        lw t2,0x08(sp)
        lw t1,0x04(sp)
        lw t0,0x00(sp)
        lw ra,0x2C(sp)
        jr ra
        addiu sp,sp,0x30
}


fill 0x3A0, 0 // original zero padding before shared Size storage
