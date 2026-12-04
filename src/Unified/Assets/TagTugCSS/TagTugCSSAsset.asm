// K76 Tag Tug character-select title, native file 0012.
// Generated from upstream file 0012 + editable art + exact VPK recipe.
// K76 replaces the prepared original file in place. Derive the ROM offset
// from its native file-table entry, rather than pinning the file address.
scope TagTugCSSAsset {
    constant CSS_FILE_ID(0x12)
    constant CSS_ENTRY(TagTugFileTable.START + CSS_FILE_ID * TagTugFileTable.ENTRY_SIZE)
    read32 original_offset, "../../../../roms/original.z64", CSS_ENTRY
    read16 original_relocation, "../../../../roms/original.z64", CSS_ENTRY + 4
    read16 original_packed_words, "../../../../roms/original.z64", CSS_ENTRY + 6
    read16 original_external, "../../../../roms/original.z64", CSS_ENTRY + 8
    constant CSS_FILE_OFFSET(TagTugFileTable.DATA_START + (original_offset & 0x7FFFFFFF))
    constant CSS_PACKED_SIZE(5264)
    constant CSS_DECODED_SIZE(12936)
    // In-place replacement must not grow beyond the original reservation.
    if (original_offset & 0x80000000) == 0 || original_packed_words * 4 != CSS_PACKED_SIZE || original_relocation != 158 || original_external != 0xFFFF {
        error "Tag Tug CSS original resource schema changed; regenerate the packed asset"
    }
    pushvar origin, base
    origin CSS_FILE_OFFSET
    insert "tag_tug_css_file_0012.vpk"
    if origin() != CSS_FILE_OFFSET + CSS_PACKED_SIZE {
        error "Tag Tug CSS file size mismatch"
    }
    origin CSS_ENTRY
    dw 0x80000000 | (CSS_FILE_OFFSET - TagTugFileTable.DATA_START) // compressed file offset
    dh original_relocation, CSS_PACKED_SIZE / 4, original_external, CSS_DECODED_SIZE / 4
    pullvar base, origin
}
