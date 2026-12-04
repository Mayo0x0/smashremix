// K76's exact resident layout. These are reservation sizes, not absolute RAM addresses.
// The MIDI reservation is intentionally shorter than MIDI.largest_midi in the
// archived implementation; fixing that overlap would change the ROM.
scope K76ResidentAllocation {
    constant MIDI_PREFIX_SIZE(0x66D0)
    constant FILE_TABLE_SIZE(0x1800)
}

// Existing boss-floor helper is the last native resident routine before MIDI storage.
include "../SinglePlayer/MasterHandFloor.asm"
OS.align(16)
midi_memory_block:
// Exact K76 shares the remainder of the upstream MIDI reservation with
// resident private-fighter code. Preserve this existing layout; do not
// silently expand the buffer or move its pointer.
fill K76ResidentAllocation.MIDI_PREFIX_SIZE, 0
K76_midi_prefix_end:
if K76_midi_prefix_end - midi_memory_block != K76ResidentAllocation.MIDI_PREFIX_SIZE {
    error "K76 MIDI prefix size mismatch"
}

// Existing K76 feature source and packed assets follow the native allocation.
include "UnifiedBaseline.asm"
include "Assets/TagTugFileTable.asm"
include "Assets/TagTugMenu/TagTugMenuAsset.asm"
include "Assets/TagTugCSS/TagTugCSSAsset.asm"

// Native file table and heap follow all resident source. K76 uses 0x1800
// bytes for its file table and stores custom_heap_address in the resident
// match allocation; retain those existing sizes and pointer ownership.
OS.align(0x1000)
file_table:
fill K76ResidentAllocation.FILE_TABLE_SIZE, 0
custom_heap:
if custom_heap - file_table != K76ResidentAllocation.FILE_TABLE_SIZE {
    error "K76 file table size mismatch"
}
if (file_table & 0xFFF) != 0 {
    error "K76 file table must be page aligned"
}
if (custom_heap_address & 3) != 0 {
    error "K76 resident heap pointer must be word aligned"
}
if custom_heap_address >= file_table {
    error "K76 resident heap pointer must precede the file table"
}

// ROM-only title bank follows the resident DMA extent at the next MiB boundary.
// The origin/base pair is restored; the RAM heap address is not advanced.
include "Assets/BattleRoyaleTitles/BattleRoyaleTitles.asm"
// Fail on a ROM-only bank collision instead of silently overwriting another asset.
if BattleRoyaleTitles.bank_end > TagTugMenuAsset.MENU_FILE_OFFSET {
    error "Versus title bank overlaps Tag Tug menu resource"
}
