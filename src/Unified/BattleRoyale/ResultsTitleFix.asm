// Battle Royale Results / No Contest title - CSS lettering at native Results position
// Frozen parent-owned source as of 2026-09-29. Future changes belong in src/Project/.
//
// The reconstructed parent already has the established "Battle Royale" CSS title
// payload at ROM 0x02E01000. Native VS Results / No Contest creates its own
// title SObj and normally shows "Free-for-all". This BR-only hook replaces
// that Results title image with the proven CSS "Battle Royale" image.
//
// IMPORTANT positioning detail:
// Native Results loads f4 = 32.0 before the hook, then later stores f4 to
// title SObj +0x58 as the native title X position. The image-swap helper calls
// malloc/ROM-copy routines, which are allowed to clobber caller-saved FPU
// registers. The first CSS-title attempt did not restore f4, so the title was
// drawn on the right side. This version explicitly restores f4 = 32.0 before
// returning. Native code then stores X=32.0 and Y=29.0 exactly as before.


scope BRResultsTitleFix {

    constant BR_FLAG(VersusModeState.br_mode_flag)
    constant MALLOC(0x80004980)
    constant ROM_COPY(0x80002CA0)
    constant TITLE_PAYLOAD_SIZE(0x0780)

    // Native Results header setup:
    //   801367C4  lui   at,0x4200       // 32.0
    //   801367C8  mtc1  at,f4           // native title X
    //   801367CC  lw    t6,0x0074(v0)  // title SObj
    //   801367D0  lui   at,0x41E8       // 29.0
    //   801367D4  mtc1  at,f6           // native title Y
    //   801367D8  swc1  f4,0x0058(t6)  // X = 32.0
    //   801367E4  swc1  f6,0x005C(t7)  // Y = 29.0
    //
    // Replace only the SObj load with a call. The original 0x41E8 load remains
    // in the JAL delay slot. The helper reloads t6 and restores BOTH the native
    // f4=32.0 X value and at=0x41E8 before returning.
    OS.patch_start(0x0015596C, 0x801367CC)
    jal     apply_battle_royale_title_
    lui     at, 0x41E8
    OS.patch_end()

    // Continue in project-owned free space immediately after RandomResultsFix.

    // Resident body emitted in the private-match sequence.
}
