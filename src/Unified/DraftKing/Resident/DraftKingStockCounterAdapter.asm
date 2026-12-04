scope DKStockSafeBridge {
  counter_adapter_:
    // Original native 0x80500D78 delay slot has already subtracted
    // 0x30 from sp. Preserve every register beyond native t5 output.
    addiu sp,sp,-0x10
    sw ra,0x0C(sp)
    sw t6,0x08(sp)
    sw t9,0x04(sp)
    or t6,t4,r0
    jal keep_or_decrement_
    nop
    or t5,t9,r0
    lw t9,0x04(sp)
    lw t6,0x08(sp)
    lw ra,0x0C(sp)
    addiu sp,sp,0x10
    j TwelveCharBattle.update_stocks_remaining_.stock_counter_save_registers
    nop
}
