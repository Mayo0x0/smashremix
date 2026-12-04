// Tag Tug menu title, native file ID 0006. Packed game resource generated from upstream file 0006
// and the editable K76 title bitmap; see build_asset.py for regeneration.
// The expanded uncompressed resource cannot fit its original compressed file slot.
// Retain the historical ROM-only allocation for exact K76; do not relocate it silently.
scope TagTugMenuAsset {
    constant MENU_FILE_ID(6)
    constant MENU_ENTRY(TagTugFileTable.START + MENU_FILE_ID * TagTugFileTable.ENTRY_SIZE)
    read32 original_offset, "../../../../roms/original.z64", MENU_ENTRY
    read16 original_relocation, "../../../../roms/original.z64", MENU_ENTRY + 4
    read16 original_external, "../../../../roms/original.z64", MENU_ENTRY + 8
    constant MENU_FILE_OFFSET(0x03DE4A84)
    constant MENU_FILE_SIZE(39800)
    if (original_offset & 0x80000000) == 0 || original_relocation != 334 || original_external != 0xFFFF {
        error "Tag Tug menu original resource schema changed; regenerate the packed asset"
    }
    pushvar origin, base
    origin MENU_FILE_OFFSET
    insert "tag_tug_menu_file_0006.bin"
    if origin() != MENU_FILE_OFFSET + MENU_FILE_SIZE {
        error "Tag Tug menu file size mismatch"
    }
    origin MENU_ENTRY
    dw MENU_FILE_OFFSET - TagTugFileTable.DATA_START // uncompressed file offset
    dh original_relocation, MENU_FILE_SIZE / 4, original_external, MENU_FILE_SIZE / 4
    pullvar base, origin
}
