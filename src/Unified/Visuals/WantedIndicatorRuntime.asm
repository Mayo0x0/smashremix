scope WantedIndicatorK17 {
  // K17G: WANTED mode is active before tag construction, but the random
  // bounty is assigned later. Native arrow-only assets are safely created
  // at normal image-init time for WANTED competitors. This intentionally
  // suppresses CP/1P for *all* players in WANTED, not other modes.
  tag_image_:
    li t5,VersusModeState.wanted_selected
    lw t5,0(t5)
    beqz t5,_image_native
    nop
    li t5,VersusModeState.br_mode_flag
    lw t5,0(t5)
    bnez t5,_image_native
    nop
    addiu t5,r0,0x1158            // native arrow-only asset
    jr ra
    nop
  _image_native:
    j PlayerTag.use_custom_tag_image_
    nop

  // Native tag constructor consumes t5=string pointer before its prolog.
  // Color the actual image structure first, so the existing two-layer
  // outlined string renderer copies orange into the WANTED foreground.
  tag_text_:
    li t5,VersusModeState.wanted_selected
    lw t5,0(t5)
    beqz t5,_text_native
    nop
    li t5,VersusModeState.br_mode_flag
    lw t5,0(t5)
    bnez t5,_text_native
    nop
    li t5,WantedBountyRushCore.initialized
    lw t5,0(t5)
    beqz t5,_text_native
    nop
    li t5,WantedBountyRushCore.wanted_port
    lw t5,0(t5)
    bne t5,s2,_text_native
    nop
    li t0,0xFFBD4DFF               // orange for actual WANTED glyphs
    sw t0,0x0028(v0)               // native color inherited by text/arrow
    li t5,wanted_text
    j PlayerTag.create_custom_tag_.player_tag_save_render_registers                  // original function after loading string
    nop
  _text_native:
    j PlayerTag.create_custom_tag_                  // unchanged original custom-tag prolog
    nop

  // Original 'always display custom label' sets at=t5 for the named
  // player. Keep the exact original per-port code in other modes.
  tag_always_:
    li at,VersusModeState.wanted_selected
    lw at,0(at)
    beqz at,_always_native
    nop
    li at,VersusModeState.br_mode_flag
    lw at,0(at)
    bnez at,_always_native
    nop
    li at,WantedBountyRushCore.initialized
    lw at,0(at)
    beqz at,_always_native
    nop
    li at,WantedBountyRushCore.wanted_port
    lw at,0(at)
    bne at,v0,_always_native
    nop
    or at,t5,r0
    jr ra
    nop
  _always_native:
    j PlayerTag.always_display_custom_tag_
    nop

  // In-place color of the already existing indicator image. This is
  // a label tint, NOT the future full-body aura or flame emitter.
  tag_color_:
    lw t0,0x0004(v0)               // native indicator GObj owner
    beqz t0,_color_native
    nop
    lw t0,0x0084(t0)               // native owner port
    li t1,WantedBountyRushCore.wanted_port
    lw t1,0(t1)
    bne t0,t1,_color_native
    nop
    li t0,VersusModeState.wanted_selected
    lw t0,0(t0)
    beqz t0,_color_native
    nop
    li t0,VersusModeState.br_mode_flag
    lw t0,0(t0)
    bnez t0,_color_native
    nop
    li t0,WantedBountyRushCore.initialized
    lw t0,0(t0)
    beqz t0,_color_native
    nop
    li t1,0xFFBD4DFF               // same orange as WANTED text
    sw t1,0x0028(v0)               // native image RGBA
    // Stockheads initialize the randomly selected bounty only after the
    // ordinary player-tag constructors have already executed. Attach the
    // WANTED string at the first *render* after selection, not just at setup.
    // The native PlayerTag string builder is used only once per object.
    lw t1,0x0008(v0)               // existing attached text?
    bnez t1,_color_native
    nop
    // The indicator already has world/screen coordinates when this per-frame
    // hook runs. The native string builder uses those coordinates as the
    // initial glyph positions, then records them as offsets in +0x48/+0x4C.
    // If used directly here, the renderer ADDS the moving indicator position
    // a second time and draws WANTED entirely off-screen. Set the anchor
    // temporarily to (0,0) while constructing native glyph offsets.
    // Restore its real per-frame position before the original renderer runs.
    addiu sp,sp,-0x40
    sw ra,0x2C(sp)
    sw v0,0x28(sp)
    sw s1,0x24(sp)
    sw s2,0x20(sp)
    lw t0,0x0058(v0)
    sw t0,0x0030(sp)               // preserve native X anchor
    lw t0,0x005C(v0)
    sw t0,0x0034(sp)               // preserve native Y anchor
    sw r0,0x0058(v0)
    sw r0,0x005C(v0)
    lw s1,0x0004(v0)               // native indicator GObj
    lw s2,0x0084(s1)               // actual zero-based owner port
    li t5,wanted_text
    jal PlayerTag.create_custom_tag_.player_tag_save_render_registers                 // native custom label constructor prolog
    nop
    lw v0,0x28(sp)
    lw t0,0x0030(sp)
    sw t0,0x0058(v0)
    lw t0,0x0034(sp)
    sw t0,0x005C(v0)
    lw s2,0x20(sp)
    lw s1,0x24(sp)
    lw ra,0x2C(sp)
    addiu sp,sp,0x40
  _color_native:
    j PlayerTag.position_custom_tag_                  // unchanged original position/tag renderer
    nop

  wanted_text:; String.insert("WANTED")
}
