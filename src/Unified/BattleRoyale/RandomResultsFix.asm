// Battle Royale Random / Results fixes — promoted R4 current parent
// Frozen parent-owned source as of 2026-09-29. Future changes belong in src/Project/.
//
// Random contract:
// 1) P1-P4 reuse the current parent's proven BR R3 exact-identity validator
//    at 0x805B0758. That validator is context-aware: it checks live CSS panel
//    selections when ports are being opened/changed, and for '?' Random slots
//    it uses already-resolved Global.vs IDs for earlier ports. This preserves
//    uniqueness both while opening ports and during match-start Random resolve.
// 2) P1-P4 apply the current parent's *native R3 recent-Random history* only
//    after same-match uniqueness succeeds. This gives each native port its
//    existing six-pick bucket, including R3's hard immediate-repeat rejection
//    plus its older-pick probabilistic suppression.
// 3) P5 keeps the owner-proven full-roster/finalized-state duplicate exclusion
//    and gets a private fifth six-pick history bucket implementing the same R3
//    policy. P5 never borrows/pollutes P1's history.
// 4) Late-loaded P5 Remix fighters keep the resource-safe playable-file rebind:
//    ftManagerSetupFilesAllKind(kind), ftManagerSetupFilesPlayablesAll(), then
//    ftManagerAllocAnimHeapKind(kind).
// 5) BR Results Place numerals remain exact 0.70 scale (0x3F333333).
//
// Layout rule:
// - 0x805ADD00.. is owned by ResultsTitleFix and MUST NOT be crossed.
// - P1-P4 helper lives at 0x805ADB00.
// - P5 history lives at 0x805ADE00.
// - P5 selection helper lives at 0x805ADF00.
// This deliberately separates all three blocks so future growth cannot silently
// fall through into the Results title helper.


scope BRRandomResultsFix {

    constant RANDOM_PICKER(CharacterSelect.get_random_char_id_)
    constant NATIVE_R3_RECENT_LOOKUP(CharacterSelect._recent_randoms_lookup)
    constant PICKER_PORT(CharacterSelect._recent_randoms_lookup.placeholder_port)
    constant PARENT_BR_UNIQUE_CHECK(K76NativeRandom.br_native_unique_character_)
    constant GLOBAL_RANDOM_SAFE(Global.get_random_int_safe_)

    constant GLOBAL_VS_P1(0x800A4D28)
    constant GLOBAL_VS_STRIDE(0x74)
    constant MATCH_TYPE_OFF(0x02)
    constant MATCH_CHAR_OFF(0x03)

    constant FT_SETUP_ALL_KIND(0x800D786C)
    constant FT_SETUP_PLAYABLES_ALL(0x800D782C)
    constant FT_ALLOC_ANIM_HEAP_KIND(0x800D78B4)

    // Replace only the inherited BR Random wrapper entry. The current parent's
    // validator at 0x805B0758 remains byte-identical and authoritative.

    // P5 established entry. The helper itself is moved away from the Results
    // title block so adding history cannot overlap/fall through into 0x805ADD00.

    // Resident body emitted in the private-match sequence.
    // P5 dynamic resource setup: preserve the owner-proven repeat-match fix.

    // BR Results Place scale, native P1-P4 path.

    // BR Results Place scale, P5/fifth-row path.

    // -----------------------------------------------------------------------
    // P1-P4: exact uniqueness in BOTH panel-open and '?' resolve contexts,
    // followed by the current parent's exact R3 recent-history behavior.
    // -----------------------------------------------------------------------

    // -----------------------------------------------------------------------
    // P5 private R3-style six-pick history.
    // -----------------------------------------------------------------------
    // Exact current-parent R3 policy mirrored here:
    // - immediate previous pick: hard reject;
    // - otherwise insert into current ring slot;
    // - k older occurrences: accept with probability 1/(k+1);
    // - advance ring index only on acceptance.

    // Resident body emitted in the private-match sequence.
    // -----------------------------------------------------------------------
    // P5 full Remix roster + exact current-match exclusion + fifth history.
    // -----------------------------------------------------------------------

    // Resident body emitted in the private-match sequence.
}
