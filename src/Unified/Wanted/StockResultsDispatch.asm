scope WantedResultsM5E {
  stock_results_dispatch_:
    lui t6,(((VersusModeState.wanted_selected) + 0x8000) >> 16)
    lw t7,VersusModeState.wanted_selected & 0xFFFF(t6)              // WANTED selected
    nop
    beqz t7,_stock_default
    nop
    lw t7,VersusModeState.br_mode_flag & 0xFFFF(t6)              // BR must not be active
    bnez t7,_stock_default
    nop
    lw t7,WantedBountyRushCore.first_winner_latched & 0xFFFF(t6)              // credited bounty KO exists
    beqz t7,_stock_default
    nop
    lw t7,WantedBountyRushCore.first_winner_port & 0xFFFF(t6)              // actual credited hunter, P1..P4
    sltiu t6,t7,4
    beqz t6,_stock_default
    nop
    j Global.native_entry.results.stock_ko_rank_resume                 // stock Results uses KO-scoring rank
    nop
  _stock_default:
    j Global.native_entry.results.default_stock_rank_resume                 // exact pre-existing stock Results
    nop
}
