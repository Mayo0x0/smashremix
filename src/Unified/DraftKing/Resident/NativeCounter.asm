scope DKLiveStockpile {
  counter_after_prologue_:
    // Handler t5 is the original output register, t4 is input. SP has
    // already been decremented in original J delay slot.
    // WANTED uses native common stock decrement; no infinite-life bypass.
    lui t5,((VersusModeState.wanted_selected + 0x8000) >> 16)
    lw t5,VersusModeState.wanted_selected & 0xFFFF(t5)
    beqz t5,_draft_gate_counter
    nop
    lui t5,((VersusModeState.br_mode_flag + 0x8000) >> 16)
    lw t5,VersusModeState.br_mode_flag & 0xFFFF(t5)
    beqz t5,_normal_counter
    nop
  _draft_gate_counter:
    li t5,VersusModeState.draft_selected
    lw t5,0(t5)
    beqz t5,_normal_counter
    nop
    li t5,DraftKingCore.phase
    lw t5,0(t5)
    addiu t5,t5,-1
    sltiu t5,t5,2
    beqz t5,_normal_counter
    nop
    li t5,VersusModeState.br_mode_flag
    lw t5,0(t5)
    bnez t5,_normal_counter
    nop
  _preserve_wanted_counter:
    or t5,t4,r0
    j TwelveCharBattle.update_stocks_remaining_.stock_counter_save_registers
    nop
  _normal_counter:
    addiu t5,t4,-1
    j TwelveCharBattle.update_stocks_remaining_.stock_counter_save_registers
    nop
}
