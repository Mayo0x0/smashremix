// Draft King / Bounty Rush — unified source (one assembler include)
// Includes the previously verified DK menu, state engine, HUD, live KO hooks,
// stock initialization bridge, safety gate, and Tag Tug-style timeout scoring.
// All prior K40 behavior is retained except the address-only relocation of
// three Bounty Rush menu helpers away from known runtime-overwritten B9 RAM.
//
// AA and A9 are OFF LIMITS; this module preserves their existing bytes.
// B9 file table 0x805B9000..0x805BA7FF is reserved and must not be written.
// K71 heap floor restored to 0x805BA800; the former 0x805BA800..0x805BABFF
// WANTED AI reservation is no longer executable and is reusable heap.
// The 0x805B9000..0x805BA7FF table remains protected.
// The relocated bridge is 0x805B3650..0x805B36C3 in B9.
// Do not put new code into a region without both static ownership and
// match-runtime verification.


// ========================================================================
// FINALIZED SUBSYSTEM: VersusModeState.asm
// ========================================================================

// Draft King — Phase 1, MENU ROUTING ONLY. No game-rule code is installed.
// Parent: R25 Phase57 unified B9 2.4.0 SHA 056e64377c8e...
// Trace authority: ROM 805B1B1C..805B1B7B (six Remix Modes rows),
// 805B1B7C (page table selector), 805B1CA8 (click mode flag setter),
// 805B1D94..805B1EAB (Battle Royale generic-text constructor),
// 804FA9D0..804FA9EF (Tug of War/Tag Tug subpage).
// Dedicated new code/data: 805B5300..805B5737, previously zero ROM,
// below the 805B9000..805BA7FF protected file table; K71 restores
// the B9 heap floor to the original 805BA800 boundary.
// Dedicated new graphic: ROM 02E02000..02E0277F; existing 02E00000
// template preserves the exact menu texture header and N64 IA4 odd-row swap.

pushvar origin, base
// All other top-level mode options, Tug of War/Tag Tug, and P5/P6/BR engine
// remain byte-for-byte untouched. The existing Battle Royale row becomes a
// subpage link (same 09,00,02,00 sequence as Tug of War's parent entry).

// Page-table dispatch: a jump only for new BR subpage. For every original
// screen/state, run the two overwritten original instructions and rejoin the
// exact untouched original page selector at 805B1B84.
// Native three-row page selector is owned by WantedNativeSubmenu.asm
// (hook is declared there)

// The existing click wrapper is reached by a JAL at 80133D18. Preserve
// its exact preexisting state semantics while redirecting BR-active identity
// from main-row pointer to submenu BR-row pointer.
// Native three-row mode selector is owned by WantedNativeSubmenu.asm
// (hook is declared there)

// Existing implementation emitted in sequential recovered resident source.

// Independent menu-label asset; no changes to native CSS/Results titles.


// Shared menu routing and row constructors live in WantedNativeSubmenu.asm.

// ========================================================================
// FINALIZED SUBSYSTEM: DraftKingCore.asm
// ========================================================================

// Draft King resident state and repacked active core. Existing ABI retained
// for begin_ and credited_ko_; tick_ integrates the sole live safety callback.
// Unreferenced reset_, elimination_death_, standalone safe_callback_ and old
// HUD update wrapper are retired. Core data at 805B5800..583F is unchanged.
// Phase values: 0 disabled, 1 stockpile, 2 safety gate, 3 elimination.
// No headroom, AA/A9/B9 table, Size or Tag Tug runtime allocation claimed.

// Existing state and engine live in sequential resident source.



// ========================================================================
// FINALIZED SUBSYSTEM: DraftKingStockpileHUD.asm
// ========================================================================

// Draft King — Phase 1 native SR emblem and live stockpile number.
// Final native HUD wiring: DK bucket and KO attribution are handled by
// the integrated live state and native hooks later in this same module.
// The native Remix emblem is reused from series-logo file 0x14, offset 0x6C18.
// No custom sprite art, no HUD-global overrides, and no BR/P5/P6 hooks.
//
// Scoped patch: intercept the verified native post-scene-setup call at
// 800067B4, whose EXACT existing target is Render.setup_ 804018EC.
// Preserve the existing setup FIRST, then only on current_screen=0x16
// (active VS match) construct the Draft King HUD. The earlier implementation
// incorrectly hooked CSS at 80401C94 and lost the room on match start.
// Original ROM word at 000073B4: 0C10063B; delay-slot NOP preserved.
//
// Memory: RAM 805B5840 = file pointer, 805B5B40..805B5FFF for code.
// Unused-zero verification is required before applying this module.

