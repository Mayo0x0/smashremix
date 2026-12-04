    // Avoid the native four-port stock writes for private logical ports.
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    nop // original zero word between recovered routines
    private_stock_write_guards_:
        addiu sp, sp, -0x10
        sw at, 0xc(sp)
        sltiu at, t4, 0x4
        beqz at, private_bridge_stock_word_write_resume
        nop
        sw t7, 0x6c(t6)
    private_bridge_stock_word_write_resume:
        lw at, 0xc(sp)
        addiu sp, sp, 0x10
        j Global.native_entry.fighter.stock_word_write_resume
        nop
    private_stock_byte_write_guard_:
        addiu sp, sp, -0x10
        sw at, 0xc(sp)
        sltiu at, t9, 0x4
        beqz at, private_bridge_stock_byte_write_resume
        nop
        sb t4, 0x2b(t8)
    private_bridge_stock_byte_write_resume:
        lw at, 0xc(sp)
        addiu sp, sp, 0x10
        j Global.native_entry.fighter.stock_byte_write_resume
        nop
    if pc() - private_stock_write_guards_ != 0x50 {
        error "private_stock_write_guards_ recovered size changed"
    }

