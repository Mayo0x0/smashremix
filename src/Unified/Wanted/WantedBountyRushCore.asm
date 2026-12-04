// WANTED: Bounty Rush / milestones 1–3 — native selection, KO telemetry,
// and three-slot weighted match-to-match bounty history.
// Original WANTED menu/3px label remain unchanged. This does NOT yet
// change KO attribution, stock, win, visuals, All Guns or AI behavior.
//
// CRITICAL REJECTED-V3 CORRECTION: earlier static gap checks and sampled
// Project64 RAM did NOT establish executable lifetime ownership. The owner
// observed 00000001 replacing MIPS code during real native bounty KOs at
// 805B3164 and 805B3168 (also earlier 805B2EE4). Do not treat ANY region
// in the 805B2D00..31BF neighborhood as safe to execute across KO events
// until the actual first writer, overlays and allocator lifetime are traced.
// Source-preserved placements below are QUARANTINED / NOT READY FOR RELEASE.



// Every modified native argument/caller register is protected around
// the WANTED selector. Other modes bypass the selector entirely.
// Existing implementation emitted in sequential recovered resident source.

// Compares *live* native fighter GObj and fighter-struct references,
// rather than CSS slot counts or static character select values.

// Milestone 3: a three-match recency bucket, with exact *relative* weights:
//   history[0] last match   -> 0/4 (excluded)
//   history[1] two ago     -> 1/4
//   history[2] three ago   -> 2/4
//   otherwise             -> 4/4 (fully eligible)
// Rejection sampling proposes uniformly among ports 0..3, discards
// inactive ports, then accepts at the corresponding weight. Because the
// proposal distribution is uniform, accepted bounties have the exact
// desired relative probabilities, even when active rosters change.
// At least two live fighters are REQUIRED by select_once_ before this runs.
// Thus a non-last eligible fighter always exists and termination is certain
// in the probabilistic sense. It runs only once per match, not each frame.
// 0x805B2514..25EF: history helper bounded by the CSS return delay
// slot at 0x805B2510 (mandatory original NOP) and the M5F score bridge.
// Its code remains identical to M5E, moved four bytes. Native scratch
// owner begins at 0x805B2650.
// No symbols, address-table references or direct jumps target the gap;
// baseline ROM and live RDRAM are zero here. Zero bytes alone were
// explicitly NOT used as the ownership basis.
// 805B250C is CSS helper jr ra. 805B2510 MUST stay zero (delay slot).
// Starting the history helper there corrupted the CSS caller's stack.
// Existing implementation emitted in sequential recovered resident source.

// K3 historical correction: the rejected 805B3160 credited-KO observer
// has been REMOVED from the assembled image. Its only call site now enters
// WantedBountyRushOpponentKOGate4P.verify_then_latch_ at 805B5848 and
// returns directly to the shared credited-KO bridge. This avoids executing
// the exact 805B3164/3168 ROM/RAM region that the owner observed corrupting.
// The live executable ownership of 805B5848 and the common bridge must still
// be checked with Project64 before any release.

// Existing implementation emitted in sequential recovered resident source.