pushvar origin, base
scope DraftKingStockpileHUD {

    // Native scene post-setup: preserve exact first-party call behaviour.
    origin 0x000073B4
    base 0x800067B4
    jal vs_setup_bridge_
    nop

// Existing implementation emitted in sequential recovered resident source.
}
pullvar base, origin

// This trampoline is the epilogue of the *native player-series emblem
// constructor*, after P6's existing stockhead builder. All original code
// remains in its prior call order and all modes rejoin 0x8010F73C.
// The native emblem objects are already registered in room 0x17 / group 0x0B.
// Existing implementation emitted in sequential recovered resident source.


// ========================================================================
// FINALIZED SUBSYSTEM: DraftKingPhase1NativeAdapter.asm
// ========================================================================

// Native stock transaction adapters used by the finalized live KO hooks.
// All callers retain Draft King mode/phase guards.
//
// Native structures verified against TugOfWar.asm, StockMode.asm and the
// FINAL compiled ROM's KO/death paths:
//   gSCManagerBattleState per-player entry stride 0x74
//   entry + 0x78: fighter GObj; GObj+0x84: fighter struct
//   fighter struct+0x14: native 0-based remaining stocks
//   battle entry+0x2B: native 0-based remaining stocks
//
// ABI:
//   credited_native_(a0=killer_port,a1=victim_port,a2=battle_state_ptr)
//      increments both native stock fields and deducts exactly one stock
//      from the DK bucket, but only if ALL guards pass. v0=1 on success.
//   retain_victim_(a0=victim_port,a1=fighter_struct,a2=battle_state_ptr)
//      restores this participant's 0-based stock count to the number they
//      have earned; only in stockpile/gate, not elimination. v0=1 on success.
// Both helpers are called by the finalized DK-specific native event path.
//
// K76: K75 used 805B7E00..805B7FD7, which overlaps the Phase57/B9
// snapshot destination 805B7E00..805B7EFF and its adjacent code/data.
// Relocated both helpers together to the retired KOTH legacy code space
// 80504900..80504AD7. All Guns uses the existing K28 WANTED AI unchanged.
// The K75 ROM has zeros over the entire 80504900..80504BFF range;
// this is not A9, AA, headroom, or the 80506800..805077FF Tag Tug area.
// Multi-match runtime RAM write-watchpoint validation is still required.

// Existing implementation emitted in sequential recovered resident source.

// K76: the retired adapter page is B9-owned WRITABLE SNAPSHOT STORAGE.
// Restore its ROM image to zero, not executable stock-adapter instructions.
// B9's existing runtime writes to 805B7E00 remain unchanged.

// ========================================================================
// FINALIZED SUBSYSTEM: DKInitialStockBridge.asm
// ========================================================================

// Draft King and WANTED independent one-stock native initialization.
// Original 8018D4B4 JAL 80519C34; delay LBU T6,0x22(V1).
// Preserve existing late mode dispatcher and its output (t8, sp+0x77).
pushvar origin, base
origin 0x0010A3A4
base 0x8018D4B4
jal DKInitialStockBridge.call_
lbu t6,0x0022(v1)
// Second-match debugger evidence: RAM 805B2C00..805B2C3F became
// game-owned data despite valid original ROM instructions. That slot is
// not safe for a persistent executable entry point. Relocate to unused
// B9 code tail adjoining DKTimeoutScore (ends before 805B3650).
// Existing implementation emitted in sequential recovered resident source.
pullvar base, origin


// ========================================================================
// FINALIZED SUBSYSTEM: DKLiveStockpile.asm
// ========================================================================

// DK finalized live stockpile integration. Explicit scoped ROM patch,
// DO NOT PROMOTE without actual native KO and SD Project64 validation.
// Baseline instruction preconditions audited against approved parent ROM.
// 8013BE4C native BGEZL t8,8013BEB4, delay LBU v0,3(a2)
// 8013BECC native ADDIU t9,t6,-1, delay SLL t3,t1,3
// 8013BF24 native ADDIU t9,t6,-1, delay SLL t3,t2,3
// 80500D78 stock handler ADDIU t5,t4,-1, delay ADDIU sp,sp,-0x30
// All other modes MUST reproduce the pre-patch behavior exactly.

