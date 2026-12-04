// WANTED Results and match-end hooks; non-WANTED scoring uses the existing fallback.
// Results scoring and match-end integration.
// This is intentionally restricted to the already source-bounded M3 history
// tail (0x805B25EC..0x805B2648), the already runtime-tested M5B match-end
// bridge (0x805B5F80..0x805B5FFF), and two audited native dispatch hooks.
// AA/A9, the BR file table, and heap/headroom are never modified.
// Non-WANTED: exact DK/BR/normal scorer + BR match-end continuation.

// Sole final score-hook owner; the dispatcher falls back to DKTimeoutScore.dispatch_.
// The native Results code actually invokes 0x80136C08 once per active port
// during 0x80136D28, then sorts the returned scores into placements.
pushvar origin,base
origin 0x00155DA8
base 0x80136C08
j WantedResultsM5E.score_dispatch_
nop
pullvar base,origin

// Relocated M3 history helper returns at 0x805B25EC; next native scratch
// owner starts at 0x805B2648. Fresh load and live gameplay checks required.
// Shifted 4 bytes to follow relocated WANTED history helper.
// Code ends by 0x805B2644, prior to 0x805B2650 native owner.
// Existing implementation emitted in sequential recovered resident source.

// Reuse the M5B proven correct BR continuation after matching WANTED guard.
pushvar origin,base
origin 0x0008E980
base 0x80113180
j WantedResultsM5E.match_end_guard_
lbu t2,0x0006(a0)         // native original delay slot preserved
pullvar base,origin

// Existing implementation emitted in sequential recovered resident source.

// Explicit stock Results placement dispatch. The original stock-mode
// finalizer calls 0x80137334, which ranks by surviving stock counts rather
// than using the scorer at 0x80136C08. Route ONLY a completed, credited
// WANTED bounty KO through the existing time/KO scorer+sort path 0x801372F4.
// Both original subroutines return to 0x801373EC via the JAL callsite RA.
// This preserves KO/TKO statistics instead of overwriting them.
pushvar origin,base
origin 0x00156584
base 0x801373E4
jal WantedResultsM5E.stock_results_dispatch_
nop
pullvar base,origin

// Source-owned gap between completed BR submenu renderer 0x805B2C68 and
// Draft King's KO adapter 0x805B2D00. Checked literal refs, J/JAL refs,
// baseline ROM, and live RDRAM. Do not assume any other zero region free.
// Existing implementation emitted in sequential recovered resident source.
