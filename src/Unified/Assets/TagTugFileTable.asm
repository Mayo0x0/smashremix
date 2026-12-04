// Native original-ROM file table schema used by Tag Tug's two resources.
// Read the same loader operands as the asset regeneration scripts. Only the
// native loader instruction sites and 12-byte entry schema are fixed here.
scope TagTugFileTable {
    constant ENTRY_SIZE(12)
    read32 table_start, "../../../roms/original.z64", 0x41F08
    read16 count_high, "../../../roms/original.z64", 0x527EA
    read16 count_low, "../../../roms/original.z64", 0x527FA
    constant START(table_start)
    // The loader uses a signed low half (ADDIU), not an unsigned ORI.
    constant COUNT((count_high << 16) + ((count_low ^ 0x8000) - 0x8000))
    constant DATA_START(START + (COUNT + 1) * ENTRY_SIZE)
}
