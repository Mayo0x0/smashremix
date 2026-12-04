scope BRResultsTitleFix {
    apply_battle_royale_title_:
    addiu   sp, sp, -0x20
    sw      ra, 0x001C(sp)
    sw      v0, 0x0018(sp)              // preserve Results title GObj

    lw      t6, 0x0074(v0)              // reproduce overwritten original line
    sw      t6, 0x0014(sp)              // preserve title SObj across calls

    jal     DraftKingNativeTitles.mode_is_br_or_dk_
    nop
    beqz    t0, _finish                 // non-BR: no visual change
    nop

    beqz    t6, _finish                 // defensive: no title SObj
    nop

    // Reuse the exact established Battle Royale CSS title payload.
    ori     a0, r0, TITLE_PAYLOAD_SIZE
    jal     MALLOC
    ori     a1, r0, 0x0010              // 16-byte alignment

    beqz    v0, _finish                 // defensive allocation guard
    nop

    sw      v0, 0x0010(sp)              // copied payload base
    jal     WantedNativeSubmenu.choose_css_title_rom_
    nop
    or      a1, v0, r0
    jal     ROM_COPY
    ori     a2, r0, TITLE_PAYLOAD_SIZE

    // Same payload fixups used by the established CSS helper at 0x805B1EAC.
    lw      t0, 0x0010(sp)              // payload base
    sw      t0, 0x0738(t0)              // self/base pointer fixup
    lw      t1, 0x0744(t0)
    lw      t6, 0x0014(sp)              // Results title SObj
    sw      t1, 0x0014(t6)
    addiu   t1, t0, 0x0730
    sw      t1, 0x0044(t6)

    _finish:
    lw      t6, 0x0014(sp)              // preserve original caller state
    lw      v0, 0x0018(sp)
    lw      ra, 0x001C(sp)

    // CRITICAL: malloc/ROM_COPY may clobber f4. Restore the native Results
    // title X value before the original swc1 at 0x801367D8 executes.
    lui     at, 0x4200                  // 32.0f
    mtc1    at, f4
    lui     at, 0x41E8                  // required by original 801367D4
    jr      ra
    addiu   sp, sp, 0x20

}
