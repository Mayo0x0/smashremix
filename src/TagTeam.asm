// TagTeam.asm
if !{defined __TAG_TEAM__} {
define __TAG_TEAM__()
print "included TagTeam.asm\n"

// @ Description
// This file implements Tag Team mode in VS

scope TagTeam {

    // @ Description
    // The stocks setting as set on CSS
    stocks:
    dw 3

    // @ Description
    // The teams setting as set on CSS
    teams:
    dw OS.FALSE

    // @ Description
    // The stockmode_table for Tag Team
    stockmode_table:
    dw 0, 0, 0, 0

    // @ Description
    // The stock_count_table values for Tag Team
    stock_count_table:
    db -1, -1, -1, -1

    // @ Description
    // The previous_stock_count_table values for Tag Team
    previous_stock_count_table:
    db -1, -1, -1, -1

    // @ Description
    // Holds the selections for char_id, costume_id and shade per slot per port
    // 6 slots per port
    character_queues:
    // char_id, costume_id, shade, char_id if Random / is_classic flag if Sonic
    // p1
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    // p2
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    // p3
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    // p4
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0
    db Character.id.NONE, 0, 0, 0

    // @ Description
    // Current slot being selected, for each port
    current_slot:
    db 0, 0, 0, 0

    // @ Description
    // Per-port cooldown counter (in frames) for the manual L+Z tag swap.
    // Prevents rapid spamming; set to 60 on swap, decremented each frame.
    swap_cooldown:
    db 1, 1, 1, 1

    // @ Description
    // Per-port hold counter for the manual L+Z tag swap. Increments each frame
    // while both L and Z are held. Once it reaches HOLD_THRESHOLD, the swap
    // triggers. Resets to 0 the moment either button is released, so a fresh
    // hold is required for the next swap.
    hold_counter:
    db 1, 1, 1, 1

    // @ Description
    // Number of frames L+Z must be held simultaneously before a tag swap fires.
    // 30 frames = ~0.5 seconds at 60Hz.
    constant HOLD_THRESHOLD(30)

    // @ Description
    // Set to TRUE by check_swap_input_ right before it calls load_next_char_ for
    // a manual tag swap. While set, load_next_char_ skips its "same char_id → just
    // update costume" shortcut and always does a full destroy+respawn, so the
    // incoming fighter starts at 0% and its slot's saved_damage applies cleanly
    // even when two queue slots hold the same character. load_next_char_ clears it.
    OS.align(4)
    force_respawn:
    db 0xFF, 0xFF, 0xFF, 0xFF
    OS.align(4)

    // @ Description
    // Per-port, per-slot saved damage percentage for Tag Team manual swap.
    // Indexed as [port][slot], 4 ports x 6 slots x 4 bytes = 96 bytes total.
    // Reset at match start; saved when a character tags out, restored on tag-in.
    OS.align(4)
    saved_damage:
    fill 4, 0
    // Existing long-queue head overlaps the short-queue damage allocation.
    K76_LONG_QUEUE_HEAD:; dw 0
    K76_LONG_QUEUE_INITIALIZED:; dw 0
    K76_LONG_QUEUE_ELIMINATED:; dw 0
    K76_LONG_QUEUE_NEXT_SLOT:; dw 0
    K76_LONG_QUEUE_ROSTER:
    fill (4 * 6 * 4) - 20, 0 // original shared allocation extent

    // @ Description
    // Per-port, per-slot saved character-specific state (B-special charges, ammo,
    // etc.). Different characters store charge/ammo at different offsets within
    // 0x0ADC..0x0AEC of the player struct (e.g. Samus 0x0AE0, Dedede 0x0AE4,
    // DK 0x0AE8). We snapshot the full 16-byte range so any of them is covered.
    // Rotated alongside character_queues so each char's charge follows them
    // through the queue and is restored when they tag back in.
    OS.align(4)
    saved_charge:
    fill 4 * 6 * 16             // 4 ports x 6 slots x 16 bytes

    // @ Description
    // Caches stock icon texture and palette info so we don't have to load all chars or the stock icons file
    // Texture first (0x50), then palette (0x28), then image struct with pointer to texture (0x10)
    // Then, annoyingly, we have to get 5 palettes in order to handle toggling teams/ffa:
    // - Team palettes: Red, Blue, Green, Yellow
    // - Default palettes: 0, 1, 2, 3 (select the first available costume when toggling to ffa)
    // So size of each slot is 0x1C8
    constant ICON_TEXTURE_SIZE(0x80)
    constant ICON_PALETTE_SIZE(0x28)
    constant ICON_IMAGE_CHUNK_SIZE(0x10)
    constant ICON_PALETTE_OFFSET(ICON_TEXTURE_SIZE)
    constant ICON_IMAGE_CHUNK_OFFSET(ICON_TEXTURE_SIZE + ICON_PALETTE_SIZE)
    constant ICON_DEFAULT_PALETTES_OFFSET(ICON_IMAGE_CHUNK_OFFSET + ICON_IMAGE_CHUNK_SIZE)
    constant ICON_CACHE_SLOT_SIZE((ICON_TEXTURE_SIZE + ICON_PALETTE_SIZE + ICON_IMAGE_CHUNK_SIZE + (ICON_PALETTE_SIZE * 8)))
    constant ICON_CACHE_PORT_SIZE(ICON_CACHE_SLOT_SIZE * 6)
    OS.align(0x10)
    icon_cache:
    // slots 1 - 6, p1 - p4
    fill 0x234, 0 // existing prefix before the overlapping long-queue damage allocation
    K76_LONG_QUEUE_DAMAGE:
    fill 4 * 256 * 4, 0
    K76_LONG_QUEUE_CHARGE: // existing charge storage within the original cache reservation
    fill 0x26F0 - 0x234 - (4 * 256 * 4), 0 // remainder of the original cache prefix

    // The active recovered roster preload implementation owns its own table.

    // @ Description
    // Runs when entering the CSS
}
include "Unified/Wanted/WantedCSSPrimaryTitle.asm"
fill 0x2B8, 0 // original header-to-planner zero padding
include "Unified/VersusMode/ModeResidentTail.asm"
scope TagTeam {
    K76_ACTIVE_SLOT:
    db -1, -1, -1, -1
    K76_SAVED_DAMAGE:
    fill 4 * 6 * 4                     // four short queues, six damage words
    K76_PENDING_DAMAGE_SLOT:
    db -1, -1, -1, -1
    K76_PENDING_DAMAGE_TICKS:
    fill 4
    if pc() - K76_ACTIVE_SLOT != 0x6C {
        error "K76 short queue storage size mismatch"
    }
}
scope K76TagRuntimeStorage {
    legacy_queue_storage: // Existing start of the original queue reservation.
    fill 0x188, 0
    historical_icon_cache:
    fill 0x12D0, 0
}
include "Unified/BattleRoyale/P6/PrivateDashState.asm"
fill 0x1C6C, 0 // original unused state-to-boss-table gap
scope SinglePlayerModes {
    mh_context_dispatch_table:
    include "SinglePlayer/MasterHandFloorContextTable.asm"
    dw SinglePlayerModes.one_player_boss_return
    dw SinglePlayerModes.one_player_boss_restore_object_state - 8 // Existing native continuation, ownership unresolved
    dw K76ResidualRoutines.continue_native_null_owner_path + 12 // Existing native continuation, ownership unresolved
    dw SinglePlayerModes.one_player_boss_check_fighter
    dw SinglePlayerModes.one_player_boss_deferred_revival_entry
    dw K76ResidualRoutines.boss_floor_adjustment_
}
fill 4, 0 // original table alignment
// Recovered native file preload list used by Tag Team roster setup.
// Entries are indexed by Character.id and contain zero-terminated file IDs.
// Preserve separate lists even when contents are equal. Temporary placements.
scope K76TagRosterPreloads {
    character_files:
    dw files_mario // MARIO
    dw files_fox // FOX
    dw files_donkey // DONKEY
    dw files_samus // SAMUS
    dw files_luigi // LUIGI
    dw files_link // LINK
    dw files_yoshi // YOSHI
    dw files_captain // CAPTAIN
    dw files_kirby // KIRBY
    dw files_pikachu // PIKACHU
    dw files_jiggly // JIGGLY
    dw files_ness // NESS
    dw files_boss // BOSS
    dw files_metal // METAL
    dw files_nmario // NMARIO
    dw files_nfox // NFOX
    dw files_ndonkey // NDONKEY
    dw OS.NULL // NSAMUS
    dw files_nluigi // NLUIGI
    dw OS.NULL // NLINK
    dw files_nyoshi // NYOSHI
    dw files_ncaptain // NCAPTAIN
    dw files_nkirby // NKIRBY
    dw files_npikachu // NPIKACHU
    dw files_njiggly // NJIGGLY
    dw files_nness // NNESS
    dw files_gdonkey // GDONKEY
    dw OS.NULL // RANDOM
    dw OS.NULL // NONE
    dw files_falco // FALCO
    dw files_gnd // GND
    dw files_ylink // YLINK
    dw files_drm // DRM
    dw files_wario // WARIO
    dw files_dsamus // DSAMUS
    dw files_elink // ELINK
    dw files_jsamus // JSAMUS
    dw files_jness // JNESS
    dw files_lucas // LUCAS
    dw files_jlink // JLINK
    dw files_jfalcon // JFALCON
    dw files_jfox // JFOX
    dw files_jmario // JMARIO
    dw files_jluigi // JLUIGI
    dw files_jdk // JDK
    dw files_epika // EPIKA
    dw files_jpuff // JPUFF
    dw files_epuff // EPUFF
    dw files_jkirby // JKIRBY
    dw files_jyoshi // JYOSHI
    dw files_jpika // JPIKA
    dw files_esamus // ESAMUS
    dw files_bowser // BOWSER
    dw files_gbowser // GBOWSER
    dw files_piano // PIANO
    dw files_wolf // WOLF
    dw files_conker // CONKER
    dw files_mtwo // MTWO
    dw files_marth // MARTH
    dw files_sonic // SONIC
    dw files_sandbag // SANDBAG
    dw files_ssonic // SSONIC
    dw files_sheik // SHEIK
    dw files_marina // MARINA
    dw files_dedede // DEDEDE
    dw files_goemon // GOEMON
    dw files_peppy // PEPPY
    dw files_slippy // SLIPPY
    dw files_banjo // BANJO
    dw files_mluigi // MLUIGI
    dw OS.NULL // EBI
    dw files_dragonking // DRAGONKING
    dw files_crash // CRASH
    dw files_peach // PEACH
    dw files_roy // ROY
    dw files_drl // DRL
    dw files_lanky // LANKY
    dw files_nwario // NWARIO
    dw files_nlucas // NLUCAS
    dw files_nbowser // NBOWSER
    dw files_nwolf // NWOLF
    dw files_ndrm // NDRM
    dw files_nsonic // NSONIC
    dw files_nsheik // NSHEIK
    dw files_nmarina // NMARINA
    dw files_nfalco // NFALCO
    dw files_ngnd // NGND
    dw files_ndsamus // NDSAMUS
    dw files_nmarth // NMARTH
    dw files_nmtwo // NMTWO
    dw files_ndedede // NDEDEDE
    dw files_nylink // NYLINK
    dw files_ngoemon // NGOEMON
    dw files_nconker // NCONKER
    dw files_nbanjo // NBANJO
    dw files_npeach // NPEACH
    dw files_ncrash // NCRASH

    files_mario:
    dh 204, 202, 0 // MARIO; 0 terminates list

    OS.align(4)
    files_fox:
    dh 210, 315, 208, 346, 0 // FOX; 0 terminates list

    OS.align(4)
    files_donkey:
    dh 212, 0 // DONKEY; 0 terminates list

    files_samus:
    dh 218, 349, 216, 0 // SAMUS; 0 terminates list

    files_luigi:
    dh 222, 220, 0 // LUIGI; 0 terminates list

    OS.align(4)
    files_link:
    dh 225, 226, 224, 0 // LINK; 0 terminates list

    files_yoshi:
    dh 339, 246, 0 // YOSHI; 0 terminates list

    OS.align(4)
    files_captain:
    dh 235, 333, 350, 0 // CAPTAIN; 0 terminates list

    files_kirby:
    dh 2701, 5427, 230, 3099, 315, 228, 348, 0 // KIRBY; 0 terminates list

    files_pikachu:
    dh 244, 347, 242, 342, 0 // PIKACHU; 0 terminates list

    OS.align(4)
    files_jiggly:
    dh 232, 351, 0 // JIGGLY; 0 terminates list

    OS.align(4)
    files_ness:
    dh 240, 335, 238, 352, 0 // NESS; 0 terminates list

    OS.align(4)
    files_metal:
    dh 204, 202, 0 // METAL; 0 terminates list

    OS.align(4)
    files_nmario:
    dh 202, 0 // NMARIO; 0 terminates list

    files_nfox:
    dh 208, 0 // NFOX; 0 terminates list

    files_ndonkey:
    dh 212, 0 // NDONKEY; 0 terminates list

    files_nluigi:
    dh 220, 0 // NLUIGI; 0 terminates list

    files_nyoshi:
    dh 246, 0 // NYOSHI; 0 terminates list

    files_ncaptain:
    dh 235, 0 // NCAPTAIN; 0 terminates list

    files_nkirby:
    dh 228, 0 // NKIRBY; 0 terminates list

    files_npikachu:
    dh 347, 242, 0 // NPIKACHU; 0 terminates list

    OS.align(4)
    files_njiggly:
    dh 232, 0 // NJIGGLY; 0 terminates list

    files_nness:
    dh 238, 0 // NNESS; 0 terminates list

    files_gdonkey:
    dh 212, 0 // GDONKEY; 0 terminates list

    files_falco:
    dh 208, 346, 0 // FALCO; 0 terminates list

    OS.align(4)
    files_gnd:
    dh 235, 2222, 2223, 0 // GND; 0 terminates list

    files_ylink:
    dh 2226, 2225, 224, 0 // YLINK; 0 terminates list

    files_drm:
    dh 2159, 202, 0 // DRM; 0 terminates list

    OS.align(4)
    files_wario:
    dh 202, 0 // WARIO; 0 terminates list

    files_dsamus:
    dh 2261, 216, 0 // DSAMUS; 0 terminates list

    OS.align(4)
    files_elink:
    dh 2324, 226, 224, 0 // ELINK; 0 terminates list

    files_jsamus:
    dh 218, 349, 216, 0 // JSAMUS; 0 terminates list

    files_jness:
    dh 2325, 335, 238, 352, 0 // JNESS; 0 terminates list

    OS.align(4)
    files_lucas:
    dh 2329, 2328, 238, 352, 0 // LUCAS; 0 terminates list

    OS.align(4)
    files_jlink:
    dh 2412, 226, 224, 0 // JLINK; 0 terminates list

    files_jfalcon:
    dh 235, 333, 350, 0 // JFALCON; 0 terminates list

    files_jfox:
    dh 2416, 315, 315, 208, 346, 0 // JFOX; 0 terminates list

    files_jmario:
    dh 2424, 202, 0 // JMARIO; 0 terminates list

    OS.align(4)
    files_jluigi:
    dh 2425, 220, 0 // JLUIGI; 0 terminates list

    OS.align(4)
    files_jdk:
    dh 212, 0 // JDK; 0 terminates list

    files_epika:
    dh 244, 347, 242, 342, 0 // EPIKA; 0 terminates list

    OS.align(4)
    files_jpuff:
    dh 232, 351, 0 // JPUFF; 0 terminates list

    OS.align(4)
    files_epuff:
    dh 232, 351, 0 // EPUFF; 0 terminates list

    OS.align(4)
    files_jkirby:
    dh 2701, 5427, 230, 3099, 315, 228, 348, 0 // JKIRBY; 0 terminates list

    files_jyoshi:
    dh 339, 246, 0 // JYOSHI; 0 terminates list

    OS.align(4)
    files_jpika:
    dh 2440, 347, 242, 342, 0 // JPIKA; 0 terminates list

    OS.align(4)
    files_esamus:
    dh 218, 349, 216, 0 // ESAMUS; 0 terminates list

    files_bowser:
    dh 339, 246, 0 // BOWSER; 0 terminates list

    OS.align(4)
    files_gbowser:
    dh 339, 246, 0 // GBOWSER; 0 terminates list

    OS.align(4)
    files_piano:
    dh 2715, 202, 0 // PIANO; 0 terminates list

    OS.align(4)
    files_wolf:
    dh 2906, 208, 0 // WOLF; 0 terminates list

    OS.align(4)
    files_conker:
    dh 3124, 3104, 208, 0 // CONKER; 0 terminates list

    files_mtwo:
    dh 3270, 246, 0 // MTWO; 0 terminates list

    OS.align(4)
    files_marth:
    dh 235, 0 // MARTH; 0 terminates list

    files_sonic:
    dh 3535, 208, 0 // SONIC; 0 terminates list

    OS.align(4)
    files_sandbag:
    dh 235, 0 // SANDBAG; 0 terminates list

    files_ssonic:
    dh 3535, 208, 0 // SSONIC; 0 terminates list

    OS.align(4)
    files_sheik:
    dh 3695, 235, 0 // SHEIK; 0 terminates list

    OS.align(4)
    files_marina:
    dh 4058, 235, 0 // MARINA; 0 terminates list

    OS.align(4)
    files_dedede:
    dh 4096, 235, 0 // DEDEDE; 0 terminates list

    OS.align(4)
    files_goemon:
    dh 4304, 4351, 202, 0 // GOEMON; 0 terminates list

    files_peppy:
    dh 4365, 4407, 208, 346, 0 // PEPPY; 0 terminates list

    OS.align(4)
    files_slippy:
    dh 4359, 208, 0 // SLIPPY; 0 terminates list

    OS.align(4)
    files_banjo:
    dh 4655, 235, 0 // BANJO; 0 terminates list

    OS.align(4)
    files_mluigi:
    dh 222, 220, 0 // MLUIGI; 0 terminates list

    OS.align(4)
    files_dragonking:
    dh 347, 235, 0 // DRAGONKING; 0 terminates list

    OS.align(4)
    files_crash:
    dh 202, 0 // CRASH; 0 terminates list

    files_peach:
    dh 5143, 208, 0 // PEACH; 0 terminates list

    OS.align(4)
    files_roy:
    dh 235, 0 // ROY; 0 terminates list

    files_drl:
    dh 2159, 220, 0 // DRL; 0 terminates list

    OS.align(4)
    files_lanky:
    dh 5382, 202, 0 // LANKY; 0 terminates list

    OS.align(4)
    files_nwario:
    dh 202, 0 // NWARIO; 0 terminates list

    files_nlucas:
    dh 238, 0 // NLUCAS; 0 terminates list

    files_nbowser:
    dh 339, 246, 0 // NBOWSER; 0 terminates list

    OS.align(4)
    files_nwolf:
    dh 208, 0 // NWOLF; 0 terminates list

    files_ndrm:
    dh 202, 0 // NDRM; 0 terminates list

    files_nsonic:
    dh 208, 0 // NSONIC; 0 terminates list

    files_nsheik:
    dh 235, 0 // NSHEIK; 0 terminates list

    files_nmarina:
    dh 235, 0 // NMARINA; 0 terminates list

    files_nfalco:
    dh 208, 0 // NFALCO; 0 terminates list

    files_ngnd:
    dh 235, 0 // NGND; 0 terminates list

    files_ndsamus:
    dh 216, 0 // NDSAMUS; 0 terminates list

    files_nmarth:
    dh 235, 0 // NMARTH; 0 terminates list

    files_nmtwo:
    dh 246, 0 // NMTWO; 0 terminates list

    files_ndedede:
    dh 235, 0 // NDEDEDE; 0 terminates list

    files_nylink:
    dh 224, 0 // NYLINK; 0 terminates list

    files_ngoemon:
    dh 202, 0 // NGOEMON; 0 terminates list

    files_nconker:
    dh 208, 0 // NCONKER; 0 terminates list

    files_nbanjo:
    dh 235, 0 // NBANJO; 0 terminates list

    files_npeach:
    dh 208, 0 // NPEACH; 0 terminates list

    files_ncrash:
    dh 202, 0 // NCRASH; 0 terminates list

// Existing implementation emitted in sequential recovered resident source.
}
scope TagTeam {
    // Existing K76 CSS, match, and roster/heap setup. Single native source owner.
    before_css_setup_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        lui at, ((Global.vs.game_mode) >> 16)
        ori at, at, (Global.vs.game_mode & 0xFFFF)
        ori t0, r0, 0x3
        sb t0, 0x0(at)
        lui at, 0x8013
        ori at, at, 0xbdac
        sw t0, 0x0(at)
        lui at, ((Global.vs.stocks) >> 16)
        ori at, at, (Global.vs.stocks & 0xFFFF)
        lui t0, ((TagTeam.stocks + 0x8000) >> 16)
        lw t0, TagTeam.stocks & 0xFFFF(t0)
        sb t0, 0x0(at)
        lui at, 0x8013
        ori at, at, 0xbd80
        sw t0, 0x0(at)
        lui at, ((Global.vs.teams) >> 16)
        ori at, at, (Global.vs.teams & 0xFFFF)
        lui t0, ((TagTeam.teams + 0x8000) >> 16)
        lw t0, TagTeam.teams & 0xFFFF(t0)
        sb t0, 0x0(at)
        lui at, 0x8013
        ori at, at, 0xbda8
        sw t0, 0x0(at)
        lui at, 0x8013
        ori at, at, 0xb7c8
        j K76NativeMatchHistory.tag_tug_title_resource_selection_
        nop
        nop
        resume_tag_stockmode_table_copy:
        lui at, (StockMode.stockmode_table >> 16)
        ori at, at, (StockMode.stockmode_table & 0xFFFF)
        lui t1, (TagTeam.stockmode_table >> 16)
        ori t1, t1, (TagTeam.stockmode_table & 0xFFFF)
        lw t0, 0x0(t1)
        sw t0, 0x0(at)
        lw t0, 0x4(t1)
        sw t0, 0x4(at)
        lw t0, 0x8(t1)
        sw t0, 0x8(at)
        lw t0, 0xc(t1)
        sw t0, 0xc(at)
        lui at, (StockMode.stock_count_table >> 16)
        ori at, at, (StockMode.stock_count_table & 0xFFFF)
        lui t0, ((TagTeam.stock_count_table + 0x8000) >> 16)
        lw t0, TagTeam.stock_count_table & 0xFFFF(t0)
        sw t0, 0x0(at)
        lui at, ((Global.previous_screen + 0x8000) >> 16)
        lb at, Global.previous_screen & 0xFFFF(at)
        ori t0, r0, 0x9
        bne at, t0, css_reset_random_flag_and_slot_scan
        nop
        lui at, (StockMode.previous_stock_count_table >> 16)
        ori at, at, (StockMode.previous_stock_count_table & 0xFFFF)
        lui t0, ((TagTeam.previous_stock_count_table + 0x8000) >> 16)
        lw t0, TagTeam.previous_stock_count_table & 0xFFFF(t0)
        sw t0, 0x0(at)
    css_reset_random_flag_and_slot_scan:
        lui at, (CharacterSelect.random_char_flag_vs >> 16)
        ori at, at, (CharacterSelect.random_char_flag_vs & 0xFFFF)
        sw r0, 0x0(at)
        lui t8, (TagTeam.current_slot >> 16)
        ori t8, t8, (TagTeam.current_slot & 0xFFFF)
        lui t7, (TagTeam.character_queues >> 16)
        ori t7, t7, (TagTeam.character_queues & 0xFFFF)
        or t5, s2, r0
        ori at, r0, 0x0
        ori t6, r0, 0x2
    css_prepare_port_roster_loop:
        ori t4, r0, 0x1c
        addu t2, t8, at
        lbu t1, 0x0(t2)
        jal TagTeam.css.get_stock_count_
        or a0, at, r0
        slt a0, v0, t1
        bnezl a0, css_store_reserve_slot_and_read_port_status
        or t1, v0, r0
    css_store_reserve_slot_and_read_port_status:
        sb t1, 0x0(t2)
        sll t1, t1, 0x2
        addu t2, t7, t1
        lbu t3, 0x22(t5)
        beq t3, t6, css_set_closed_port_character
        lbu t3, 0x0(t2)
        sb t3, 0x23(t5)
        bne t3, t4, css_resolve_queued_character
        lbu t3, 0x22(t5)
        bnezl t3, css_advance_port_roster_loop
        sb t6, 0x22(t5)
    css_resolve_queued_character:
        lbu t3, 0x0(t2)
        ori t4, r0, 0x1b
        bne t3, t4, css_copy_costume_and_shade
        nop
        sb r0, 0x26(t5)
        b css_advance_port_roster_loop
        sb r0, 0x27(t5)
    css_copy_costume_and_shade:
        lbu t3, 0x1(t2)
        sb t3, 0x26(t5)
        lbu t3, 0x2(t2)
        b css_advance_port_roster_loop
        sb t3, 0x27(t5)
    css_set_closed_port_character:
        sb t4, 0x23(t5)
    css_advance_port_roster_loop:
        sltiu t0, at, 0x3
        addiu t5, t5, 0x74
        addiu t7, t7, 0x18
        bnez t0, css_prepare_port_roster_loop
        addiu at, at, 0x1
        lw ra, 0x4(sp)
        jr ra
        addiu sp, sp, 0x10
    if pc() - before_css_setup_ != 0x1AC {
        error "before_css_setup_ recovered size changed"
    }

    // Restore original menu and roster state on exit.
    leave_css_setup_:
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        lui at, 0x8013
        ori at, at, 0xbd80
        lw t0, 0x0(at)
        lui t1, (TagTeam.stocks >> 16)
        ori t1, t1, (TagTeam.stocks & 0xFFFF)
        sw t0, 0x0(t1)
        lui at, 0x8013
        ori at, at, 0xbda8
        lw t0, 0x0(at)
        lui t1, (TagTeam.teams >> 16)
        ori t1, t1, (TagTeam.teams & 0xFFFF)
        sw t0, 0x0(t1)
        lui at, (StockMode.stockmode_table >> 16)
        ori at, at, (StockMode.stockmode_table & 0xFFFF)
        lui t1, (TagTeam.stockmode_table >> 16)
        ori t1, t1, (TagTeam.stockmode_table & 0xFFFF)
        lw t0, 0x0(at)
        sw t0, 0x0(t1)
        lw t0, 0x4(at)
        sw t0, 0x4(t1)
        lw t0, 0x8(at)
        sw t0, 0x8(t1)
        lw t0, 0xc(at)
        sw t0, 0xc(t1)
        lui t0, ((StockMode.stock_count_table + 0x8000) >> 16)
        lw t0, StockMode.stock_count_table & 0xFFFF(t0)
        lui t1, (TagTeam.stock_count_table >> 16)
        ori t1, t1, (TagTeam.stock_count_table & 0xFFFF)
        sw t0, 0x0(t1)
        lui t0, ((StockMode.previous_stock_count_table + 0x8000) >> 16)
        lw t0, StockMode.previous_stock_count_table & 0xFFFF(t0)
        lui t1, (TagTeam.previous_stock_count_table >> 16)
        ori t1, t1, (TagTeam.previous_stock_count_table & 0xFFFF)
        sw t0, 0x0(t1)
        lui at, 0x8013
        ori at, at, 0xbd80
        lui t0, ((VsRemixMenu.global_stocks + 0x8000) >> 16)
        lw t0, VsRemixMenu.global_stocks & 0xFFFF(t0)
        sw t0, 0x0(at)
        lui at, (StockMode.stockmode_table >> 16)
        ori at, at, (StockMode.stockmode_table & 0xFFFF)
        lui t1, (VsRemixMenu.global_stockmode_table >> 16)
        ori t1, t1, (VsRemixMenu.global_stockmode_table & 0xFFFF)
        lw t0, 0x0(t1)
        sw t0, 0x0(at)
        lw t0, 0x4(t1)
        sw t0, 0x4(at)
        lw t0, 0x8(t1)
        sw t0, 0x8(at)
        lw t0, 0xc(t1)
        sw t0, 0xc(at)
        lui at, (StockMode.stock_count_table >> 16)
        ori at, at, (StockMode.stock_count_table & 0xFFFF)
        lui t0, ((VsRemixMenu.global_stock_count_table + 0x8000) >> 16)
        lw t0, VsRemixMenu.global_stock_count_table & 0xFFFF(t0)
        sw t0, 0x0(at)
        lui at, (StockMode.previous_stock_count_table >> 16)
        ori at, at, (StockMode.previous_stock_count_table & 0xFFFF)
        lui t0, ((VsRemixMenu.global_previous_stock_count_table + 0x8000) >> 16)
        lw t0, VsRemixMenu.global_previous_stock_count_table & 0xFFFF(t0)
        sw t0, 0x0(at)
        lw ra, 0x4(sp)
        jr ra
        addiu sp, sp, 0x10
    if pc() - leave_css_setup_ != 0x108 {
        error "leave_css_setup_ recovered size changed"
    }

    include "Unified/Gameplay/TagTeam/MatchSetup.asm"

    // Existing Tag Team character selection, queue initialization and resource preparation; contains existing boss dispatch entry.
    // s0 = native zero-based port; v1 = match record; queue records are four bytes each.
    // Resolves character ID/costume/shade and initializes state and preloaded character files.
    // Also contains the historical Master Hand context-table dispatch.
    use_character_queues_on_load_:
        lui t9, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t9, VsRemixMenu.vs_mode_flag & 0xFFFF(t9)
        ori t4, r0, 0x2
        bne t9, t4, load_queue_native_return
        sll t9, s0, 0x3
        sll t4, s0, 0x4
        addu t9, t9, t4
        lui t4, (TagTeam.character_queues >> 16)
        ori t4, t4, (TagTeam.character_queues & 0xFFFF)
        addu t6, t4, t9
        lui t9, (StockMode.stockmode_table >> 16)
        ori t9, t9, (StockMode.stockmode_table & 0xFFFF)
        sll t0, s0, 0x2
        addu t9, t9, t0
        lw t9, 0x0(t9)
        ori t0, r0, 0x1
        bne t9, t0, load_queue_resolve_random_character
        lui t9, (StockMode.previous_stock_count_table >> 16)
        ori t9, t9, (StockMode.previous_stock_count_table & 0xFFFF)
        addu t9, t9, s0
        lb t9, 0x0(t9)
        bltz t9, load_queue_resolve_random_character
        lui t0, ((Global.vs.stocks + 0x8000) >> 16)
        lb t0, Global.vs.stocks & 0xFFFF(t0)
        subu t9, t0, t9
        ori t4, r0, 0x6
        divu t9, t4
        mfhi t9
        sll t9, t9, 0x2
        addu t6, t6, t9
    load_queue_resolve_random_character:
        lbu t9, 0x0(t6)
        ori t0, r0, 0x1b
        beql t9, t0, load_queue_store_character_costume_shade
        lbu t9, 0x3(t6)
    load_queue_store_character_costume_shade:
        sb t9, 0x23(v1)
        lbu t5, 0x1(t6)
        sb t5, 0x26(v1)
        lbu t5, 0x2(t6)
        sb t5, 0x27(v1)
        b load_queue_check_sonic_variant
        nop
    include "SinglePlayer/MasterHandContextDispatch.asm"
    load_queue_check_sonic_variant:
        nop
        nop
        ori t0, r0, 0x3b
        bne t9, t0, load_queue_save_native_registers
        lbu t9, 0x3(t6)
        ori t4, r0, 0x1
        bnel t9, t4, load_queue_store_sonic_variant
        ori t4, r0, 0x0
    load_queue_store_sonic_variant:
        lui t9, (Sonic.classic_table >> 16)
        ori t9, t9, (Sonic.classic_table & 0xFFFF)
        addu t9, t9, s0
        sb t4, 0x0(t9)
    load_queue_save_native_registers:
        addiu sp, sp, -0x30
        sw ra, 0x4(sp)
        sw at, 0x8(sp)
        sw t1, 0xc(sp)
        sw t2, 0x10(sp)
        sw t3, 0x14(sp)
        sw v1, 0x18(sp)
        sw s2, 0x1c(sp)
        lui t0, (TagTeam.character_queues >> 16)
        ori t0, t0, (TagTeam.character_queues & 0xFFFF)
        sll t1, s0, 0x3
        sll t2, s0, 0x4
        addu t1, t1, t2
        addu t0, t0, t1
        or t4, t0, r0
        subu t1, t6, t0
        srl t1, t1, 0x2
        sltiu t2, t1, 0x6
        bnez t2, load_queue_store_active_slot
        nop
        or t1, r0, r0
    load_queue_store_active_slot:
        lui t0, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t0, t0, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t0, t0, s0
        sb t1, 0x0(t0)
        or t5, r0, r0
        or t7, t4, r0
    load_queue_count_valid_slots:
        sltiu t2, t5, 0x6
        beqz t2, load_queue_enforce_minimum_slot_count
        nop
        lbu t2, 0x0(t7)
        ori t3, r0, 0x1c
        beq t2, t3, load_queue_enforce_minimum_slot_count
        nop
        addiu t5, t5, 0x1
        b load_queue_count_valid_slots
        addiu t7, t7, 0x4
    load_queue_enforce_minimum_slot_count:
        bnez t5, load_queue_store_slot_count
        nop
        ori t5, r0, 0x1
    load_queue_store_slot_count:
        lui t0, (TagTeam.hold_counter >> 16)
        ori t0, t0, (TagTeam.hold_counter & 0xFFFF)
        addu t0, t0, s0
        sb t5, 0x0(t0)
        addiu t2, t1, 0x1
        sltu t3, t2, t5
        bnez t3, load_queue_initialize_cooldown_and_respawn
        nop
        or t2, r0, r0
    load_queue_initialize_cooldown_and_respawn:
        lui t0, (TagTeam.swap_cooldown >> 16)
        ori t0, t0, (TagTeam.swap_cooldown & 0xFFFF)
        addu t0, t0, s0
        sb t2, 0x0(t0)
        lui t0, (TagTeam.force_respawn >> 16)
        ori t0, t0, (TagTeam.force_respawn & 0xFFFF)
        addu t0, t0, s0
        ori t2, r0, 0xff
        sb t2, 0x0(t0)
        bnez s0, load_queue_check_native_port_record
        nop
        lui a0, (CharacterSelect.dynamic_css.heap_struct_0 >> 16)
        ori a0, a0, (CharacterSelect.dynamic_css.heap_struct_0 & 0xFFFF)
        ori s2, r0, 0x4
        lui at, 0x8004
        ori at, at, 0x65e8
        lw t0, 0xc(at)
        lui at, ((custom_heap_address) >> 16)
        ori at, at, ((custom_heap_address) & 0xFFFF)
        lw a2, 0x0(at)
        sltu a1, a2, t0
        bnezl a1, load_queue_allocate_character_heap
        sw t0, 0x0(at)
    load_queue_allocate_character_heap:
        lw a1, 0x0(a0)
        lui at, ((custom_heap_address) >> 16)
        ori at, at, ((custom_heap_address) & 0xFFFF)
        lw a2, 0x0(at)
        lui a3, 0x4
        ori a3, a3, 0xc000
        addu t0, a2, a3
        jal Global.native.reset_heap_
        sw t0, 0x0(at)
        addiu s2, s2, -0x1
        bnez s2, load_queue_allocate_character_heap
        addiu a0, a0, 0x10
        lui at, 0x8004
        ori at, at, 0x65e8
        lw t0, 0x8(at)
        lui t1, 0x8080
        bne t0, t1, load_queue_initialize_css_heap_slots
        lui t1, (((custom_heap_address) + 0x8000) >> 16)
        lw t1, custom_heap_address & 0xFFFF(t1)
        sw t1, 0xc(at)
    load_queue_initialize_css_heap_slots:
        lui at, (CharacterSelect.dynamic_css.heap_slot_0.character_id >> 16)
        ori at, at, (CharacterSelect.dynamic_css.heap_slot_0.character_id & 0xFFFF)
        ori t0, r0, 0x1c
        ori s2, r0, 0x8
    load_queue_clear_css_heap_slot_loop:
        sw t0, 0x0(at)
        sb t0, 0x4(at)
        sb t0, 0x5(at)
        sb t0, 0x6(at)
        sb t0, 0x7(at)
        addiu s2, s2, -0x1
        bnez s2, load_queue_clear_css_heap_slot_loop
        addiu at, at, 0x10
        addiu s2, r0, -0x1
        lui at, (CharacterSelect.dynamic_css.slot_used_by_port >> 16)
        ori at, at, (CharacterSelect.dynamic_css.slot_used_by_port & 0xFFFF)
        sw s2, 0x0(at)
        sw s2, 0x4(at)
        lui at, (TagTeam.character_queues >> 16)
        ori at, at, (TagTeam.character_queues & 0xFFFF)
    load_queue_scan_preload_roster_entry:
        lui t1, (K76TagRosterPreloads.character_files >> 16)
        ori t1, t1, (K76TagRosterPreloads.character_files & 0xFFFF)
        ori t4, r0, 0x1b
        lbu t0, 0x0(at)
        beql t0, t4, load_queue_resolve_preload_file_list
        lbu t0, 0x3(at)
    load_queue_resolve_preload_file_list:
        sll t0, t0, 0x2
        addu t0, t1, t0
        lw t0, 0x0(t0)
        beqz t0, load_queue_next_preload_entry
        sw at, 0x20(sp)
    load_queue_preload_file_loop:
        lhu a0, 0x0(t0)
        beqz a0, load_queue_next_preload_entry
        lw at, 0x20(sp)
        lui a1, (TagTeam.queue_preload_pointer >> 16)
        ori a1, a1, (TagTeam.queue_preload_pointer & 0xFFFF)
        jal Render.load_file_
        sw t0, 0x24(sp)
        lw t0, 0x24(sp)
        b load_queue_preload_file_loop
        addiu t0, t0, 0x2
    queue_preload_pointer:
        dw 0 // existing preload output pointer storage
    load_queue_next_preload_entry:
        lui t3, (TagTeam.current_slot >> 16)
        ori t3, t3, (TagTeam.current_slot & 0xFFFF)
        addiu at, at, 0x4
        bne at, t3, load_queue_scan_preload_roster_entry
        nop
        lui t0, ((K76ResidualRoutines.cpu_swap_store_request_state + 28) >> 16)
        ori t0, t0, ((K76ResidualRoutines.cpu_swap_store_request_state + 28) & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, ((K76TagSwapStorage.cooldown) >> 16)
        ori t0, t0, ((K76TagSwapStorage.cooldown) & 0xFFFF)
        j TagSwapCountdownK76.reset_
        sw r0, 0x0(t0)
        resume_tag_size_and_damage_reset:
        ori t0, t0, ((K76TagSwapStorage.request_lanes) & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (TagTeam.saved_damage >> 16)
        ori t0, t0, (TagTeam.saved_damage & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (TagTeam.K76_LONG_QUEUE_INITIALIZED >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_INITIALIZED & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (TagTeam.K76_LONG_QUEUE_ELIMINATED >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_ELIMINATED & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (TagTeam.K76_LONG_QUEUE_NEXT_SLOT >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_NEXT_SLOT & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, ((K76TagSwapStorage.request_lanes + 4) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 4) & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, ((K76TagSwapStorage.request_lanes + 8) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 8) & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, ((K76TagSwapStorage.request_lanes + 12) >> 16)
        ori t0, t0, ((K76TagSwapStorage.request_lanes + 12) & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (K76TagSwapStorage.base_lanes >> 16)
        ori t0, t0, (K76TagSwapStorage.base_lanes & 0xFFFF)
        sw r0, 0x0(t0)
        sw r0, 0x4(t0)
        sw r0, 0x8(t0)
        sw r0, 0xc(t0)
        lui t0, (K76TagSwapStorage.relation_lanes >> 16)
        ori t0, t0, (K76TagSwapStorage.relation_lanes & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, ((K76TagSwapStorage.relation_lanes + 4) >> 16)
        ori t0, t0, ((K76TagSwapStorage.relation_lanes + 4) & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, ((K76TagSwapStorage.relation_lanes + 8) >> 16)
        ori t0, t0, ((K76TagSwapStorage.relation_lanes + 8) & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (TagTeam.initial_slots >> 16)
        ori t0, t0, (TagTeam.initial_slots & 0xFFFF)
        ori t1, r0, 0x4
    load_queue_initialize_slot_and_damage_storage:
        sb r0, 0x0(t0)
        ori t2, r0, 0x1
        sb t2, 0x1(t0)
        ori t2, r0, 0x2
        sb t2, 0x2(t0)
        ori t2, r0, 0x3
        sb t2, 0x3(t0)
        ori t2, r0, 0x4
        sb t2, 0x4(t0)
        ori t2, r0, 0x5
        sb t2, 0x5(t0)
        addiu t1, t1, -0x1
        bnez t1, load_queue_initialize_slot_and_damage_storage
        addiu t0, t0, 0x6
        lui t0, (TagTeam.K76_SAVED_DAMAGE >> 16)
        ori t0, t0, (TagTeam.K76_SAVED_DAMAGE & 0xFFFF)
        ori t1, r0, 0x18
    load_queue_clear_saved_damage_loop:
        addiu t1, t1, -0x1
        sw r0, 0x0(t0)
        bnez t1, load_queue_clear_saved_damage_loop
        addiu t0, t0, 0x4
        lui t0, (TagTeam.K76_PENDING_DAMAGE_SLOT >> 16)
        ori t0, t0, (TagTeam.K76_PENDING_DAMAGE_SLOT & 0xFFFF)
        ori t1, r0, 0xff
        sb t1, 0x0(t0)
        sb t1, 0x1(t0)
        sb t1, 0x2(t0)
        sb t1, 0x3(t0)
        lui t0, (TagTeam.K76_PENDING_DAMAGE_TICKS >> 16)
        ori t0, t0, (TagTeam.K76_PENDING_DAMAGE_TICKS & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, ((K76TagRuntimeStorage.legacy_queue_storage) >> 16)
        ori t0, t0, ((K76TagRuntimeStorage.legacy_queue_storage) & 0xFFFF)
        ori t1, r0, 0x60
    load_queue_clear_charge_storage_loop:
        addiu t1, t1, -0x1
        sw r0, 0x0(t0)
        bnez t1, load_queue_clear_charge_storage_loop
        addiu t0, t0, 0x4
        lui t2, (TagTeam.character_queues >> 16)
        ori t2, t2, (TagTeam.character_queues & 0xFFFF)
        lui t3, ((K76TagRuntimeStorage.legacy_queue_storage) >> 16)
        ori t3, t3, ((K76TagRuntimeStorage.legacy_queue_storage) & 0xFFFF)
        ori t4, r0, 0x18
    load_queue_scan_charge_default_characters:
        lbu t5, 0x0(t2)
        ori t6, r0, 0x8
        beq t5, t6, load_queue_set_default_charge_word
        ori t6, r0, 0x30
        beq t5, t6, load_queue_set_default_charge_word
        nop
        b load_queue_advance_charge_defaults
        nop
    load_queue_set_default_charge_word:
        ori t6, r0, 0x8
        sw t6, 0x0(t3)
    load_queue_advance_charge_defaults:
        addiu t4, t4, -0x1
        addiu t2, t2, 0x4
        bnez t4, load_queue_scan_charge_default_characters
        addiu t3, t3, 0x10
        addiu a0, r0, 0x3fd
        lui a1, (K76TagTeamSwap.check_swap_input_ >> 16)
        ori a1, a1, (K76TagTeamSwap.check_swap_input_ & 0xFFFF)
        addiu a2, r0, 0xb
        jal K76TagCPUState.tag_cpu_state_and_reset_
        lui a3, 0x8000
    load_queue_check_native_port_record:
        lw v1, 0x18(sp)
        lbu t4, 0x22(v1)
        addiu t4, t4, -0x2
        beqz t4, load_queue_restore_registers
        nop
        jal CharacterSelect.get_heap_slot_for_char_id_
        lbu a0, 0x23(v1)
        bltz v0, load_queue_copy_css_heap_record
        sltiu t4, v0, 0x4
        bnez t4, load_queue_restore_registers
        nop
    load_queue_copy_css_heap_record:
        lui t4, (CharacterSelect.dynamic_css.heap_slot_0.heap_pointer >> 16)
        ori t4, t4, (CharacterSelect.dynamic_css.heap_slot_0.heap_pointer & 0xFFFF)
        sll t9, s0, 0x4
        addu t1, t4, t9
        lbu t9, 0x23(v1)
        sw t9, 0x4(t1)
        lw t4, 0x0(t1)
        lui t9, (CharacterSelect.dynamic_css.alt_heap_pointer >> 16)
        ori t9, t9, (CharacterSelect.dynamic_css.alt_heap_pointer & 0xFFFF)
        sw t4, 0x0(t9)
        lui t9, (TagTeam.load_all_files_.always_load >> 16)
        ori t9, t9, (TagTeam.load_all_files_.always_load & 0xFFFF)
        ori t4, r0, 0x1
        sw t4, 0x0(t9)
        lui t4, 0x800d
        ori t4, t4, 0x62e0
        lw t9, 0x18(t4)
        sw t9, 0xc(t1)
    load_queue_restore_registers:
        lw ra, 0x4(sp)
        lw at, 0x8(sp)
        lw t1, 0xc(sp)
        lw t2, 0x10(sp)
        lw t3, 0x14(sp)
        lw v1, 0x18(sp)
        lw s2, 0x1c(sp)
        addiu sp, sp, 0x30
    load_queue_native_return:
        jr ra
        sll t2, t2, 0x1
    if pc() - use_character_queues_on_load_ != 0x59C {
        error "use_character_queues_on_load_ recovered size changed"
    }

    // Existing alternate heap handoff, restoration and cleanup.
    reset_alt_heap_:
        lui t9, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t9, VsRemixMenu.vs_mode_flag & 0xFFFF(t9)
        ori t4, r0, 0x2
        bne t9, t4, reset_alt_heap_native_return
        sll t9, s0, 0x4
        addiu sp, sp, -0x10
        sw ra, 0x4(sp)
        sw a0, 0x8(sp)
        lui t4, (CharacterSelect.dynamic_css.heap_slot_0.heap_pointer >> 16)
        ori t4, t4, (CharacterSelect.dynamic_css.heap_slot_0.heap_pointer & 0xFFFF)
        jal TagTeam.load_variants_in_same_slot_
        addu a0, t4, t9
        lw ra, 0x4(sp)
        lw a0, 0x8(sp)
        addiu sp, sp, 0x10
        sll t9, s0, 0x4
        lui t4, (CharacterSelect.dynamic_css.heap_slot_0.heap_pointer >> 16)
        ori t4, t4, (CharacterSelect.dynamic_css.heap_slot_0.heap_pointer & 0xFFFF)
        addu t4, t4, t9
        lui t1, 0x800d
        ori t1, t1, 0x62e0
        lw t6, 0x18(t1)
        lw t5, 0xc(t4)
        subu t6, t6, t5
        sw t6, 0xc(t4)
        lui t0, (TagTeam.load_all_files_.always_load >> 16)
        ori t0, t0, (TagTeam.load_all_files_.always_load & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (CharacterSelect.dynamic_css.alt_heap_pointer >> 16)
        ori t0, t0, (CharacterSelect.dynamic_css.alt_heap_pointer & 0xFFFF)
        sw r0, 0x0(t0)
    reset_alt_heap_native_return:
        jr ra
        lw t4, 0x0(s2)
    reset_alt_heap_safeguard_:
        lui t0, (TagTeam.load_all_files_.always_load >> 16)
        ori t0, t0, (TagTeam.load_all_files_.always_load & 0xFFFF)
        sw r0, 0x0(t0)
        lui t0, (CharacterSelect.dynamic_css.alt_heap_pointer >> 16)
        ori t0, t0, (CharacterSelect.dynamic_css.alt_heap_pointer & 0xFFFF)
        jal Global.native.setup_all_playable_fighter_files_
        sw r0, 0x0(t0)
        j Global.native_entry.tag.alternate_heap_reset_resume
        nop
    if pc() - reset_alt_heap_ != 0xA8 {
        error "reset_alt_heap_ recovered size changed"
    }


    // Native start-of-match queue and heap lifecycle hooks.
    OS.patch_start(0x10A2FC, 0x8018D40C)
        jal use_character_queues_on_load_
        addiu t3, t3, 0x5228
    OS.patch_end()
    OS.patch_start(0x10A314, 0x8018D424)
        jal reset_alt_heap_
        or a0, s0, r0
    OS.patch_end()
    OS.patch_start(0x10A3E4, 0x8018D4F4)
        j reset_alt_heap_safeguard_
        nop
    OS.patch_end()

    // @ Description
    // This hijacks 0x8013CF60 ftCommonRebirthDownSetStatus(GObj *this_gobj) so that we can
    // load a different character
    // Compatibility labels and engine hooks for the authoritative K76 swap implementation.
    constant load_next_char_(K76TagTeamSwap.restore_capture_references_)
    scope load_next_char_ {
        constant _get_slot(K76TagTeamSwap.tag_stock_transition_tick_ + 0x8)
    }
    scope load_next_char_ {
        constant _get_char_id(K76TagTeamSwap.swap_load_read_character_id)
    }
    scope load_next_char_ {
        constant _check_char_id(K76TagTeamSwap.swap_load_check_forced_reload)
    }
    scope load_next_char_ {
        constant _normal_char_check(K76TagTeamSwap.swap_load_compare_current_character)
    }
    scope load_next_char_ {
        constant _load(K76TagTeamSwap.swap_load_reset_display_lists)
    }
    scope load_next_char_ {
        constant _loop(K76TagTeamSwap.swap_load_copy_native_record_loop)
    }
    scope load_next_char_ {
        constant _get_free_heap(K76TagTeamSwap.seed_position_and_facing + 0x28)
    }
    scope load_next_char_ {
        constant _heap_loop(K76TagTeamSwap.swap_load_prepare_heap_search + 0x1C)
    }
    scope load_next_char_ {
        constant _heap_loop_2(K76TagTeamSwap.swap_load_prepare_heap_search + 0x30)
    }
    scope load_next_char_ {
        constant _use_heap_after_reset(K76TagTeamSwap.swap_load_scan_heap_slot + 0x8)
    }
    scope load_next_char_ {
        constant _file_loop(K76TagTeamSwap.swap_load_reset_heap_slot + 0xC)
    }
    scope load_next_char_ {
        constant _file_loop_end(K76TagTeamSwap.swap_load_reset_heap_slot + 0x24)
    }
    scope load_next_char_ {
        constant _heap_next(K76TagTeamSwap.swap_load_scan_loaded_files)
    }
    scope load_next_char_ {
        constant _use_heap(K76TagTeamSwap.swap_load_scan_loaded_files + 0x10)
    }
    scope load_next_char_ {
        constant _spawn(K76TagTeamSwap.swap_load_publish_selected_heap + 0x48)
    }
    scope load_next_char_ {
        constant _kirby_no_power(K76TagTeamSwap.swap_load_publish_selected_heap + 0x84)
    }
    scope load_next_char_ {
        constant _continue_after_adc_clear(K76TagTeamSwap.swap_load_call_replacement_hook + 0x4)
    }
    scope load_next_char_ {
        constant _redraw_icons(K76TagTeamSwap.swap_constructor_read_damage_slot + 0x14)
    }
    scope load_next_char_ {
        constant _item_loop(K76TagTeamSwap.swap_constructor_scan_item_owners)
    }
    scope load_next_char_ {
        constant _item_loop_next(K76TagTeamSwap.swap_constructor_next_item)
    }
    scope load_next_char_ {
        constant _item_loop_end(K76TagTeamSwap.swap_constructor_load_projectile_list)
    }
    scope load_next_char_ {
        constant _projectile_loop(K76TagTeamSwap.swap_constructor_scan_projectile_owners)
    }
    scope load_next_char_ {
        constant _projectile_loop_next(K76TagTeamSwap.swap_constructor_next_projectile)
    }
    scope load_next_char_ {
        constant _end(K76TagTeamSwap.swap_constructor_restore_frame)
    }
    scope load_next_char_ {
        constant _update_costume(K76TagTeamSwap.swap_constructor_update_costume)
    }
    constant check_swap_input_(K76TagTeamSwap.track_port_stock_transitions_)
    scope check_swap_input_ {
        constant _port_loop(K76TagTeamSwap.read_controller)
    }
    scope check_swap_input_ {
        constant _exclude_reset_combo(K76TagTeamSwap.swap_input_exclude_reset_combo)
    }
    scope check_swap_input_ {
        constant _have_buttons(K76TagTeamSwap.swap_input_check_lz_mask)
    }
    scope check_swap_input_ {
        constant _do_reset_hold(K76TagTeamSwap.swap_input_reset_hold_count)
    }
    scope check_swap_input_ {
        constant _cooldown_check(K76TagTeamSwap.swap_input_check_cooldown)
    }
    scope check_swap_input_ {
        constant _check_held(K76TagTeamSwap.swap_input_increment_manual_hold)
    }
    scope check_swap_input_ {
        constant _find_player(K76TagTeamSwap.lookup_live_fighter)
    }
    scope check_swap_input_ {
        constant _gobj_loop(K76TagTeamSwap.swap_lookup_scan_live_fighters)
    }
    scope check_swap_input_ {
        constant _gobj_next(K76TagTeamSwap.swap_lookup_next_fighter)
    }
    scope check_swap_input_ {
        constant _try_match_struct(K76TagTeamSwap.swap_lookup_read_native_match_record)
    }
    scope check_swap_input_ {
        constant _found_player(K76TagTeamSwap.check_lifecycle)
    }
    scope check_swap_input_ {
        constant _rotate_char_loop(K76TagTeamSwap.check_capture + 0x38)
    }
    scope check_swap_input_ {
        constant _rotate_icon_outer(K76TagTeamSwap.check_capture + 0x7C)
    }
    scope check_swap_input_ {
        constant _rotate_icon_inner(K76TagTeamSwap.swap_admission_check_short_queue_slot_range + 0x4)
    }
    scope check_swap_input_ {
        constant _fixup_tex_ptr_loop(K76TagTeamSwap.swap_admission_wrap_short_queue_slot + 0x4)
    }
    scope check_swap_input_ {
        constant _rotate_dmg_loop(K76TagTeamSwap.swap_admission_read_long_queue_head)
    }
    scope check_swap_input_ {
        constant _rotate_charge_outer(K76TagTeamSwap.swap_admission_read_long_queue_head + 0x3C)
    }
    scope check_swap_input_ {
        constant _rotate_charge_inner(K76TagTeamSwap.swap_admission_wrap_long_queue_slot)
    }
    scope check_swap_input_ {
        constant _do_swap_call(K76TagTeamSwap.swap_countdown_resume + 0x18)
    }
    scope check_swap_input_ {
        constant _find_new_gobj(K76TagTeamSwap.swap_countdown_resume + 0x34)
    }
    scope check_swap_input_ {
        constant _find_new_gobj_next(K76TagTeamSwap.swap_countdown_store_roster_slot + 0xC)
    }
    scope check_swap_input_ {
        constant _try_match_struct_new(K76TagTeamSwap.swap_countdown_store_roster_slot + 0x14)
    }
    scope check_swap_input_ {
        constant _restore_position(K76TagTeamSwap.swap_countdown_save_long_queue_damage_and_charge + 0x2C)
    }
    scope check_swap_input_ {
        constant _restore_facing(K76TagTeamSwap.swap_countdown_save_long_queue_damage_and_charge + 0x6C)
    }
    scope check_swap_input_ {
        constant _restore_held_item(K76TagTeamSwap.swap_countdown_save_long_queue_damage_and_charge + 0x74)
    }
    scope check_swap_input_ {
        constant _restore_charge(K76TagTeamSwap.swap_countdown_save_long_queue_damage_and_charge + 0x74)
    }
    scope check_swap_input_ {
        constant _restore_kirby_hat(K76TagTeamSwap.restore_charge_words + 0x20)
    }
    scope check_swap_input_ {
        constant _kirby_hat_apply(K76TagTeamSwap.restore_kirby_copy)
    }
    scope check_swap_input_ {
        constant _restore_damage(K76TagTeamSwap.swap_restore_reattach_item)
    }
    scope check_swap_input_ {
        constant _restore_item_attach(K76TagTeamSwap.reattach_held_item + 0x30)
    }
    scope check_swap_input_ {
        constant _next_port(K76TagTeamSwap.check_outgoing_seed_ + 0x1C)
    }
    scope check_swap_input_ {
        constant _reset_all_holds(K76TagTeamSwap.clear_rejected_request + 0x10)
    }
    scope check_swap_input_ {
        constant _end(K76TagTeamSwap.clear_rejected_request + 0x1C)
    }
    constant apply_stock_heal_tick_(K76TagTeamSwap.next_swap_port + 0x8)
    scope apply_stock_heal_tick_ {
        constant _heal_loop(TagTeam.k76_restore_pending_damage_._port_loop + 0x10)
    }
    scope apply_stock_heal_tick_ {
        constant _heal_store(TagTeam.k76_restore_pending_damage_._port_loop + 0x28)
    }
    scope apply_stock_heal_tick_ {
        constant _heal_next(TagTeam.k76_restore_pending_damage_._port_loop + 0x2C)
    }
    scope apply_stock_heal_tick_ {
        constant _end(TagTeam.k76_restore_pending_damage_._port_loop + 0x3C)
    }
    scope load_next_char_ {
        OS.patch_start(0xB79A0, 0x8013CF60)
        j       K76TagTeamSwap.death_load_wrapper_
        nop
        nop
        nop
        OS.patch_end()
    }
}

// Exact K76 instruction-level source recovery. Temporary layout anchors.
// Named entry points and documented state references are recovered from actual K76 callers.
// Branch labels describe the observed control flow; native field meanings may still need review.
// Fixed expansion-memory owners and duplicated native emissions still need reconciliation.
include "Unified/Gameplay/TagTeam/SwapStorage.asm"
scope K76TagTeamSwap {
    constant K76_LONG_QUEUE_CHARGE(TagTeam.K76_LONG_QUEUE_CHARGE)
    constant K76_LONG_QUEUE_ROSTER(TagTeam.K76_LONG_QUEUE_ROSTER)
    constant K76_LONG_QUEUE_INITIALIZED(TagTeam.K76_LONG_QUEUE_INITIALIZED)
    constant K76_LONG_QUEUE_ELIMINATED(TagTeam.K76_LONG_QUEUE_ELIMINATED)
    constant K76_LONG_QUEUE_NEXT_SLOT(TagTeam.K76_LONG_QUEUE_NEXT_SLOT)
    constant K76_SWAP_COOLDOWN(K76TagSwapStorage.cooldown)
    constant K76_SWAP_HOLD_COUNT(K76TagSwapStorage.request_lanes)
    constant K76_SWAP_REQUEST(K76TagSwapStorage.request_lanes + 4)
    constant K76_SWAP_REQUEST_STATE(K76TagSwapStorage.request_lanes + 8)
    constant K76_SWAP_PORT_FLAG(K76TagSwapStorage.relation_lanes)

    // Logical source modules share this scope; preserve native emission order.
    include "Unified/Gameplay/TagTeam/SwapCaptureAndStockTransitions.asm"
    include "Unified/Gameplay/TagTeam/DeathReplacement.asm"
    include "Unified/Gameplay/TagTeam/ManualReplacement.asm"
    include "Unified/Gameplay/TagTeam/SwapRequestTracking.asm"
    include "Unified/Gameplay/TagTeam/LongRosterLifecycle.asm"
    include "Unified/Gameplay/TagTeam/SwapInputAndDispatch.asm"
}

scope TagTeam {
    scope k76_restore_pending_damage_: {
        // Restore saved damage on the live fighter while its per-port retry counter remains active.
        addiu sp, sp, -0x30
        sw ra, 0x4(sp)
        sw s0, 0x8(sp)
        sw s1, 0xc(sp)
        sw s2, 0x10(sp)
        sw s3, 0x14(sp)
        ori s0, r0, 0x0
    _port_loop:
        // Skip ports without a pending restore; short queues have six entries.
        li t0, K76_PENDING_DAMAGE_TICKS
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        beqz t1, _next_port
        nop
        li t2, K76_PENDING_DAMAGE_SLOT
        addu t2, t2, s0
        lbu s1, 0x0(t2)
        OS.read_word(K76_LONG_QUEUE_MODE, t3)
        bnez t3, _find_fighter
        nop
        sltiu t3, s1, 0x6
        beqz t3, _clear_pending
        nop
    _find_fighter:
        // Resolve the live fighter from the match record and confirm its port.
        li t4, Global.vs.p1
        ori t5, r0, 0x74
        multu s0, t5
        mflo t5
        addu t4, t4, t5
        lw t4, 0x58(t4)
        beqz t4, _next_port
        nop
        lw s2, 0x84(t4)
        bgez s2, _next_port
        nop
        lbu t6, 0xd(s2)
        bne t6, s0, _next_port
        nop
        OS.read_word(K76_LONG_QUEUE_MODE, t3)
        bnez t3, _long_queue
        nop
        // Read the six-slot saved damage table.
        li t4, K76_SAVED_DAMAGE
        ori t5, r0, 0x18
        multu s0, t5
        mflo t5
        sll t6, s1, 0x2
        addu t4, t4, t5
        addu t4, t4, t6
        lw s3, 0x0(t4)
        b _apply_saved_damage
        nop
    _long_queue:
        // Long-queue mode uses 256 damage words per port.
        li t4, K76_LONG_QUEUE_DAMAGE
        sll t5, s0, 0xa
        addu t4, t4, t5
        sll t6, s1, 0x2
        addu t4, t4, t6
        lw s3, 0x0(t4)
    _apply_saved_damage:
        // Apply only the difference between saved and live percent.
        lw t7, 0x2c(s2)
        subu t8, s3, t7
        beqz t8, _decrement_retry
        nop
        or a0, s2, r0
        jal Character.add_percent_
        or a1, t8, r0
    _decrement_retry:
        // Decrement the existing retry count, then clear its slot when exhausted.
        li t0, K76_PENDING_DAMAGE_TICKS
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        addiu t1, t1, -0x1
        sb t1, 0x0(t0)
        bnez t1, _next_port
        nop
    _clear_pending:
        li t0, K76_PENDING_DAMAGE_TICKS
        addu t0, t0, s0
        sb r0, 0x0(t0)
        li t0, K76_PENDING_DAMAGE_SLOT
        addu t0, t0, s0
        ori t1, r0, 0xff
        sb t1, 0x0(t0)
    _next_port:
        addiu s0, s0, 0x1
        sltiu t0, s0, 0x4
        bnez t0, _port_loop
        nop
        lw ra, 0x4(sp)
        lw s0, 0x8(sp)
        lw s1, 0xc(sp)
        lw s2, 0x10(sp)
        lw s3, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    }
    if pc() - k76_restore_pending_damage_ != 0x180 {
        error "K76 pending damage recovery size mismatch"
    }

    scope k76_bench_heal_tick_: {
        // Heal only reserves, using the original 128-frame cadence and configured heal rate.
        addiu sp, sp, -0x20
        sw ra, 0x4(sp)
        sw t0, 0x8(sp)
        sw t1, 0xc(sp)
        sw t2, 0x10(sp)
        sw t3, 0x14(sp)
        sw t4, 0x18(sp)
        sw v0, 0x1c(sp)
        // Check heal toggle and ongoing match status.
        OS.read_word(Toggles.entry_tag_team_heal + 4, t0)
        beqz t0, _end
        nop
        OS.read_byte(Global.vs.game_status, t0)
        ori t1, r0, 0x1
        bne t0, t1, _end
        nop
        // Gate the tick on nonzero elapsed match time.
        li t0, Global.match_info
        lw t0, 0x0(t0)
        beqz t0, _end
        nop
        lw t0, 0x18(t0)
        beqz t0, _end
        nop
        andi t0, t0, 0x7f
        bnez t0, _end
        nop
        OS.read_word(Toggles.entry_tag_team_heal_rate + 4, t0)
        addiu t0, t0, 0x1
        OS.read_word(K76_LONG_QUEUE_MODE, t1)
        bnez t1, _long_queue
        nop
        // Short queues: skip active slot and clamp each reserve damage at zero.
        li t1, K76_SAVED_DAMAGE
        ori t2, r0, 0x0
    _short_port:
        li t3, K76_ACTIVE_SLOT
        addu t3, t3, t2
        lbu t3, 0x0(t3)
        ori t4, r0, 0x0
    _short_slot:
        beq t4, t3, _short_next
        nop
        lw v0, 0x0(t1)
        beqz v0, _short_next
        nop
        subu v0, v0, t0
        bgez v0, _short_store
        nop
        or v0, r0, r0
    _short_store:
        sw v0, 0x0(t1)
    _short_next:
        addiu t1, t1, 0x4
        addiu t4, t4, 0x1
        sltiu v0, t4, 0x6
        bnez v0, _short_slot
        nop
        addiu t2, t2, 0x1
        sltiu v0, t2, 0x4
        bnez v0, _short_port
        nop
        b _end
        nop
    _long_queue:
        // Long queues: resolve each live player and walk reserves after the circular head.
        ori t2, r0, 0x0
    _long_port:
        li t1, Global.vs.p1
        ori t3, r0, 0x74
        multu t2, t3
        mflo t3
        addu t1, t1, t3
        jal K76TagPortState.tag_port_and_team_query_
        or a0, t1, r0
        or t1, v0, r0
        beqz t1, _long_next
        nop
        lw t1, 0x84(t1)
        bgez t1, _long_next
        nop
        lb t3, 0x14(t1)
        blez t3, _long_next
        nop
        nop
        nop
        ori v0, r0, 0x1
    _long_slot:
        // Translate logical reserve offset to a wrapped 8-bit physical queue index.
        li t1, K76_LONG_QUEUE_DAMAGE
        sll t4, t2, 0xa
        addu t1, t1, t4
        li t4, K76_LONG_QUEUE_HEAD
        addu t4, t4, t2
        lbu t4, 0x0(t4)
        addu t4, t4, v0
        andi t4, t4, 0xff
        sll t4, t4, 0x2
        addu t4, t1, t4
        lw t1, 0x0(t4)
        beqz t1, _long_advance
        nop
        subu t1, t1, t0
        bgez t1, _long_store
        nop
        or t1, r0, r0
    _long_store:
        sw t1, 0x0(t4)
    _long_advance:
        addiu v0, v0, 0x1
        sltu t1, t3, v0
        bnez t1, _long_next
        nop
        // Retain the original redundant head read before repeating the loop.
        li t4, K76_LONG_QUEUE_HEAD
        addu t4, t4, t2
        lbu t4, 0x0(t4)
        b _long_slot
        nop
    _long_next:
        addiu t2, t2, 0x1
        sltiu t1, t2, 0x4
        bnez t1, _long_port
        nop
    _end:
        lw ra, 0x4(sp)
        lw t0, 0x8(sp)
        lw t1, 0xc(sp)
        lw t2, 0x10(sp)
        lw t3, 0x14(sp)
        lw t4, 0x18(sp)
        lw v0, 0x1c(sp)
        jr ra
        addiu sp, sp, 0x20
    }
    if pc() - k76_bench_heal_tick_ != 0x200 {
        error "K76 bench healing recovery size mismatch"
    }
    scope load_variants_in_same_slot_: {
        addiu   sp, sp, -0x0010             // allocate stack space
        sw      ra, 0x0004(sp)              // save registers
        sw      a0, 0x0008(sp)              // ~

        or      at, a0, r0                  // at = heap slot
        lw      t1, 0x0004(at)              // t1 = char_id
        li      t0, Character.variants_with_same_model.table
        sll     t1, t1, 0x0002              // t1 = offset to char
        addu    t0, t0, t1                  // t0 = address of variants with same model array
        lb      a0, 0x0000(t0)              // a0 = 1st variant with same model
        lli     t0, Character.id.NONE
        beq     a0, t0, _done_loading_files // if end of array, done loading
        nop
        // otherwise, load the char
        jal     0x800D786C                  // ftManagerSetupFilesAllKind
        sb      a0, 0x0008(at)              // save to additional_chars_ids array

        lw      at, 0x0008(sp)              // at = heap slot
        lw      t1, 0x0004(at)              // t1 = char_id
        li      t0, Character.variants_with_same_model.table
        sll     t1, t1, 0x0002              // t1 = offset to char
        addu    t0, t0, t1                  // t0 = address of variants with same model array
        lb      a0, 0x0001(t0)              // a0 = 2nd variant with same model
        lli     t0, Character.id.NONE
        beq     a0, t0, _done_loading_files // if end of array, done loading
        nop
        // otherwise, load the char
        jal     0x800D786C                  // ftManagerSetupFilesAllKind
        sb      a0, 0x0009(at)              // save to additional_chars_ids array

        lw      at, 0x0008(sp)              // at = heap slot
        lw      t1, 0x0004(at)              // t1 = char_id
        li      t0, Character.variants_with_same_model.table
        sll     t1, t1, 0x0002              // t1 = offset to char
        addu    t0, t0, t1                  // t0 = address of variants with same model array
        lb      a0, 0x0002(t0)              // a0 = 3rd variant with same model
        lli     t0, Character.id.NONE
        beq     a0, t0, _done_loading_files // if end of array, done loading
        nop
        // otherwise, load the char
        jal     0x800D786C                  // ftManagerSetupFilesAllKind
        sb      a0, 0x000A(at)              // save to additional_chars_ids array

        lw      at, 0x0008(sp)              // at = heap slot
        lw      t1, 0x0004(at)              // t1 = char_id
        li      t0, Character.variants_with_same_model.table
        sll     t1, t1, 0x0002              // t1 = offset to char
        addu    t0, t0, t1                  // t0 = address of variants with same model array
        lb      a0, 0x0003(t0)              // 4th = 1st variant with same model
        lli     t0, Character.id.NONE
        beq     a0, t0, _done_loading_files // if end of array, done loading
        nop
        // otherwise, load the char
        jal     0x800D786C                  // ftManagerSetupFilesAllKind
        sb      a0, 0x000B(at)              // save to additional_chars_ids array

        _done_loading_files:
        lw      ra, 0x0004(sp)              // restore registers
        lw      a0, 0x0008(sp)              // ~
        jr      ra
        addiu   sp, sp, 0x0010              // deallocate stack space
    }

    // @ Description
    // Ensures all required files are loaded for a character in their heap slot by
    // ignoring files loaded in other heap slots.
    scope load_all_files_: {
        OS.patch_start(0x4903C, 0x800CD65C)
        j       load_all_files_
        lw      t0, 0x0004(a1)              // t0 = RAM address of found file
        _return:
        OS.patch_end()

        OS.read_word(always_load, t1)       // t1 = 1 if always load is enabled
        beqz    t1, _end                    // if always load is not enabled, use the found file address
        nop

        li      t1, CharacterSelect.dynamic_css.heap_struct_0
        lw      t1, 0x0004(t1)              // t1 = start of first heap
        blt     t0, t1, _end                // if found file is before first heap, it's ok
        li      t1, CharacterSelect.dynamic_css.heap_struct_3 // yes, delay slot
        lw      t1, 0x0008(t1)              // t1 = end of last heap
        ble     t1, t0, _end                // if found file is after last heap, it's ok

        // the current value of alt_heap_pointer holds the heap struct we're loading into
        OS.read_word(CharacterSelect.dynamic_css.alt_heap_pointer, t2)
        lw      t1, 0x0004(t2)              // t1 = start of heap
        blt     t0, t1, _force_not_found    // if found file is outside current heap, it is not ok
        lw      t2, 0x0008(t2)              // t2 = end of heap
        blt     t0, t2, _end                // if found file is inside current heap, it is ok
        nop
        // if here, it's loaded in a higher heap and is not ok

        _force_not_found:
        j       _return                     // continue iterating through file list
        lli     at, OS.TRUE                 // force loop

        _end:
        jr      ra
        or      v0, t0, r0                  // v0 = RAM address of found file

        // @ Description
        // Flag to indicate if we should always load files
        always_load:
        dw OS.FALSE
    }

    // @ Description
    // Prevents particle bank stuff getting loaded inside custom heaps
    scope load_particle_bank_stuff_in_normal_heap: {
        OS.patch_start(0x9126C, 0x80115A6C)
        jal     load_particle_bank_stuff_in_normal_heap._before_malloc
        addiu   a1, r0, 0x0008              // original line 1
        OS.patch_end()

        OS.patch_start(0x91298, 0x80115A98)
        jal     load_particle_bank_stuff_in_normal_heap._after_malloc
        sw      v0, 0x0038(sp)              // original line 1
        OS.patch_end()

        _before_malloc:
        OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
        lli     t1, VsRemixMenu.mode.TAG_TEAM
        bne     t0, t1, _end_before         // if not Tag Team, skip
        li      t0, CharacterSelect.dynamic_css.alt_heap_pointer // yes, delay slot
        lw      t1, 0x0000(t0)              // t1 = alt heap pointer
        sw      t1, 0x0010(sp)              // save alt heap pointer value in free stack space
        sw      r0, 0x0000(t0)              // clear alt heap pointer temporarily

        _end_before:
        jr      ra
        subu    a0, t7, t8                  // original line 2

        _after_malloc:
        OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
        lli     t1, VsRemixMenu.mode.TAG_TEAM
        bne     t0, t1, _end_after          // if not Tag Team, skip
        lw      t1, 0x0010(sp)              // t1 = alt heap pointer
        li      t0, CharacterSelect.dynamic_css.alt_heap_pointer
        sw      t1, 0x0000(t0)              // restore alt heap pointer

        _end_after:
        jr      ra
        lw      a0, 0x0040(sp)              // original line 2
    }

    // @ Description
    // Ensures that we use the largest animation size as the heap size for Tag Team mode
    // instead of the one for the character being created. This way we can reuse the anim
    // heap slot.
    scope use_largest_anim_heap_: {
        OS.patch_start(0x10A3B4, 0x8018D4C4)
        j       use_largest_anim_heap_
        lli     t1, VsRemixMenu.mode.TAG_TEAM
        _return:
        OS.patch_end()

        OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
        bne     t0, t1, _normal             // if not Tag Team, get heap size normally
        OS.read_word(0x80130D9C, a0)        // a0 = size of biggest animation (yes, delay slot)

        addiu   sp, sp, -0x0018             // allocate stack space
        jal     0x80004980                  // malloc - allocate memory for anim heap
        addiu   a1, r0, 0x0010              // a1 = align to 0x10
        addiu   sp, sp, 0x0018              // deallocate stack space

        j       _return
        nop

        _normal:
        jal     0x800D78B4                  // original line 1 - ftManagerAllocAnimHeapKind
        lbu     a0, 0x0023(v1)              // original line 2 - a0 = char_id

        j       _return
        nop
    }

    // @ Description
    // Shows all the icons like on the CSS but in reverse
    constant show_all_icons_(K76TagStockIcons.stock_icon_count_gate_)
    scope show_all_icons_ {
        OS.patch_start(0x8B0B0, 0x8010F8B0)
        jal     K76TagStockIcons.stock_icon_native_fields_ // K76 recovered call target
        lb      s1, 0x002B(v0)              // original line 1 - s1 = remaining stocks
        OS.patch_end()

        // set texture/palette
        OS.patch_start(0x8B190, 0x8010F990)
        jal     K76TagStockIcons.tag_roster_stock_icon_ // K76 recovered call target
        sw      t5, 0x0030(v0)              // original line 1 - set palette
        OS.patch_end()

        constant _get_falls(K76TagStockIcons.stock_icon_count_gate_ + 0x0)
        constant _set_icon(K76TagStockIcons.stock_icon_count_gate_ + 0x10)
        constant _check_last(K76TagStockIcons.stock_icon_count_gate_ + 0x6C)
        constant _use_slot(K76TagStockIcons.stock_icon_count_gate_ + 0x108)
        constant _update_icon(K76TagStockIcons.stock_icon_count_gate_ + 0x140)
        constant _end(K76TagStockIcons.stock_icon_count_gate_ + 0x148)
    }
    constant handle_stock_stealing_(K76TagStockIcons.stock_icon_count_gate_ + 0x158)
    scope handle_stock_stealing_ {
        OS.patch_start(0x8BBC0, 0x801103C0)
        jal     K76ResidualRoutines.stock_steal_gate_
        sw      t4, 0x0030(v1)              // original line 1 - set palette
        OS.patch_end()

    }
}
// Native assembly from exact K76 source; layout remains transitional.
// Named routines and state use their existing scopes; no binary overlay.

// Sequential recovered TagTugResident region. Initial placement is transitional.
scope K76TagStockIcons {
    stock_icon_count_gate_:
        slti at, s1, 0x7
        beq s1, t6, stock_icon_count_resume_native
        nop
        jr ra
        nop
    stock_icon_count_resume_native:
        j Global.native_entry.hud.stock_icon_count_resume
        nop
    if pc() - stock_icon_count_gate_ != 0x1C {
        error "stock_icon_count_gate_ recovered size changed"
    }

    // Index the existing stock display dispatch table, retaining the scene adjustment.
    // Existing stock-icon dispatch shares the Master Hand context table.
    // Its historical table offset is retained to preserve the exact ROM.
    stock_icon_dispatch_:
        addiu t6, t6, -0x1
        bnez t6, stock_icon_dispatch_boss_table
        sll t7, t7, 0x2
        lui t6, 0x800a
        lbu t6, 0x4ae4(t6)
        addiu t6, t6, -0xc
        bnez t6, stock_icon_dispatch_boss_table
        nop
        addiu t7, t7, 0xc
    stock_icon_dispatch_boss_table:
        lui t6, ((SinglePlayerModes.mh_context_dispatch_table + 24) >> 16)
        ori t6, t6, ((SinglePlayerModes.mh_context_dispatch_table + 24) & 0xFFFF)
        addu t6, t6, t7
        lw t6, 0x0(t6)
        jr t6
        nop
    if pc() - stock_icon_dispatch_ != 0x3C {
        error "stock_icon_dispatch_ recovered size changed"
    }

    // Preserve the original sprite and stack fields.
    stock_icon_native_fields_:
        lw t9, 0x30(v0)
        sw t9, 0x54(sp)
        jr ra
        lw t9, 0x78(v0)
    if pc() - stock_icon_native_fields_ != 0x10 {
        error "stock_icon_native_fields_ recovered size changed"
    }

    // Resolve the existing reserve slot, skipped slots, character stockhead, scale and sprite fields for Tag Team/Tag Tug.
    tag_roster_stock_icon_:
        addiu sp, sp, -0x10
        sw t4, 0x0(sp)
        sw t6, 0x4(sp)
        lui t7, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t7, VsRemixMenu.vs_mode_flag & 0xFFFF(t7)
        ori t8, r0, 0x2
        bne t7, t8, restore_sprite_state
        nop
        lui t7, (TagTeam.hold_counter >> 16)
        ori t7, t7, (TagTeam.hold_counter & 0xFFFF)
        addu t7, t7, t2
        lbu t7, 0x0(t7)
        bnez t7, check_active_slot
        nop
        ori t7, r0, 0x1
    check_active_slot:
        lui t8, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t8, t8, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t8, t8, t2
        lbu t8, 0x0(t8)
        sltu t5, t8, t7
        bnez t5, compute_reserve_index
        nop
        or t8, r0, r0
    compute_reserve_index:
        subu t9, s1, v1
        addiu t9, t9, -0x1
        beqz t9, stock_icon_scale_active_boss
        nop
        lui t5, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t5, VsRemixMenu.tag_tug_flag & 0xFFFF(t5)
        bnez t5, long_queue_slot
        nop
        nop
        nop
        nop
        nop
        lui t5, (StockMode.initial_stock_count_table >> 16)
        ori t5, t5, (StockMode.initial_stock_count_table & 0xFFFF)
        addu t5, t5, t2
        lbu t5, 0x0(t5)
        addiu t5, t5, 0x1
        sltu t5, t7, t5
        bnez t5, stock_icon_add_long_queue_head
        nop
        lui t4, (TagTeam.saved_damage >> 16)
        ori t4, t4, (TagTeam.saved_damage & 0xFFFF)
        addu t4, t4, t2
        lbu t4, 0x0(t4)
        or t6, t9, r0
        or t9, t8, r0
    skip_eliminated_slot:
        addiu t9, t9, 0x1
        sltu t5, t9, t7
        bnez t5, stock_icon_check_eliminated_mask
        nop
        or t9, r0, r0
    stock_icon_check_eliminated_mask:
        ori t5, r0, 0x1
        sllv t5, t5, t9
        and t5, t4, t5
        bnez t5, skip_eliminated_slot
        nop
        addiu t6, t6, -0x1
        bnez t6, skip_eliminated_slot
        nop
        b read_character_queue
        nop
    long_queue_slot:
        lui t4, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t4, t4, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t4, t4, t2
        lbu t4, 0x0(t4)
        addu t4, t4, t9
        andi t4, t4, 0xff
        lui t5, (K76_LONG_QUEUE_ROSTER >> 16)
        ori t5, t5, (K76_LONG_QUEUE_ROSTER & 0xFFFF)
        sll t6, t2, 0x8
        addu t5, t5, t6
        addu t5, t5, t4
        lbu t9, 0x0(t5)
        b read_character_queue
        nop
    stock_icon_add_long_queue_head:
        addu t9, t9, t8
    stock_icon_wrap_long_queue_index:
        sltu t5, t9, t7
        bnez t5, read_character_queue
        nop
        b stock_icon_wrap_long_queue_index
        subu t9, t9, t7
    stock_icon_scale_active_boss:
        lw t5, 0x8(a2)
        ori t7, r0, 0xc
        bne t5, t7, restore_sprite_state
        lui t5, 0x3f20
        sw t5, 0x18(v0)
        b restore_sprite_state
        sw t5, 0x1c(v0)
    read_character_queue:
        lui t4, (TagTeam.character_queues >> 16)
        ori t4, t4, (TagTeam.character_queues & 0xFFFF)
        sll t5, t2, 0x4
        sll t6, t2, 0x3
        addu t5, t5, t6
        addu t4, t4, t5
        sll t5, t9, 0x2
        addu t4, t4, t5
        lbu t5, 0x0(t4)
        ori t6, r0, 0x1b
        beql t5, t6, stock_icon_select_default_or_boss_scale
        lbu t5, 0x3(t4)
    stock_icon_select_default_or_boss_scale:
        lui t6, 0x3f80
        ori t4, r0, 0xc
        beql t5, t4, stock_icon_load_cached_sprite
        lui t6, 0x3f20
    stock_icon_load_cached_sprite:
        sw t6, 0x8(sp)
        lui t7, ((K76TagRuntimeStorage.historical_icon_cache) >> 16)
        ori t7, t7, ((K76TagRuntimeStorage.historical_icon_cache) & 0xFFFF)
        sll t5, t2, 0x6
        subu t5, t5, t2
        sll t4, t5, 0x1
        addu t5, t5, t4
        sll t5, t5, 0x4
        addu t7, t7, t5
        sll t5, t9, 0x6
        subu t5, t5, t9
        sll t5, t5, 0x3
        addu t7, t7, t5
        addiu t8, t7, 0x80
        addiu t7, t7, 0xa8
        lh t4, 0x0(t7)
        sh t4, 0x14(v0)
        lh t4, 0xc(t7)
        sh t4, 0x16(v0)
        sh t4, 0x3c(v0)
        lw t4, 0x8(sp)
        sw t4, 0x18(v0)
        sw t4, 0x1c(v0)
        sw t8, 0x30(v0)
        sw t7, 0x44(v0)
    restore_sprite_state:
        ori t7, r0, 0x201
        sh t7, 0x24(v0)
        lw t4, 0x0(sp)
        lw t6, 0x4(sp)
        addiu sp, sp, 0x10
        jr ra
        lw t7, 0x8(a1)
    if pc() - restore_sprite_state != 0x1C {
        error "tag_roster_stock_icon_ recovered size changed"
    }

    // Call the original renderer and resume its stack return.
    stock_icon_render_resume_:
        or a0, v0, r0
        jal Global.native.enable_fighter_control_
        nop
        lw ra, 0xa8(sp)
        jr ra
        nop
        nop
    if pc() - stock_icon_render_resume_ != 0x1C {
        error "stock_icon_render_resume_ recovered size changed"
    }
}

scope K76ResidualRoutines {
    adjust_stock_icon_:
        addiu sp, sp, -0x18
        sw t4, 0x0(sp)
        sw t5, 0x4(sp)
        swc1 f2, 0x8(sp)
        swc1 f4, 0xc(sp)
        lw t4, 0x18(v0)
        lui t5, 0x3f20
        bne t4, t5, stock_icon_restore_registers
        nop
        lh t4, 0x14(v0)
        mtc1 t4, f2
        cvt.s.w f2, f2
        lui t5, 0x3e40
        mtc1 t5, f4
        mul.s f2, f2, f4
        lwc1 f4, 0x58(v0)
        add.s f4, f4, f2
        swc1 f4, 0x58(v0)
    stock_icon_restore_registers:
        lwc1 f2, 0x8(sp)
        lwc1 f4, 0xc(sp)
        lw t4, 0x0(sp)
        lw t5, 0x4(sp)
        addiu sp, sp, 0x18
        jr ra
        trunc.w.s f6, f10
    if pc() - adjust_stock_icon_ != 0x64 {
        error "adjust_stock_icon_ recovered size changed"
    }

    // Existing mode gate and shared return path.
    stock_steal_gate_:
        lui t7, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t7, VsRemixMenu.vs_mode_flag & 0xFFFF(t7)
        ori t8, r0, 0x2
        bne t7, t8, TagTeam.handle_stock_stealing_._end
        nop
        b TagTeam.handle_stock_stealing_._end
        nop
    if pc() - stock_steal_gate_ != 0x1C {
        error "stock_steal_gate_ recovered size changed"
    }

    // Existing CPU tag request control flow, including hold counter and deferred retry.
    cpu_swap_request_:
        lw t6, 0x40(s2)
        bnez t6, cpu_swap_resume_admission
        nop
        ori t7, r0, 0xdd
        beq t4, t7, cpu_swap_validate_panel_cache
        nop
        lui t6, ((K76TagSwapStorage.request_lanes + 4) >> 16)
        ori t6, t6, ((K76TagSwapStorage.request_lanes + 4) & 0xFFFF)
        addu t6, t6, s0
        lbu t7, 0x0(t6)
        beqz t7, cpu_swap_reject_request
        ori t5, r0, 0x1
        sb t5, 0x0(t6)
        j K76TagPanelCache.tag_panel_cache_lookup_port_entry
        nop
    cpu_swap_reject_request:
        j K76TagTeamSwap.clear_rejected_request
        nop
    cpu_swap_resume_admission:
        j K76TagTeamSwap.cpu_swap_continuation
        nop
    cpu_swap_validate_panel_cache:
        jal K76TagPanelCache.css_cached_panel_validation_
        nop
        beqz v0, cpu_swap_store_request_state
        nop
        lui t6, ((K76TagSwapStorage.request_lanes + 4) >> 16)
        ori t6, t6, ((K76TagSwapStorage.request_lanes + 4) & 0xFFFF)
        addu t6, t6, s0
        lbu t7, 0x0(t6)
        sltiu at, t7, 0x3
        beqz at, cpu_swap_resume_lifecycle_check
        addiu t7, t7, 0x1
        sb t7, 0x0(t6)
        j K76TagTeamSwap.next_swap_port
        nop
    cpu_swap_resume_lifecycle_check:
        j K76TagTeamSwap.swap_lifecycle_check_remaining_stock
        nop
    cpu_swap_store_request_state:
        lui t6, ((K76TagSwapStorage.request_lanes + 4) >> 16)
        ori t6, t6, ((K76TagSwapStorage.request_lanes + 4) & 0xFFFF)
        addu t6, t6, s0
        ori t7, r0, 0x1
        sb t7, 0x0(t6)
        j K76TagTeamSwap.next_swap_port
        nop
    if pc() - cpu_swap_request_ != 0xA8 {
        error "cpu_swap_request_ recovered size changed"
    }

    nop // original zero word
    retired_swap_callback_1:
        jr ra
        nop
    retired_swap_callback_2:
        jr ra
        nop

    // Read the native place and replace it with the existing nonzero per-port result override.
}
fill 0xC, 0 // original padding before native stock-steal return
scope TagTeam {
    scope handle_stock_stealing_ {
        _end:
        jr      ra
        lh      t4, 0x0014(v1)              // original line 2
    }

    scope css {
        // @ Description
        // Updates character queues after selected characters change in some way
        scope update_queue_: {
            // Runs after selecting a player with the token
            OS.patch_start(0x130030, 0x80131DB0)
            j       update_queue_._select_with_token
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            _return_select_with_token:
            lw      ra, 0x001C(sp)              // original line 1
            OS.patch_end()

            // Updates queue on costume change
            OS.patch_start(0x00136208, 0x80137F88)
            j       update_queue_._costume_change
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            _return_costume_change:
            OS.patch_end()

            // Updates queue when syncing fighter on panel
            OS.patch_start(0x1343E0, 0x80136160)
            sw      a0, 0x0014(sp)              // save a0 for later (replace nop in delay slot)
            OS.patch_end()
            OS.patch_start(0x00134468, 0x801361E8)
            j       update_queue_._fighter_sync
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            _return_fighter_sync:
            OS.patch_end()

            // Updates queue when toggling from teams to ffa
            OS.patch_start(0x1333FC, 0x8013517C)
            jal     update_queue_._toggle_to_ffa_check
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            OS.patch_end()
            OS.patch_start(0x133438, 0x801351B8)
            j       update_queue_._toggle_to_ffa
            addiu   s0, s0, 0x00BC              // original line 2
            _return_toggle_to_ffa:
            OS.patch_end()
            // Updates queue when toggling from ffa to teams
            OS.patch_start(0x133494, 0x80135214)
            jal     update_queue_._toggle_to_teams_check
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            OS.patch_end()
            OS.patch_start(0x1334B0, 0x80135230)
            lw      a0, 0x0008(s0)              // original line 2
            lw      a1, 0x004C(s0)              // original line 3
            jal     0x800E9248                  // original line 4
            or      a2, v0, r0                  // original line 5
            j       update_queue_._toggle_to_teams
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            _return_toggle_to_teams:
            OS.patch_end()

            // Updates queue when changing team
            OS.patch_start(0x1339B4, 0x80135734)
            jal     update_queue_._toggle_team_check
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            OS.patch_end()
            OS.patch_start(0x1339DC, 0x8013575C)
            j       update_queue_._toggle_team
            nop
            _return_toggle_team:
            OS.patch_end()


            _select_with_token:
            // s0 = gMnBattlePanels[held_port_id]
            // s1 = held_port_id
            // 0x0024(sp) = gMnBattlePanels[port_id]

            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            bne     t0, t1, _end_select_with_token // if not Tag Team, skip
            nop

            or      a0, s0, r0                  // a0 = gMnBattlePanels[held_port_id]
            jal     update_slot_
            or      a1, s1, r0                  // a1 = held_port_id

            _end_select_with_token:
            lw      s0, 0x0014(sp)              // original line 2
            j       _return_select_with_token
            lw      s1, 0x0018(sp)              // original line 3

            _costume_change:
            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            bne     t0, t1, _end_costume_change // if not Tag Team, skip
            nop

            or      a0, s0, r0                  // a0 = gMnBattlePanels[port_id]
            jal     update_slot_
            lw      a1, 0x0028(sp)              // a1 = port_id

            _end_costume_change:
            lw      ra, 0x001C(sp)              // original line 1
            j       _return_costume_change
            lw      s0, 0x0018(sp)              // original line 2

            _fighter_sync:
            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            bne     t0, t1, _end_fighter_sync   // if not Tag Team, skip
            nop

            or      a0, s0, r0                  // a0 = gMnBattlePanels[port_id]
            jal     update_slot_
            lw      a1, 0x0014(sp)              // a1 = port_id
            lw      ra, 0x001C(sp)              // restore ra

            _end_fighter_sync:
            lw      s0, 0x0018(sp)              // original line 1
            j       _return_fighter_sync
            addiu   sp, sp, 0x0020              // original line 2

            _toggle_to_ffa_check:
            // do original check of checking a char_id is selected
            bne     s3, a0, _end_toggle_to_ffa_check // if not Character.id.NONE, then check costumes (modified original line 1)
            nop
            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            beql    t0, t1, _toggle_to_ffa      // if Tag Team, always update costumes but skip updating selected char model
            addiu   s0, s0, 0x00BC              // need this since we branch from here instead of 0x801351B8
            // if here, then we apply the delay slot in the original beql and update ra to the branch's target address
            li      ra, 0x801351BC              // ra = target branch address in original line 1
            addiu   s1, s1, 0x0001              // original line 2

            _end_toggle_to_ffa_check:
            jr      ra
            nop

            _toggle_to_ffa:
            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            bne     t0, t1, _end_toggle_to_ffa   // if not Tag Team, skip
            nop

            addiu   a0, s0, -0x00BC             // a0 = gMnBattlePanels[port_id]
            jal     update_slot_
            or      a1, s1, r0                  // a1 = port_id

            addiu   a0, s0, -0x00BC             // a0 = gMnBattlePanels[port_id]
            or      a1, s1, r0                  // a1 = port_id
            jal     update_previous_icons_
            lli     a2, OS.FALSE                // a2 = is_teams = FALSE

            _end_toggle_to_ffa:
            j       _return_toggle_to_ffa
            addiu   s1, s1, 0x0001              // original line 1

            _toggle_to_teams_check:
            // do original check of checking a char_id is selected
            bne     s3, a0, _end_toggle_to_teams_check // if not Character.id.NONE, then check costumes (modified original line 1)
            nop
            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            beq     t0, t1, _toggle_to_teams    // if Tag Team, always update costumes but skip updating selected char model
            nop
            // if here, then we apply the delay slot in the original beql and update ra to the branch's target address
            li      ra, 0x80135248              // ra = target branch address in original line 1
            addiu   s1, s1, 0x0001              // original line 2

            _end_toggle_to_teams_check:
            jr      ra
            nop

            _toggle_to_teams:
            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            bne     t0, t1, _end_toggle_to_teams // if not Tag Team, skip
            nop

            or      a0, s0, r0                  // a0 = gMnBattlePanels[port_id]
            jal     update_slot_
            or      a1, s1, r0                  // a1 = port_id

            or      a0, s0, r0                  // a0 = gMnBattlePanels[port_id]
            or      a1, s1, r0                  // a1 = port_id
            jal     update_previous_icons_
            lli     a2, OS.TRUE                 // a2 = is_teams = TRUE

            _end_toggle_to_teams:
            j       _return_toggle_to_teams
            addiu   s1, s1, 0x0001              // original line 6

            _toggle_team_check:
            // do original check of checking a char_id is selected
            bne     a0, at, _end_toggle_team_check // if not Character.id.NONE, then check costumes (modified original line 1)
            lw      a1, 0x004C(s1)              // need this since we branch to _toggle_team
            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            beql    t0, t1, _toggle_team        // if Tag Team, always update costumes but skip updating selected char model
            lw      a0, 0x0008(s1)              // need this since we branch to _toggle_team
            // if here, then we apply the delay slot in the original beql and update ra to the branch's target address
            li      ra, 0x80135764              // ra = target branch address in original line 1

            _end_toggle_team_check:
            jr      ra
            nop

            _toggle_team:
            jal     0x800E9248                  // original line 1
            or      a2, v0, r0                  // original line 2

            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            bne     t0, t1, _end_toggle_team    // if not Tag Team, skip
            nop

            or      a0, s1, r0                  // a0 = gMnBattlePanels[port_id]
            jal     update_slot_
            or      a1, s0, r0                  // a1 = port_id

            or      a0, s1, r0                  // a0 = gMnBattlePanels[port_id]
            or      a1, s0, r0                  // a1 = port_id
            jal     update_previous_icons_
            lli     a2, OS.TRUE                 // a2 = is_teams = TRUE

            _end_toggle_team:
            j       _return_toggle_team
            nop
        }

        // @ Description
        // Updates a slot with the current selected character info
        // @ Arguments
        // a0 - gMnBattlePanels[port_id]
        // a1 - port_id
        scope update_slot_: {
            addiu   sp, sp, -0x0030             // allocate stack space
            sw      ra, 0x0028(sp)              // save registers
            sw      a0, 0x002C(sp)              // ~

            lw      t0, 0x0048(a0)              // t0 = char_id
            sw      t0, 0x001C(sp)              // save char_id
            lw      t1, 0x004C(a0)              // t1 = costume_id
            lw      t2, 0x0050(a0)              // t2 = shade_id

            li      v1, current_slot
            addu    v1, v1, a1                  // v1 = current slot address
            lbu     t3, 0x0000(v1)              // t3 = current slot

            li      at, character_queues
            sll     t4, a1, 0x0004              // t4 = port_id * 0x10
            sll     t5, a1, 0x0003              // t5 = port_id * 0x08
            addu    t4, t4, t5                  // t4 = offset to queue for port
            addu    at, at, t4                  // at = character queue for port
            sll     t4, t3, 0x0002              // t4 = offset to slot
            addu    at, at, t4                  // at = address of current slot

            sb      t0, 0x0000(at)              // set char_id
            sb      t1, 0x0001(at)              // set costume_id
            sb      t2, 0x0002(at)              // set shade_id

            lli     t4, Character.id.NONE
            beq     t0, t4, _end                // if no char, skip
            lli     t4, Character.id.SONIC
            bne     t0, t4, _update_icon_cache  // if not Sonic, skip
            li      t4, Sonic.classic_table     // yes, delay slot
            addu    t4, t4, a1                  // t4 = px is_classic
            lbu     t4, 0x0000(t4)              // t4 = is_classic
            sb      t4, 0x0003(at)              // update is_classic

            _update_icon_cache:
            // Now, cache the stock icon and palette
            li at, K76TagRuntimeStorage.historical_icon_cache // K76 existing icon-cache storage
            lli     t4, ICON_CACHE_PORT_SIZE    // t4 = ICON_CACHE_PORT_SIZE
            multu   t4, a1                      // mflo = ICON_CACHE_PORT_SIZE * port_id
            mflo    t5                          // t5 = offset to icon cache slots for port
            lli     t4, ICON_CACHE_SLOT_SIZE    // t4 = ICON_CACHE_SLOT_SIZE
            multu   t4, t3                      // mflo = offset to icon cache slot
            mflo    t4                          // t4 = offset to icon cache slot within block
            addu    t4, t5, t4                  // t4 = offset to icon cache slot
            addu    a1, at, t4                  // a1 = address of icon cache
            sw      a1, 0x0020(sp)              // save address of icon cache
            addiu   t4, a1, ICON_IMAGE_CHUNK_OFFSET // t4 = address of image chunk

            lw      t0, 0x0008(a0)              // t0 = player object
            lw      t0, 0x0084(t0)              // t0 = player struct
            lw      t0, 0x09C8(t0)              // t0 = attributes struct
            lw      t8, 0x0340(t0)              // t8 = ftSprites struct address
            lw      t0, 0x0000(t8)              // t0 = stock icon footer address
            lw      t0, 0x0034(t0)              // t0 = stock icon address
            lw      t1, 0x0000(t0)              // t1 = dimensions
            sw      t1, 0x0000(t4)              // save dimensions
            lw      t1, 0x0004(t0)              // t1 = ?
            sw      t1, 0x0004(t4)              // save ?
            sw      a1, 0x0008(t4)              // save pointer to texture
            lw      t1, 0x000C(t0)              // t1 = ?
            sw      t1, 0x000C(t4)              // save ?
            lw      a0, 0x0008(t0)              // a0 = stock icon texture address
            sw      t8, 0x0024(sp)              // save ftSprites struct address
            jal     0x80035430                  // bcopy - copy from a0 to a1, size a2
            lli     a2, ICON_TEXTURE_SIZE       // a2 = size of stock icon texture

            lw      t8, 0x0024(sp)              // t8 = ftSprites struct address
            lw      t0, 0x0004(t8)              // t0 = palette array for stock icon
            lw      a0, 0x002C(sp)              // a0 = gMnBattlePanels[port_id]
            lw      t1, 0x004C(a0)              // t1 = costume_id
            sll     t1, t1, 0x0002              // t1 = offset to palette
            addu    t0, t0, t1                  // t0 = address of palette pointer
            lw      a0, 0x0000(t0)              // a0 = address of palette
            lw      a1, 0x0020(sp)              // a1 = address of icon cache
            addiu   a1, a1, ICON_PALETTE_OFFSET // a1 = address of icon cache palette
            jal     0x80035430                  // bcopy - copy from a0 to a1, size a2
            lli     a2, ICON_PALETTE_SIZE       // a2 = size of stock icon palette

            // Find costume array in Character.default_costume.table for this char_id
            // Loop from 0 to 6 over the costume_ids in the array and bcopy the palettes
            li      at, Character.default_costume.table
            lw      t0, 0x001C(sp)              // t0 = char_id
            sll     t1, t0, 0x0003              // t1 = offset to default_costume array
            addu    at, at, t1                  // at = default_costume array
            lw      a1, 0x0020(sp)              // a1 = address of icon cache
            addiu   a1, a1, ICON_DEFAULT_PALETTES_OFFSET // a1 = address of first costume palette
            lli     t0, 0x0000                  // t0 = loop counter

            _loop:
            sw      t0, 0x0014(sp)              // save loop counter
            sw      at, 0x0018(sp)              // save default_costume array
            sw      a1, 0x0020(sp)              // save address of first costume palette
            lw      t8, 0x0024(sp)              // t8 = ftSprites struct address
            lw      t0, 0x0004(t8)              // t0 = palette array for stock icon
            lbu     t1, 0x0000(at)              // t1 = costume_id
            sll     t1, t1, 0x0002              // t1 = offset to palette
            addu    t0, t0, t1                  // t0 = address of palette pointer
            lw      a0, 0x0000(t0)              // a0 = address of palette
            jal     0x80035430                  // bcopy - copy from a0 to a1, size a2
            lli     a2, ICON_PALETTE_SIZE       // a2 = size of stock icon palette
            lw      t0, 0x0014(sp)              // t0 = loop counter
            sltiu   t1, t0, 0x0006              // t1 = 1 if we aren't done looping
            beqz    t1, _yellow_costume         // if done looping, break out of loop
            lw      at, 0x0018(sp)              // at = default_costume address
            addiu   at, at, 0x0001              // at = next default_costume address
            lw      a1, 0x0020(sp)              // a1 = address of costume palette
            addiu   a1, a1, ICON_PALETTE_SIZE   // a1 = next costume palette address
            b       _loop
            addiu   t0, t0, 0x0001              // increment loop counter

            // Then find costume_id for yellow team last
            _yellow_costume:
            li      at, Teams.new_costume_table
            lw      t0, 0x001C(sp)              // t0 = char_id
            addu    at, at, t0                  // at = address of yellow team costume
            lbu     t1, 0x0000(at)              // t1 = costume_id, yellow team
            sll     t1, t1, 0x0002              // t1 = offset to palette
            lw      t8, 0x0024(sp)              // t8 = ftSprites struct address
            lw      t0, 0x0004(t8)              // t0 = palette array for stock icon
            addu    t0, t0, t1                  // t0 = address of palette pointer
            lw      a0, 0x0000(t0)              // a0 = address of palette
            lw      a1, 0x0020(sp)              // a1 = address of costume palette
            addiu   a1, a1, ICON_PALETTE_SIZE   // a1 = next costume palette address
            jal     0x80035430                  // bcopy - copy from a0 to a1, size a2
            lli     a2, ICON_PALETTE_SIZE       // a2 = size of stock icon palette

            _end:
            lw      ra, 0x0028(sp)              // restore ra
            jr      ra
            addiu   sp, sp, 0x0030              // deallocate stack space
        }

        // @ Description
        // Updates previously selected slots' icons
        // @ Arguments
        // a0 - gMnBattlePanels[port_id]
        // a1 - port_id
        // a2 - is_teams
        scope update_previous_icons_: {
            addiu   sp, sp, -0x0030             // allocate stack space
            sw      ra, 0x0004(sp)              // save registers
            sw      a0, 0x0008(sp)              // ~
            sw      a1, 0x000C(sp)              // ~
            sw      a2, 0x0010(sp)              // ~

            li      v1, current_slot
            addu    v1, v1, a1                  // v1 = current slot address
            lbu     v1, 0x0000(v1)              // v1 = current slot
            sw      v1, 0x0014(sp)              // save current slot
            lli     t7, 0x0000                  // t7 = first slot
            _loop:
            beq     v1, t7, _end                // if at current slot, skip
            sw      t7, 0x0018(sp)              // save slot

            li      at, character_queues
            sll     t4, a1, 0x0004              // t4 = port_id * 0x10
            sll     t5, a1, 0x0003              // t5 = port_id * 0x08
            addu    t4, t4, t5                  // t4 = offset to queue for port
            addu    at, at, t4                  // at = character queue for port
            sll     t4, t7, 0x0002              // t4 = offset to slot
            addu    at, at, t4                  // at = address of current slot
            lbu     t0, 0x0000(at)              // t0 = char_id

            addiu   t2, r0, -0x0004             // t2 = default costume_id index minus 4
            bnezl   a2, pc() + 8                // if teams, use team as costume_id index
            lw      t2, 0x0040(a0)              // t2 = team_index
            lli     t3, 0x0003                  // t3 = yellow team index
            beq     t2, t3, _get_yellow_costume // if yellow team, use custom logic
            addiu   t2, t2, 0x0004              // t2 = costume_id index
            li      t4, Character.default_costume.table
            sll     t3, t0, 0x0003              // t3 = offset to default costume array
            addu    t4, t4, t3                  // t4 = default costume array
            b       _set_palette
            addu    t4, t4, t2                  // t4 = address of costume_id

            _get_yellow_costume:
            li      t4, Teams.new_costume_table
            addu    t4, t4, t0                  // t4 = address of costume_id

            _set_palette:
            lbu     t1, 0x0000(t4)              // t1 = costume_id
            bnezl   a2, _shade_adjust           // if teams, costume_id is good but need to adjust shade
            sb      t1, 0x0001(at)              // set costume_id

            // in FFA, shade is 0 and we need to adjust costume if a previous port has the same char_id
            sb      r0, 0x0002(at)              // set shade
            lli     t5, 0x0000                  // t5 = loop counter
            or      a2, at, r0                  // a2 = current slot address
            _ffa_loop:
            beql    t5, a1, _icons              // if we've reached our port, use the costume
            sb      t1, 0x0001(at)              // set costume_id
            lbu     a0, -0x0018(a2)             // a0 = previous port's char_id
            bne     a0, t0, _ffa_next           // if not the same char_id, skip
            addiu   t5, t5, 0x0001              // increment loop counter

            addiu   t4, t4, 0x0001              // t4 = address of next costume_id
            addiu   t2, t2, 0x0001              // t2 = next costume_id

            _ffa_next:
            addiu   a2, a2, -0x0018             // at = previous port's slot
            b       _ffa_loop
            lbu     t1, 0x0000(t4)              // t1 = costume_id

            _shade_adjust:
            // in Teams, we need to adjust shade if a teammate in a previous port has the same char_id
            lli     t5, 0x0000                  // t5 = loop counter
            lli     t1, 0x0000                  // t1 = shade to use
            or      a2, at, r0                  // a2 = current slot address
            lw      t6, 0x0040(a0)              // t6 = team index

            _teams_loop:
            beql    t5, a1, _icons              // if we've reached our port, use the shade
            sb      t1, 0x0002(at)              // set shade
            lbu     t4, -0x0018(a2)             // t4 = previous port's char_id
            addiu   t5, t5, 0x0001              // increment loop counter
            bne     t4, t0, _teams_next         // if not the same char_id, skip
            addiu   a0, a0, -0x00BC             // a0 = previous port's panel struct

            lw      t4, 0x0040(a0)              // t4 = previous port's team index
            beql    t4, t6, _teams_next         // if the same team, increment shade
            addiu   t1, t1, 0x0001              // t1 = next shade

            _teams_next:
            b       _teams_loop
            addiu   a2, a2, -0x0018             // a2 = previous port's slot

            _icons:
            li at, K76TagRuntimeStorage.historical_icon_cache // K76 existing icon-cache storage
            lli     t4, ICON_CACHE_PORT_SIZE    // t4 = ICON_CACHE_PORT_SIZE
            multu   t4, a1                      // mflo = ICON_CACHE_PORT_SIZE * port_id
            mflo    t5                          // t5 = offset to icon cache slots for port
            lli     t4, ICON_CACHE_SLOT_SIZE    // t4 = ICON_CACHE_SLOT_SIZE
            multu   t4, t7                      // mflo = offset to icon cache slot
            mflo    t4                          // t4 = offset to icon cache slot within block
            addu    t4, t5, t4                  // t4 = offset to icon cache slot
            addu    a1, at, t4                  // a1 = address of icon cache
            addiu   a0, a1, ICON_DEFAULT_PALETTES_OFFSET // a0 = address of palettes
            lli     t4, ICON_PALETTE_SIZE       // t4 = palette size
            multu   t4, t2                      // mflo = offset to palette to copy
            mflo    t4                          // t4 = offset to palette to copy
            addu    a0, a0, t4                  // a0 = address of palette to copy
            addiu   a1, a1, ICON_PALETTE_OFFSET // a1 = address of palette used for display
            jal     0x80035430                  // bcopy - copy from a0 to a1, size a2
            lli     a2, ICON_PALETTE_SIZE       // a2 = size of stock icon palette

            lw      a0, 0x0008(sp)              // a0 = gMnBattlePanels[port_id]
            lw      a1, 0x000C(sp)              // a1 = port_id
            lw      a2, 0x0010(sp)              // a2 = is_teams
            lw      v1, 0x0014(sp)              // v1 = current slot
            lw      t7, 0x0018(sp)              // t7 = slot
            b       _loop
            addiu   t7, t7, 0x0001              // increment slot

            _end:
            lw      ra, 0x0004(sp)              // restore ra
            jr      ra
            addiu   sp, sp, 0x0030              // deallocate stack space
        }

        // @ Description
        // Gets the stock count for the given port
        // @ Arguments
        // a0 - port_id
        // @ Returns
        // v0 - stock count
        scope get_stock_count_: {
            addiu   sp, sp, -0x0010             // allocate stack space
            sw      t0, 0x0004(sp)              // save registers
            sw      t1, 0x0008(sp)              // ~
            sw      t2, 0x000C(sp)              // ~

            OS.read_word(0x8013BD80, v0)        // v0 = stocks

            li      t0, StockMode.stockmode_table
            sll     t1, a0, 0x0002              // t1 = offset to stock mode for panel
            addu    t0, t0, t1                  // t0 = address of stock mode for panel
            lw      t0, 0x0000(t0)              // t0 = stock mode
            beqz t0, _clamp_stock_count
            lli     t1, StockMode.mode.LAST
            li      t2, StockMode.stock_count_table // t2 = table with stock count
            beq t0, t1, _clamp_stock_count
            addu    t0, t2, a0                  // a2 = address of stock count
            lbu     t0, 0x0000(t0)              // t0 = stock count
            sltu    t2, v0, t0                  // t2 = 1 if manual stock count is too high
            beqzl t2, _clamp_stock_count
            or      v0, t0, r0                  // v0 = stock count

            _clamp_stock_count:
            sltiu t2, v0, 6
            bnez t2, _end
            nop
            ori v0, r0, 5
            _end:
            lw      t0, 0x0004(sp)              // restore registers
            lw      t1, 0x0008(sp)              // ~
            lw      t2, 0x000C(sp)              // ~
            jr      ra
            addiu   sp, sp, 0x0010              // deallocate stack space
        }

        // @ Description
        // Moves the current_slot up 1
        // @ Arguments
        // a0 - port_id
        scope move_to_next_slot_: {
            addiu   sp, sp, -0x0010             // allocate stack space
            sw      ra, 0x0004(sp)              // save registers
            sw      a0, 0x0008(sp)              // ~

            jal     get_stock_count_            // v0 = stocks
            nop

            lw      a0, 0x0008(sp)              // a0 = port_id
            li      at, current_slot
            addu    at, at, a0                  // v1 = current slot address
            lbu     t3, 0x0000(at)              // t3 = current slot

            beq     t3, v0, _end                // if on the last slot, skip incrementing slot
            sltu    t7, t3, v0                  // t7 = 1 if we're good to increment
            beqzl   t7, pc() + 8                // if we're past the last slot, set to last slot
            addiu   t3, v0, -0x0001             // t3 = last slot minus 1 (next line increments)
            addiu   t3, t3, 0x0001              // t3 = next slot
            sb      t3, 0x0000(at)              // update current slot

            _end:
            lw      ra, 0x0004(sp)              // restore registers
            jr      ra
            addiu   sp, sp, 0x0010              // deallocate stack space
        }

        // @ Description
        // Moves the current_slot up 1 when picking up the token
        scope move_to_next_slot_on_pickup: {
            OS.patch_start(0x1358BC, 0x8013763C)
            jal     move_to_next_slot_on_pickup
            addu    v0, v1, t6
            OS.patch_end()

            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            lli     t3, VsRemixMenu.mode.TAG_TEAM
            bne     t0, t3, _end                // if not Tag Team, skip
            lw      t0, 0x005C(v0)              // t0 = is_recalling
            bnez    t0, _end                    // if recalling, skip
            nop

            addiu   sp, sp, -0x0010             // allocate stack space
            sw      ra, 0x0004(sp)              // save registers
            sw      a0, 0x0008(sp)              // ~
            sw      v0, 0x000C(sp)              // ~

            jal     move_to_next_slot_
            or      a0, a1, r0                  // a0 = port_id

            lw      ra, 0x0004(sp)              // restore registers
            lw      a0, 0x0008(sp)              // ~
            lw      v0, 0x000C(sp)              // ~
            addiu   sp, sp, 0x0010              // deallocate stack space

            _end:
            jr      ra
            sw      a0, 0x007C(v0)              // original line 2
        }

        // @ Description
        // Checks for B button press when holding a token and removes the current slot's selection and moves back a slot
        // Also checks for A button press for recalling token
        // Runs after checking for B button press recall
        scope clear_slot_and_go_to_previous_slot_: {
            OS.patch_start(0x136920, 0x801386A0)
            j       clear_slot_and_go_to_previous_slot_
            lw      a1, 0x0028(sp)              // original line 1 - a1 = port_id
            _return:
            OS.patch_end()

            // t6 = panel info

            OS.read_word(VsRemixMenu.vs_mode_flag, v1) // v1 = vs_mode_flag
            lli     t4, VsRemixMenu.mode.TAG_TEAM
            bne     v1, t4, _end                // if not Tag Team, skip
            sw      t6, 0x002C(sp)              // save register
            lw      t4, 0x0024(sp)              // t4 = controller
            lhu     v1, 0x0002(t4)              // v1 = pressed button mask
            andi    t5, v1, Joypad.A            // t5 = 0 if A not pressed
            bnez    t5, _check_recall_with_a    // if A pressed, do recall check
            andi    t5, v1, Joypad.B            // t5 = 0 if B not pressed
            beqz    t5, _end                    // if B not pressed, skip
            lw      t4, 0x0080(t6)              // t4 = held port, or -1 if not holding
            bltz    t4, _end                    // if not holding a token, skip
            lli     t0, 0x00BC                  // t0 = size of player struct

            // if here, holding a token
            // need to make sure held token's panel is not disabled
            multu   t0, t4
            mflo    t0
            li      at, CharacterSelect.CSS_PLAYER_STRUCT
            addu    at, at, t0                  // at = held token css struct
            lw      t0, 0x0084(at)              // t0 = player type (0 - HMN, 1 - CPU, 2 - N/A)
            sltiu   t0, t0, 0x0002              // t0 = 1 if HMN or CPU
            beqz    t0, _end                    // if panel is disabled, skip
            nop

            li      t0, current_slot
            addu    t0, t0, t4                  // t0 = address of current slot
            lbu     t5, 0x0000(t0)              // t5 = current slot
            addiu   v1, t5, -0x0001             // v1 = previous slot
            bnezl   t5, _clear_slot             // if not at the first slot, decrement and clear
            sb      v1, 0x0000(t0)              // update current slot

            b       _end                        // if on first slot, no need to clear
            nop

            _clear_slot:
            sw      at, 0x0024(sp)              // save gMnBattlePanels[held_port_id]
            lui     v1, 0x1C00                  // v1 = 0x1C000000 = default slot value
            sll     at, t4, 0x0003              // at = held_token_id * 0x08
            sll     t0, t4, 0x0004              // t0 = held_token_id * 0x10
            addu    at, at, t0                  // at = held_token_id * 0x18 = offset to character queue
            li      t0, character_queues
            addu    t0, t0, at                  // t0 = character queue
            sll     at, t5, 0x0002              // at = offset to character slot
            addu    t0, t0, at                  // t0 = character slot
            sw      v1, 0x0000(t0)              // clear character slot

            lw      a0, 0x0024(sp)              // a0 = gMnBattlePanels[held_port_id]
            jal     update_slot_
            or      a1, t4, r0                  // a1 = held_port_id

            jal     FGM.play_                   // play sfx
            lli     a0, FGM.menu.CONFIRM

            _end:
            lw      t6, 0x002C(sp)              // restore registers
            lw      a1, 0x0028(sp)              // ~
            j       _return
            lw      v0, 0x005C(t6)              // original line 2

            _check_recall_with_a:
            jal     check_recall_with_a_
            or      a0, t6, r0                  // a0 = panel info
            b       _end
            nop
        }

        // @ Description
        // Checks if we can recall the token and recalls and advances the slot if so
        // @ Arguments
        // a0 - panel info
        // a1 - port_id
        scope check_recall_with_a_: {
            addiu   sp, sp, -0x0010             // allocate stack space
            sw      ra, 0x0004(sp)              // save registers
            sw      a0, 0x0008(sp)              // ~
            sw      a1, 0x000C(sp)              // ~

            jal     0x80137F9C                  // mnIsHumanWithCharacterSelected(port_id)
            lw      a0, 0x000C(sp)              // a0 = port_id
            beqz    v0, _end                    // skip if not a human with a character selected
            lw      a0, 0x0008(sp)              // a0 = panel info
            lw      t0, 0x0054(a0)              // t0 = cursor state (0 if pointer, 1 if holding, 2 if not holding)
            lli     t1, 0x0002                  // t1 = not holding token state (happens when over portraits only)
            bne     t0, t1, _end                // if not hovering portraits with no token, skip
            lw      t0, 0x0060(a0)              // t0 = min_frames_elapsed_until_recall
            OS.read_word(0x8013BDCC, t1)        // t1 = frames elapsed
            slt     t0, t1, t0                  // t0 = 1 if just placed
            bnez    t0, _end                    // skip if just placed
            nop
            jal     move_to_next_slot_          // go to next slot
            lw      a0, 0x000C(sp)              // a0 = port_id
            jal     0x80137FF8                  // mnRecallToken(port_id)
            lw      a0, 0x000C(sp)              // a0 = port_id

            _end:
            lw      ra, 0x0004(sp)              // restore registers
            jr      ra
            addiu   sp, sp, 0x0010              // deallocate stack space
        }

        // @ Description
        // Adjusts current_slot for any ports with it set above the stock count when stock count changes
        scope adjust_current_slot_on_stock_count_change_: {
            OS.patch_start(0x132418, 0x80134198)
            j       adjust_current_slot_on_stock_count_change_
            addiu   sp, sp, -0x0038             // original line 1
            _return:
            lui     a0, 0x8014                  // original line 3
            lw      a0, 0xBD78(a0)              // original line 4
            nop
            OS.patch_end()

            sw      a0, 0x0038(sp)              // original line 2
            sw      ra, 0x0034(sp)              // original line 5

            // a0 - stock count

            j K76NativeHudCamera.br_native_css_gate_
            nop
            resume_tag_stock_picker_clamp:
            lli     t3, VsRemixMenu.mode.TAG_TEAM
            bne     t0, t3, _end                // if not Tag Team, skip
            nop
            include "Unified/Gameplay/TagTeam/StockPickerBounds.asm"
            ori t0, r0, 0
            li at, current_slot
            li t8, character_queues
            _loop:
            addu    t1, at, t0                  // t1 = current_slot address
            lbu     t3, 0x0000(t1)              // t3 = current slot
            sw      t3, 0x001C(sp)              // save current slot
            sltu    t2, t3, a0                  // t2 = 1 if we're not on a too high slot
            bnez    t2, _next                   // if we're not on a too high slot, skip
            lui     t2, 0x1C00                  // t2 = 0x1C000000 = default slot value

            sb      a0, 0x0000(t1)              // update current slot to stock count
            _inner_loop:
            beq     a0, t3, _next               // skip if we're on the max slot
            sll     t1, t3, 0x0002              // t1 = offset to slot to be cleared
            addu    t1, t8, t1                  // t1 = slot to be cleared
            sw      t2, 0x0000(t1)              // clear slot
            addiu   t3, t3, -0x0001             // t3 = previous slot
            bne     t3, a0, _inner_loop         // loop until we've reached the new current slot
            nop

            _next:
            sw      at, 0x0010(sp)              // save registers
            sw      t0, 0x0014(sp)              // ~
            sw      t8, 0x0018(sp)              // ~

            addu    t1, at, t0                  // t1 = current_slot address
            lbu     t3, 0x0000(t1)              // t3 = current slot
            lw      a0, 0x001C(sp)              // a0 = previous current slot value
            sltu    a0, t3, a0                  // a0 = 1 if the slot went down
            beqz    a0, _next_check_loop        // if the slot didn't go down, don't sync
            nop

            jal     0x80136128                  // mnBattleSyncFighterDisplay()
            or      a0, t0, r0                  // a0 = port

            _next_check_loop:
            lw      a0, 0x0038(sp)              // a0 = stock count
            lw      at, 0x0010(sp)              // load registers
            lw      t0, 0x0014(sp)              // ~
            lw      t8, 0x0018(sp)              // ~

            sltiu   t2, t0, 0x0003              // t2 = 1 if more to loop over
            addiu   t8, t8, 0x0018              // t8 = next character queue
            bnez    t2, _loop                   // loop over all ports
            addiu   t0, t0, 0x0001              // t0 = next port

            _end:
            j       _return
            nop
        }

        // @ Description
        // Prevent start without all slots filled in
        scope prevent_start_with_empty_slots_: {
            addiu   sp, sp, -0x0010             // allocate stack space
            sw      ra, 0x0004(sp)              // save registers

            // Loop over each panel and ensure it's enabled
            // Then loop over that port's character queues to make sure none are NONE, up to stock count
            li      at, CharacterSelect.CSS_PLAYER_STRUCT // at = css player struct
            li      t8, 0x0000                  // t8 = port_id
            li      t7, character_queues
            lli     t5, Character.id.NONE

            _loop:
            lw      t0, 0x0084(at)              // t0 = player type (0 - HMN, 1 - CPU, 2 - N/A)
            lli     t1, 0x0002                  // t1 = 2 = N/A
            beq     t0, t1, _next               // if N/A, skip
            nop

            addiu   sp, sp, -0x0010             // allocate stack space
            sw      ra, 0x0004(sp)              // save registers
            sw      a0, 0x0008(sp)              // ~
            sw      v0, 0x000C(sp)              // ~

            jal     get_stock_count_
            or      a0, t8, r0                  // a0 = port_id
            or      t6, v0, r0                  // t6 = stocks

            lw      ra, 0x0004(sp)              // restore registers
            lw      a0, 0x0008(sp)              // ~
            lw      v0, 0x000C(sp)              // ~
            addiu   sp, sp, 0x0010              // deallocate stack space

            sll     t6, t6, 0x0002              // t6 = offset to last slot
            addu    t0, t7, t6                  // t0 = last slot

            // We can trust that if the last slot is set, they all are
            lbu     t0, 0x0000(t0)              // t0 = last slot's char_id
            beql    t0, t5, _end                // if not set, exit with FALSE
            lli     v1, OS.FALSE                // v1 = FALSE

            _next:
            addiu   at, at, 0x00BC              // at = next css player struct
            addiu   t8, t8, 0x0001              // t8 = next port_id
            sltiu   t0, t8, 0x0004              // t0 = 1 if more to loop over
            bnez    t0, _loop                   // loop over all css player structs
            addiu   t7, t7, 0x0018              // at = next character_queue

            _end:
            lw      ra, 0x0004(sp)              // load registers
            jr      ra
            addiu   sp, sp, 0x0010              // deallocate stack space
        }

        // @ Description
        // Updates the stock icons above each panel
        // @ Arguments
        // a0 - icon object
        scope slot_icon_update_routine_: {
            lw      at, 0x0084(a0)              // at = css player struct
            lli     t1, 0x0001                  // t1 = 1 = hide
            lw      t0, 0x0084(at)              // t0 = player type (0 - HMN, 1 - CPU, 2 - N/A)
            sltiu   t0, t0, 0x0002              // t0 = 0 if N/A
            beqzl   t0, _end                    // if disabled, hide completely
            sw      t1, 0x007C(a0)              // hide
            sw      r0, 0x007C(a0)              // otherwise ensure it's shown

            // if here, not disabled, so hide any past stock value and set any icons that should be set
            addiu   sp, sp, -0x0010             // allocate stack space
            sw      ra, 0x0004(sp)              // save registers
            sw      a0, 0x0008(sp)              // ~

            jal     get_stock_count_
            lw      a0, 0x0050(a0)              // a0 = port_id

            lw      ra, 0x0004(sp)              // restore registers
            lw      a0, 0x0008(sp)              // ~
            addiu   sp, sp, 0x0010              // deallocate stack space

            lw      t1, 0x0074(a0)              // t1 = first icon image struct
            lli     t2, 0x0202                  // t2 = display on
            addiu   t3, r0, -0x0001             // t3 = icon index, minus 1
            _loop:
            slt     t4, t3, v0                  // t4 = 1 if still displayed
            beqzl   t4, pc() + 8                // if not still displayed, turn display off
            lli     t2, 0x0205                  // t2 = display off
            sh      t2, 0x0064(t1)              // update display

            lw      t7, 0x0068(a0)              // t7 = character queue
            addiu   t3, t3, 0x0001              // increment icon index
            sll     t5, t3, 0x0002              // t5 = offset to slot
            addu    t7, t7, t5                  // t7 = character slot
            lbu     t5, 0x0000(t7)              // t5 = char_id
            lui     t6, 0x3F80                  // t6 = 1.0F = default scale
            lli     t7, Character.id.NONE
            beql    t5, t7, _use_default        // if no character set, use default icon
            lw      t5, 0x0060(a0)              // t5 = default palette address
            lli     t7, Character.id.BOSS
            beql    t5, t7, pc() + 8            // if Master Hand, use smaller scale
            lui     t6, 0x3F20                  // t6 = 0.625F

            lw      t8, 0x0054(t1)              // t8 = icon cache
            addiu   t5, t8, ICON_PALETTE_OFFSET // t5 = cache palette address
            b       _set_icon
            addiu   t7, t8, ICON_IMAGE_CHUNK_OFFSET // t7 = cache image chunk address

            _use_default:
            lw      t7, 0x0064(a0)              // t7 = default image chunk address

            _set_icon:
            sw      t5, 0x0030(t1)              // set palette
            sw      t7, 0x0044(t1)              // set image chunk
            lh      t5, 0x0000(t7)              // t5 = width
            sh      t5, 0x0014(t1)              // set width
            lh      t5, 0x000C(t7)              // t5 = effective height
            sh      t5, 0x0016(t1)              // set height
            sh      t5, 0x003C(t1)              // set effective height
            sw      t6, 0x0018(t1)              // set scale x
            sw      t6, 0x001C(t1)              // set scale y

            lw      t1, 0x0008(t1)              // t1 = next icon image struct
            bnez    t1, _loop                   // loop over all icons
            nop

            _end:
            jr      ra
            nop
        }

        // @ Description
        // Makes token pickup faster to make things less clunky
        scope speed_up_token_pickup_: {
            OS.patch_start(0x135488, 0x80137208)
            jal     speed_up_token_pickup_
            addiu   v0, r0, 0x0001              // original line 2
            OS.patch_end()

            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            bne     t0, t1, _end                // if not Tag Team, skip
            lli     t3, 0x001E                  // t3 = original frames to wait before pickup

            lli     t3, 0x0002                  // t3 = frames to wait before pickup - FAST

            _end:
            jr      ra
            addu    t3, t2, t3                  // original line 1, modified to addu
        }

        // @ Description
        // Runs after CharacterSelect.setup_ and sets up Tag Team slot indicators
        scope setup_: {
            addiu   sp, sp, -0x0030             // allocate stack space
            sw      ra, 0x0004(sp)              // save registers

            OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
            lli     t1, VsRemixMenu.mode.TAG_TEAM
            bne     t0, t1, _end                // if not Tag Team, skip
            nop

            Render.load_file(0x0019, file_0019_pointer) // load file with stock icon image used on 1p CSS into file_0019_pointer

            li      at, CharacterSelect.CSS_PLAYER_STRUCT // at = css player struct
            li      t7, character_queues
            li t8, K76TagRuntimeStorage.historical_icon_cache // K76 existing icon-cache storage
            sw      r0, 0x0018(sp)              // store port_id

            lui     s2, 0x42EA                  // s2 = y = 117
            sw      s2, 0x0008(sp)              // save y

            _loop:
            sw      at, 0x000C(sp)              // save css player struct address
            sw      t7, 0x002C(sp)              // save character_queues address
            sw      t8, 0x0028(sp)              // save icon_cache address
            lw      t0, 0x0018(at)              // t0 = panel object
            lw      t1, 0x0074(t0)              // t1 = panel image struct

            lli     a0, 0x1C                    // room
            lli     a1, 0x10                    // group
            OS.read_word(file_0019_pointer, a2)
            addiu   a2, a2, 0x0080              // a2 = image footer address
            li      a3, slot_icon_update_routine_ // routine
            lwc1    f0, 0x0058(t1)              // f0 = panel x
            lui     t2, 0x40A0                  // t2 = left padding (5)
            mtc1    t2, f2                      // f2 = left padding
            add.s   f0, f0, f2                  // f0 = ulx
            mfc1    s1, f0                      // s1 = ulx
            sw      s1, 0x0010(sp)              // save ulx
            lw      s2, 0x0008(sp)              // uly
            lbu     t1, 0x000C(at)              // t1 = team
            addiu   s3, r0, -0x0001             // color (WHITE)
            lli     s4, 0x00FF                  // shadow (BLACK)
            jal     Render.draw_texture_
            lui     s5, 0x3F80                  // scale

            lw      at, 0x000C(sp)              // at = css player struct address
            sw      at, 0x0084(v0)              // store in object
            lw      t7, 0x002C(sp)              // t7 = character_queues address
            sw      t7, 0x0068(v0)              // store in object
            lw      t0, 0x0074(v0)              // t0 = image struct
            lw      t8, 0x0028(sp)              // t8 = icon_cache address
            sw      t8, 0x0054(t0)              // store in image struct
            lw      t1, 0x0030(t0)              // t1 = palette address
            lw      t2, 0x0044(t0)              // t2 = texture chunk address
            sw      t1, 0x0060(v0)              // save default palette address
            sw      t2, 0x0064(v0)              // save default texture chunk address
            lw      t0, 0x0018(sp)              // t0 = port_id
            sw      t0, 0x0050(v0)              // save port_id

            or      a0, r0, v0                  // a0 = object
            sw      r0, 0x0014(sp)              // initialize loop counter

            _inner_loop:
            OS.read_word(file_0019_pointer, a1)
            addiu   a1, a1, 0x0080              // a1 = image footer address
            jal     Render.TEXTURE_INIT_        // v0 = RAM address of texture struct
            addiu   sp, sp, -0x0030             // allocate stack space for TEXTURE_INIT_
            addiu   sp, sp, 0x0030              // restore stack space

            lw      t0, 0x000C(v0)              // t0 = previous icon
            lwc1    f0, 0x0058(t0)              // f0 = previous x
            lui     t2, 0x4120                  // t2 = left padding (10)
            mtc1    t2, f2                      // f2 = left padding
            add.s   f0, f0, f2                  // f0 = ulx
            swc1    f0, 0x0058(v0)              // set x
            lw      t1, 0x005C(t0)              // t1 = y
            sw      t1, 0x005C(v0)              // set y
            sw      r0, 0x0068(v0)              // for some reason this isn't zero'd out, but needs to be when we toggle off the icons
            lw      t0, 0x0054(t0)              // t0 = previous icon_cache slot
            addiu   t0, t0, ICON_CACHE_SLOT_SIZE // t0 = icon_cache slot
            sw      t0, 0x0054(v0)              // save icon_cache slot
            lli     t0, 0x0201                  // t0 = flags
            sh      t0, 0x0024(v0)              // set flags

            lw      t0, 0x0014(sp)              // t0 = loop counter
            addiu   t0, t0, 0x0001              // t0++
            sltiu   t1, t0, 0x0005              // t1 = 1 if we should continue looping
            sw      t0, 0x0014(sp)              // update loop counter
            bnez    t1, _inner_loop             // loop until 6 stock icons created
            lw      a0, 0x0004(v0)              // a0 = object

            jal     slot_icon_update_routine_   // update before first render
            nop

            lw      at, 0x000C(sp)              // at = css player struct address
            lw      t7, 0x002C(sp)              // t7 = character_queues address
            lw      t8, 0x0028(sp)              // t8 = icon_cache address

            _next:
            lw      t0, 0x0018(sp)              // t0 = port_id
            addiu   t1, t0, 0x0001              // t1 = next port_id
            addiu   at, at, 0x00BC              // at = next css player struct
            addiu   t7, t7, 0x0018              // at = next character_queue
            addiu   t8, t8, ICON_CACHE_PORT_SIZE // at = next icon_cache
            li      t0, CharacterSelect.CSS_PLAYER_STRUCT + (0xBC * 4)
            bne     at, t0, _loop               // loop over all css player structs
            sw      t1, 0x0018(sp)              // save port_id


            _end:
            lw      ra, 0x0004(sp)              // restore registers
            jr      ra
            addiu   sp, sp, 0x0030              // deallocate stack space
        }

        file_0019_pointer:
        dw 0
    }


    // K76 exact recovery of reserve healing and deferred damage restoration.
    // The original source placement and queue-state ownership are not yet fully
    // recovered. The declarations below identify the existing K76 storage,
    // not new allocations. No instruction, delay slot, or gameplay rule is changed.
    // Existing K76 queue storage, not additional allocation. The positions
    // are transitional until the rest of the original queue layout is recovered.
    constant K76_LONG_QUEUE_MODE(VsRemixMenu.tag_tug_flag)



    // Existing per-frame sidecar calls. Only the two recovered targets below
    // can be symbolically named yet; remaining helpers still need recovery.




    OS.patch_start(0x0005A654, 0x800DEE54)
        j boss_native_entry_guard_
        nop
    OS.patch_end()

}

} // __TAG_TEAM__

// K76 exact recovery; native ownership/layout reconciliation remains pending.
// Exact K76 instruction-level source recovery. Temporary layout anchors.
// Named entry points and documented state references are recovered from actual K76 callers.
// Branch labels describe the observed control flow; native field meanings may still need review.
// Fixed expansion-memory owners and duplicated native emissions still need reconciliation.
pushvar origin, base
scope K76TagStockIcons {
    constant K76_LONG_QUEUE_CHARGE(TagTeam.K76_LONG_QUEUE_CHARGE)
    constant K76_LONG_QUEUE_ROSTER(TagTeam.K76_LONG_QUEUE_ROSTER)
    constant K76_LONG_QUEUE_INITIALIZED(TagTeam.K76_LONG_QUEUE_INITIALIZED)
    constant K76_LONG_QUEUE_ELIMINATED(TagTeam.K76_LONG_QUEUE_ELIMINATED)
    constant K76_LONG_QUEUE_NEXT_SLOT(TagTeam.K76_LONG_QUEUE_NEXT_SLOT)

    // Existing stock icon count gate and native continuation.
// Existing implementation emitted in sequential recovered resident source.
}
pullvar base, origin

// Existing K76 native engine hook: K76TagStockIcons.stock_icon_count_gate_.
OS.patch_start(0x0008B0D4, 0x8010F8D4)
    jal K76TagStockIcons.stock_icon_count_gate_
    nop
OS.patch_end()

// Existing K76 engine hook: adjust_stock_icon_
OS.patch_start(0x0008B1E4, 0x8010F9E4)
    jal K76ResidualRoutines.adjust_stock_icon_
    swc1 f18, 0x0058(v0)
OS.patch_end()
