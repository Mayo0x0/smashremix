scope WantedResultsM5E {
  match_end_guard_:
    addiu sp,sp,-0x10
    sw t0,0x00(sp)
    sw t1,0x04(sp)
    lui t0,(((VersusModeState.wanted_selected) + 0x8000) >> 16)
    lw t1,VersusModeState.wanted_selected & 0xFFFF(t0)
    beqz t1,_normal_end
    nop
    lw t1,VersusModeState.br_mode_flag & 0xFFFF(t0)
    bnez t1,_normal_end
    nop
    lw t1,WantedBountyRushCore.initialized & 0xFFFF(t0)
    beqz t1,_normal_end
    nop
    lw t1,WantedBountyRushCore.first_winner_latched & 0xFFFF(t0)
    beqz t1,_normal_end
    nop
    lw t1,WantedBountyRushCore.first_winner_port & 0xFFFF(t0)
    sltiu t1,t1,4
    beqz t1,_normal_end
    nop
    lw t1,0x04(sp)
    lw t0,0x00(sp)
    addiu sp,sp,0x10
    lui t9,0x8011
    ori t9,t9,0x4C80
    j Global.native.trigger_match_end_
    nop
  _normal_end:
    lw t1,0x04(sp)
    lw t0,0x00(sp)
    addiu sp,sp,0x10
    j K76PrivateFighterHistory.private_damage_hud_render_
    nop
}
