// Battle Royale AA-page ownership repair — promoted 2026-10-04 current-parent source.
//
// Root problem: inherited R26-R37 P6 work mixed mutable stockhead/resource
// state and executable helpers throughout 0x805AA000..0x805AA9EF. Owner
// hardware/PJ64 failures later hit executable victims at AA300, AA5A4 and
// AA810. This repair retires that entire span.
//
// Ownership model:
//   0x805B4000..0x805B4FFF = BR executable/read-only page
//   0x805B5000..0x805B5FFF = BR writable/static snapshot page
//   0x805BA000              = advanced custom expansion boundary (B6-B9 reserved)
//
// B4000-B5FFF was first validated with a non-zero two-page sentinel while
// the boundary was advanced to BA000. The exact source-built repair then
// passed repeat-match owner validation and live integrity checks with the old
// AA span remaining zero.


scope PrivateStockheadResults {
    constant P5_FIGHTER_STRUCT(K76PrivateMatchStorage.p5_fighter_struct)
    constant P6_FIGHTER_STRUCT(K76PrivateP6State.fighter)
    // -----------------------------------------------------------------
    // The native allocator now owns the boundary; historical reset writes retired.
    // -----------------------------------------------------------------




    // -----------------------------------------------------------------
    // Retarget all legitimate external entries into the retired AA block.
    // -----------------------------------------------------------------
    include "PrivateDashHook.asm"

    OS.patch_start(0x00154740, 0x80153940)
    jal     p6_results_scale_helper_and_constants
    OS.patch_end()

    OS.patch_start(0x0015474C, 0x8015394C)
    jal     br_results_helper_2
    OS.patch_end()

    OS.patch_start(0x00154A50, 0x80153C50)
    j       br_results_presentation_helper_3
    nop
    OS.patch_end()



    // -----------------------------------------------------------------
    // Retire the complete unsafe mixed-use AA allocation. No active code
    // or data should remain here after this project layer is applied.
    // -----------------------------------------------------------------

    // -----------------------------------------------------------------
    // p6_results_scale_helper_and_constants: relocated exact RC9 semantics at 0x805B4240.
    // Readable source form; exact promoted-release binary parity is enforced by the
    // deterministic build/hash gate.
    // -----------------------------------------------------------------
}
