// Battle Royale, Draft King and Bounty Rush: native CSS lettering persistence.
// This is a narrowly scoped extension of the user's exact unified source.
// Results sprite/selector and battle engine remain byte-for-byte unchanged.
// Preserve native color/team toggle; capture already rendered texture BEFORE
// the native toggle updates the title SObj and restore AFTER, with no malloc.
pushvar origin, base

// Preserve original native toggle and native CSS title SObj across FFA/Team.
// Existing hooks are extended for WANTED; no new hook is introduced.
origin 0x001335B4
base 0x80135334
j DraftKingCSSHeaderFix.before_native_toggle_
nop

// Both native toggle branches restore ra before this common epilogue.
origin 0x001337C8
base 0x80135548
j DraftKingCSSHeaderFix.after_native_toggle_
addiu sp, sp, 0x0038

// Existing BR CSS renderer/constructor is left untouched. Native title
// ROM address is now chosen by one three-mode selector inside WANTED's
// already-owned allocation; texture metadata/renderer are unchanged.

// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.

// Dedicated native Bounty Rush CSS IA4 sprite (Battle Royale envelope).
// The entire 0x780-byte asset is inserted as part of the ONE unified build.
// The source ROM region 0x02E03800..0x02E03F7F was all zero in the parent.

// Native CSS header: the regular FFA GObj/SObj is allocated using the game's
// own correct native file layout. Replace its *single* title image immediately
// after creation, before its first render. Unlike the old late toggle hook at
// 80135408, this is the REAL initial header path (8013445C create).
// No extra sprite object, no custom font renderer, no screen-space overlay.
// Original displaced instruction: lw t6,0x0074(v0).
origin 0x001326EC
base 0x8013446C
jal NativeBountyCSSPrimaryTitle.install_before_first_draw_
// Original next instruction at 80134470: lui at,0x41C0 (left unchanged).

pullvar base, origin
