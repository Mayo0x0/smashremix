// Native Battle Royale title artwork and descriptors. Pixel rows are in RDP storage order;
// odd rows swap each pair of 32-bit words. No generated asset input is required.
// ROM-only mode title bank. One 64 KiB-aligned base preserves the native compact DMA address arithmetic.
pushvar origin, base
scope BattleRoyaleTitles {
    origin ((origin() + 0xFFFFF) & 0xFFF00000)
    base origin()
    include "NativeBattleRoyaleArtwork.asm"
    // Original row-menu stride is 0x2000; remaining titles use 0x800 slots.
    OS.align(0x1000)
    draft_king_menu:
    insert "../../DraftKing/assets/draft_king_menu.ia4"
    OS.align(0x800)
    draft_king_legacy_css:
    insert "../../DraftKing/assets/draft_king_css_native_title.ia4"
    OS.align(0x800)
    draft_king_css:
    insert "../../DraftKing/assets/draft_king_css_title.ia4"
    OS.align(0x800)
    bounty_rush_css:
    insert "../../Wanted/assets/bounty_rush_css_title.ia4"
    OS.align(0x800)
    bounty_rush_menu:
    insert "../../Wanted/assets/wanted_bty_rsh_menu.ia4"
    OS.align(0x800)
    all_guns_css:
    insert "../../Wanted/assets/all_guns_css_title.ia4"
    bank_end:
    // These relative constraints are required by the existing compact selector.
    if (menu_title & 0xFFFF) != 0 {
        error "Mode title bank must start on a 64 KiB boundary"
    }
    if (draft_king_menu - menu_title) != 0x2000 || (bounty_rush_menu - draft_king_menu) != 0x2000 {
        error "Mode menu row stride changed"
    }
    if (all_guns_css >> 16) != (menu_title >> 16) {
        error "Mode title assets must share a 64 KiB DMA page"
    }
}
pullvar base, origin
