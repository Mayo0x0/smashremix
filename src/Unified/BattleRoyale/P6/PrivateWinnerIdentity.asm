// PrivateWinnerIdentity.asm
// Recovered from the retained exact R38 builder (2026-10-01).
// Replaces the old winner-character helper with a BR-aware resolver that
// preserves native P1-P4 identity and returns the private P5/P6 character
// when the exact Results survivor mask is 0x10 or 0x20.


scope PrivateWinnerIdentity {
    // All five Results winner-character lookups use this resolver.
    OS.patch_start(0x0015115C, 0x8015102C)
    jal private_winner_character_
    OS.patch_end()
    OS.patch_start(0x00151DA8, 0x80151C78)
    jal private_winner_character_
    OS.patch_end()
    OS.patch_start(0x00151DD4, 0x80151CA4)
    jal private_winner_character_
    OS.patch_end()
    OS.patch_start(0x00153514, 0x801533E4)
    jal private_winner_character_
    OS.patch_end()
    OS.patch_start(0x001578C4, 0x80157794)
    jal private_winner_character_
    OS.patch_end()

    // Verified zero/unreferenced R37 cave: 0x805AD6B0..0x805AD6FF.

    // Resident body emitted in the private-match sequence.
}
