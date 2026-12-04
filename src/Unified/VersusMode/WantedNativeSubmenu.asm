// K76 native submenu: canonical owner of shared two-row Tug and
// three-row Battle Royale / Draft King / WANTED menu dispatch, cursor
// handling and row constructors. Resident code: 805B5310..805B5733.
//
// Previous integration used two native row calls and a conditional third-row
// helper controlled by VersusModeState.subpage_is_br. This revision
// chooses one complete 2- or 3-row native page before allocating anything.
// The WANTED page state and descriptor/constructor are separate from DK.
// Repack into existing DK menu allocation; no new memory or heap adjustment.
// The three-row submenu and CSS-back path were exercised in Project64.
// Complete match -> results -> CSS -> back regression remains unverified.

pushvar origin, base
// The old conditional third-row path is retired. Keep the original
// native sibling two-row branch entry but redirect it to a whole-page
// native creation dispatcher; Tug/Tag Tug selects exactly two rows.

// Since the dispatcher never returns to the old fixed two-row sequence,
// the historical branch body at +8..+0x14 is inert and unchanged.

// Source-own the existing page table and click hook, rather than routing
// WANTED through DraftKingMenuPhase1's old two-entry submenu selector.

// Clear retired legacy B9 helpers and creator bytes.
// No pointer in the new BR page references the old 805B2800 creator.

// Native VS CSS stock arrow press checks.  Keep the normal event paths for
// Battle Royale, Draft King, Tug/Tag Tug and ordinary VS.  WANTED alone
// rejects both input results: its CSS stocks are always one (0-based 0).
// Left  native 0x8013837C: jal 0x80134F64, original delay lw a0,0x40(sp).
// Right native 0x80138400: jal 0x8013502C, original delay lw a0,0x40(sp).
// The delay slots are NOT touched; they deliver the original native cursor.
pushvar origin, base
origin 0x001365FC
base 0x8013837C
jal WantedNativeSubmenu.stock_arrow_left_
// Original native delay slot remains byte-for-byte unchanged.
origin 0x00136680
base 0x80138400
jal WantedNativeSubmenu.stock_arrow_right_
pullvar base, origin

// Retire corrupted legacy placement entirely.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
pullvar base, origin
