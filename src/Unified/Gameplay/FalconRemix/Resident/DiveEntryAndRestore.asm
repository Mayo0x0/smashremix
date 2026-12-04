scope K76ResidualRoutines {
    falcon_dive_entry_:
        sw a0, 0x20(sp)
        lwc1 f6, 0x78(a0)
        mtc1 r0, f4
        j Global.native_entry.falcon.dive_entry_resume
        nop
    if pc() - falcon_dive_entry_ != 0x14 {
        error "falcon_dive_entry_ recovered size changed"
    }

    // Restore native action callbacks for existing Falcon Remix dive path.
    falcon_dive_restore_callbacks_:
        lw a0, 0x20(sp)
        lw t0, 0x84(a0)
        lw t1, 0x24(t0)
        ori at, r0, 0x3a
        bne t1, at, falcon_dive_restore_callbacks_return
        nop
        jal K76FalconRemix.falcon_match_enabled_
        or a0, t0, r0
        beqz v0, falcon_dive_restore_callbacks_return
        nop
        lui t0, 0x8013
        ori t0, t0, 0xf9a0
        sw t0, 0x9dc(a0)
        lui t0, 0x800d
        ori t0, t0, 0x9160
        sw t0, 0x9e0(a0)
        lui t0, 0x800d
        ori t0, t0, 0xe99c
        sw t0, 0x9e4(a0)
    falcon_dive_restore_callbacks_return:
        lw ra, 0x24(sp)
        addiu sp, sp, 0x28
        jr ra
        nop
    if pc() - falcon_dive_restore_callbacks_ != 0x5C {
        error "falcon_dive_restore_callbacks_ recovered size changed"
    }
}
