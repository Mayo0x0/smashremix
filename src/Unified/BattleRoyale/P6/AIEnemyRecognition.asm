// BRP5P6AIEnemyRecognition.asm
// Promoted in R47 current parent; source change first prototyped in rejected-CRC R45.
//
// Purpose:
//   In Battle Royale, make the native CPU opponent scans treat every distinct
//   fighter object as an enemy even when P5/P6 inherited a backing fighter's
//   team byte during construction.
//
// Root cause proven in R44:
//   P5 constructor 0x805AF0B0 copies backing FTStruct+0x0C (team) and then
//   writes logical player index 4 at descriptor +0x15.
//   P6 constructor 0x805AD0B4 copies backing FTStruct+0x0C (team) and then
//   writes logical player index 5 at descriptor +0x15.
//   Therefore P1/P5 and P2/P6 can share team identity in BR even though they
//   are distinct free-for-all opponents.
//
// Native CPU routines with the same-team exclusion:
//   0x8013295C ftComputerCheckFindTarget
//       team branch at 0x801329F0
//   0x80132BC8 ftComputerCheckEvadeDistance
//       team branch at 0x80132C38
//   0x80132D18 ftComputerWaitGetTarget
//       team branch at 0x80132D50
//
// Contract:
//   BR flag == 0: reproduce native same-team skip exactly.
//   BR flag != 0: distinct fighter GObjs are enemies regardless of team byte.
//   The native self-object checks remain untouched, so a CPU never targets self.
//
// Isolation:
//   - No FTStruct team byte is rewritten.
//   - No native team/global tables are widened.
//   - Normal VS / Teams / Tag modes keep native behavior.
//   - Promoted current-parent source owns this exact R47 behavior.
////
// Helper placement:
//   0x805ADDA0..0x805ADDFF is the 0x60-byte zero tail of the explicitly
//   source-owned ResultsTitleFix block (0x805ADD00..0x805ADDFF), immediately
//   before P5 history begins at 0x805ADE00. R44 contains zeros across this exact
//   range. This is not an inferred ROM-zero/BSS cave.


scope BRP5P6AIEnemyRecognition {
    constant BR_FLAG_HI((VersusModeState.br_mode_flag + 0x8000) >> 16)
    constant BR_FLAG_LO(VersusModeState.br_mode_flag & 0xFFFF)

    // Replace ONLY the native branch-likely + its delay slot at each team gate.
    // The helper reproduces that delay-slot pointer advance on the non-BR ally
    // path, preserving original loop semantics exactly.

    // ftComputerCheckFindTarget:
    //   native: beql t7,t8,0x80132AF8 ; lw s2,0x4(s2)
    OS.patch_start(0x000AD430, 0x801329F0)
    jal     br_ai_enemy_gate_
    nop
    OS.patch_end()

    // ftComputerCheckEvadeDistance:
    //   native: beql t7,t8,0x80132CE0 ; lw s1,0x4(s1)
    OS.patch_start(0x000AD678, 0x80132C38)
    jal     br_ai_enemy_gate_
    nop
    OS.patch_end()

    // ftComputerWaitGetTarget:
    //   native: beql t7,t8,0x80132DE0 ; lw a1,0x4(a1)
    OS.patch_start(0x000AD790, 0x80132D50)
    jal     br_ai_enemy_gate_
    nop
    OS.patch_end()

    // Shared 24-instruction helper. Exactly fills 0x805ADDA0..0x805ADDFF.
    // Inputs inherited from all three native callsites:
    //   t7 = candidate fighter team
    //   t8 = CPU fighter team
    //   ra identifies which of the three team gates called us
    // Clobbers: at, v0. Both are dead/redefined immediately after these gates.

    // Resident body emitted in the private-match sequence.
}