pushvar origin, base
// Common credited-KO hook is installed by VersusMode/NativeEventHooks.asm.

origin 0x000B690C
base 0x8013BECC
jal DKStockSafeBridge.keep_or_decrement_
sll t3,t1,3

origin 0x000B6964
base 0x8013BF24
jal DKStockSafeBridge.keep_or_decrement_
sll t3,t2,3

// Common stock-counter hook is emitted by TwelveCharBattle.update_stocks_remaining_.

// K12 bridge relocation: the entire common credited-KO adapter is now in
// 0x805B0000..0x805B023F, not the observed-overwritten 0x805B2D00 region.
// This location is clear in assembled ROM and sampled active-match RAM,
// but first-writer/overlay lifetime proof remains REQUIRED before approval.
// Historical credited-KO adapter; preserved unchanged from the integrated baseline.
// Existing implementation emitted in sequential recovered resident source.
pullvar base, origin


// WANTED native KO bridge: remove both native stock-KO hooks
// from 805B2E80..2F7F. The user's four-player crash showed non-MIPS words
// 00000001 there. The original three dispatch/stock delay slots are unchanged.
// The fighter KO native routine saves RA at 8013BB8C and restores at
// 8013BF74/8013BF80. Therefore a JAL may return to the normal native
// continuation after computing the precise t9 result.
// ROM 02DB5DA4..5DFF: dedicated Draft King HUD code block 5B40..5FFF.
// The previous function ends with JR/stack-restore delay at 5D9C/5DA0,
// and the next source-owned function starts at 5E00. 21 instructions
// occupy 5DA4..5DF7; 5DF8..5DFF remains zero.
// NEVER allocate 805B5800..5843: DraftKingCore owns live phase/counters.
// ROM gap 02DB5890..58CF: follows the KO winner verification return
// (ends 588C) and precedes the dedicated WANTED state (starts 58D0).
// NO OTHER MODE's source code/data is overwritten in ROM. Runtime heap and
// overlay lifetime MUST still be verified in Project64 before release.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.

// ========================================================================
// FINALIZED SUBSYSTEM: DKSafetyGateLive.asm
// ========================================================================

// K76: gate state lives in reclaimed existing menu tail. This module
// initializes these six words and the reserved 16-byte tail explicitly.
// Retire old code/state (runtime resource arena); no hook may target it.


// K73 dedicated scene-local gate process, independent of the HUD number.
// 80504800..805048FF was all-zero K72 ROM in the previously checked KOTH
// legacy window; K72 WANTED K28 gates at 80504780..47BF are untouched.
// A process callback is not a renderer and does not hold a HUD string pointer.
// Existing implementation emitted in sequential recovered resident source.

// Retire the original B9 gate in full. No live branch or data reference
// should continue pointing into this range after relocation.

// ========================================================================
// FINALIZED SUBSYSTEM: DKTimeoutScore.asm
// ========================================================================

// Draft King: Phase 2 timeout scoring uses the existing Tag Tug / Tug of War
// stock-first tiebreaker, not initial-stock-minus-deaths scoring.
//
// Only reroutes the existing TimedStock.score_fix_ entrance (approved parent
// ROM 0x00155DA8 = J 0x80497FD8; delay is NOP). During non-DK matches,
// including Battle Royale and Tag Tug, tailcalls the original score_fix_.
// During DK ELIMINATION (phase 3), jumps to the unmodified Tag Tug branch:
//   remaining native stocks (primary, weight 0x1000000),
//   native KOs - TKOs (secondary, weight 0x1000),
//   ending damage (tertiary, subtracted).
// Phase 1/SAFETY_GATE still cannot time out because DKSafetyGateLive holds
// the timer, and this dispatch does not bypass that gate.
//
// IMPORTANT: symbolic TimedStock.score_fix_ is 0x80497948 when this phase
// source is reassembled, but that is loaded STAGE DATA in the running game.
// The approved parent ROM already has the live original scorer at 0x80497FD8,
// with its _tug_of_war entry at 0x80498064 (verified in Project64 RDRAM).
// Jump to original LIVE targets rather than stale source assembler symbols.
// These are executable code in the same parent patch and are not A9/AA.
// Uses t6,t7 only (the documented score_fix_ scratch registers); maintains
// a0 player index, ra, v1, stack, and the original delay-slot NOP.

// The common versus score hook installs the final dispatcher once;
// DKTimeoutScore.dispatch_ remains its non-WANTED fallback.
