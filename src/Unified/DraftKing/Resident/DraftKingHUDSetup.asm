scope DraftKingStockpileHUD {
    vs_setup_bridge_:
        addiu sp, sp, -0x20
        sw ra, 0x1C(sp)
    if {defined DK_NATIVE_ONLY} {
        jal Render.setup_
        nop
    } else {
        jal WantedBountyRushCore.scene_setup_bridge_ // original Render.setup_ invoked inside
        nop
    }

        // Fail closed unless Draft King is selected and BR is inactive.
        li t0, VersusModeState.draft_selected
        lw t1, 0(t0)
        beqz t1, _return
        nop
    if !{defined DK_NATIVE_ONLY} {
        li t0, VersusModeState.br_mode_flag // BR-active flag
        lw t1, 0(t0)
        bnez t1, _return
        nop
    }

        // Stage-select scene (0x15) arms exactly one new Draft King match.
        // Native status may still be 7 when the next VS scene is created.
        li t0, Global.current_screen
        lbu t1, 0(t0)
        addiu t2, r0, 0x15
        beq t1, t2, _arm_start
        nop
        addiu t2, r0, 0x16
        bne t1, t2, _return
        nop

        // Preserve Phase 2 during status 5..7 results teardown. Do not
        // confuse it with a fresh match from the stage-select scene.
        li t0, Global.vs.game_status
        lbu t1, 0(t0)
        sltiu t2, t1, 5
        bnez t2, _begin_match
        nop
        li t0, DKSafetyGateLive.match_start_armed
        lw t1, 0(t0)
        beqz t1, _return
        nop
    _begin_match:
        li t0, DKSafetyGateLive.match_start_armed
        sw r0, 0(t0)

        // Standard CSS stock picker is 0-based: value 0 means one stock.
        // Initialize the stockpile engine once per armed match; live KO
        // attribution and stock-loss interception are integrated below.
        li t0, Global.vs.stocks
        lbu a0, 0(t0)
        addiu a0, a0, 1
        jal DraftKingCore.begin_
        nop
        li t0,DKSafetyGateLive.roster_mask
        sw r0,0(t0)
        sw r0,4(t0)
        sw r0,8(t0)
        sw r0,0x0C(t0)
        sw r0,0x10(t0)
        beqz v0, _return
        nop

        // Do not create sprites here: native match setup may later flush
        // the HUD display group. The *actual native emblem constructor*
        // finishes in P6NativeSameEventStockheadPhase21; its tail calls
        // native_emblem_epilogue_ after P6's original builder.
        b _return
        nop
    _arm_start:
        li t0, DKSafetyGateLive.match_start_armed
        addiu t1, r0, 1
        sw t1, 0(t0)
    _return:
        lw ra, 0x1C(sp)
        jr ra
        addiu sp, sp, 0x20

    setup_hud_:
        // Render macros consume s1..s5, which are callee-saved. Preserve
        // them across setup to avoid corrupting the original scene caller.
        addiu sp, sp, -0x40
        sw ra, 0x3C(sp)
        sw s1, 0x38(sp)
        sw s2, 0x34(sp)
        sw s3, 0x30(sp)
        sw s4, 0x2C(sp)
        sw s5, 0x28(sp)
        // Use built-in SR series emblem, the same one as the native menu.
        Render.load_file(0x0014, sr_file_pointer)
        // Number uses engine live-string object (no texture regeneration).
        Render.load_font()

        // MIRROR THE NATIVE PLAYER SERIES-EMBLEM RENDER PATH:
        // Runtime Project64 trace of live native P1/P2 damage-emblem GObjs
        // (sIFCommonPlayerDamageInterface[port].damage_obj at +0x60):
        //   Native GObj group = 0x0B (0x800466F0 group table)
        //   Native display room = 0x17 (0x80046800 room table)
        //   Image position struct = damage GObj +0x74, X/Y +0x58/+0x5C
        // No custom display room. New Draft King objects become siblings
        // of the native HUD emblems in the same registered display layer.
        // Native P1/P2 damage emblems are at y=194; position SR higher.

        // 0x6C18 is the native Remix (SR) series-logo image footer.
        // Native series logo dimensions ~40px; 0.65 scale gives ~26px.
        Render.draw_texture_at_offset(0x17, 0x0B, sr_file_pointer, CharacterSelect.series_logo.offset.REMIX, Render.NOOP, 0x43060000, 0x43200000, 0xFFFFFFFF, 0x000000FF, 0x3F266666) // x134,y160: midpoint of native P2/P3 player HUD centers; Y unchanged

        // Center the live stockpile count inside the SR emblem, not alongside it.
        Render.draw_number(0x17, 0x0B, DraftKingCore.bucket_remaining, Render.update_live_string_, 0x43200000, 0x432B0000, 0x000000FF, 0x3F4CCCCD, Render.alignment.CENTER) // x160,y171 (shadow): left 2, down 2
        Render.draw_number(0x17, 0x0B, DraftKingCore.bucket_remaining, Render.update_live_string_, 0x431F0000, 0x432A0000, 0xFFFFFFFF, 0x3F4CCCCD, Render.alignment.CENTER) // x159,y170: left 2, down 2

        // K73: spawn an independent match-only logic GObj once. Replaces
        // two saved-register restores; helper restores s4, delay restores s5.
        jal DKSafetyGateLive.register_process_
        lw s5, 0x28(sp)
        lw s3, 0x30(sp)
        lw s2, 0x34(sp)
        lw s1, 0x38(sp)
        lw ra, 0x3C(sp)
        jr ra
        addiu sp, sp, 0x40
}
