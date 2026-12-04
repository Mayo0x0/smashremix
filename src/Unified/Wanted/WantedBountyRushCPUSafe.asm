// WANTED CPU gameplay-only AI, four native slots P1..P4.
// IMPORTANT: separate owned-code layout from the rejected 6A00 build,
// which overwrote P6 code.  These two gaps are source-static vacant in V4:
// 805B6E98..6FFF, immediately after last P6/Phase57 word 805B6E94;
// 805B8EAC..8FFF, immediately after Phase57/B9 relocations 805B8EA8.
// Neither the B7 page at 7000 nor B9 table at 9000 is touched.
// Runtime lifetime still requires QA before owner approval / release.
// Original native ftComputerUpdateInputs epilogue starts at 8013A894,
// delay LW RA,0x001C(SP); 8013A898 LW S0,0x0018(SP).
pushvar origin,base
origin 0x000B52D4
base 0x8013A894
j WantedBountyRushCPUSafe.after_native_
lw ra,0x001C(sp)
pullvar base,origin

// Native target discovery and waiting gates: preserve the native displaced
// loads in the final hook delay slots. Only one writer per patch site.
// K10: also gate the earlier ftComputerCheckFindTarget candidate scan.
// This is the actual native combat-target acquisition route, not just wait.
// Native displaced LW T9,0x24(S0) remains in our J delay slot.
// Same-team and BR-aware checks at 0x801329F0 are untouched.
pushvar origin,base
origin 0x000AD438
base 0x801329F8
j WantedBountyRushCPUSafe.filter_find_target_
lw t9,0x0024(s0)
pullvar base,origin

pushvar origin,base
origin 0x000AD798
base 0x80132D58
j WantedBountyRushCPUSafe.filter_wait_target_
lw t9,0x0024(v1)
pullvar base,origin


// K26 cleanup (2026-11-16): K9 escape_and_defend_ was obsolete. It
// previously had the SAME origin/base as K26.plan_ (0x805B8EAC),
// producing two source writers and leaving 0x805B8FDC..8FFB as
// unreachable, superseded instructions. K26 now is the sole owner of
// its planner entry and the epilogue calls K26.plan_ directly.
// No replacement writer/fill is needed: this is a clean one-pass ROM.
// The 0x805B8FDC..8FFF tail must be all zero in the output; the
// release checker enforces this. The other 805B8B20 helper is retained.

// K21: KO-event state, not a guessed battle-entry stock byte, drives the
// post-bounty-elimination AI handoff. KO bridge latches -2 in 805B58E4 on
// final bounty loss without a credited winner. The winner-latch word at
// 805B58E0 remains 0, so normal last-survivor scoring is unchanged.
// This area is a single source-bounded 0x805B8B20..0x805B8C03 allocation.

// K71: retain an 8-byte branch island in the vacated B9 pre-table code gap.
// hunter_refresh_after_bounty_sd_ at 805B8B54 cannot encode a 16-bit
// relative branch directly to the relocated legacy choose_target_ routine.
// The branch island only performs a J; no gameplay logic changes.

// K76 minimal reversal: K72 isolation gates removed entirely. The
// original K28 hunter-target planner and candidate filter now serve both
// regular WANTED and All Guns with identical bounty-and-blocker behavior.
// No CPU decision rules, K26/K28/K38 code or native input hooks changed.
