// K76 P5 stockhead ownership repair. The early native constructor at
// 8011713C remains unchanged. Preserve the later path's cached-handle
// validation at 805B4050, sharing the native constructor's remaining body.
// Reuse the redundant later palette adapter's private 64-byte allocation
// for this 52-byte entry and 12-byte reserved tail.
// The old constructor overlaps indexed runtime records; not free code space.
// No change to native early palette adapter, P6, DK core, menu tails or heap.
pushvar origin, base
origin 0x000A5F40
base 0x8012A740
scope P5StockheadOwnershipK76 {
    later_entry_:
    addiu sp,sp,-0x30
    sw ra,0x2C(sp)
    sw s0,0x28(sp)
    sw s1,0x24(sp)
    sw s2,0x20(sp)
    lui s1,(((VersusModeState.br_mode_flag) + 0x8000) >> 16)
    lw t1,VersusModeState.br_mode_flag & 0xFFFF(s1)
    bne t1,r0,_validate
    nop
    j K76NativeHudCamera.hud_p5_stockhead_restore_registers
    nop
    _validate:
    j PrivateDamageHUD.validate_p5_stockhead_
    lw s0,K76PrivateMatchStorage.p5_stockhead_object & 0xFFFF(s1)
    end_:
    fill 0x0C,0
}
// Later constructor callers, original J/JAL and delay slots retained.

// Remove the superseded later constructor from writable records.
pullvar base, origin
