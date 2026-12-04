scope WantedBountyRushCore {
  roster_mask:
    dw 0
  roster_count:
    dw 0
  wanted_port:
    dw 0xFFFFFFFF
  initialized:
    dw 0
  first_winner_latched:
    dw 0
  first_winner_port:
    dw 0xFFFFFFFF
  // Match-to-match history is never cleared by the stage-select reset.
  // The existing B9 ROM load seeds sentinels at cold launch.
  // In-place state allocation: 0x805B58E8..0x805B58FF (24B).
  history_last:
    dw 0xFFFFFFFF
  history_two_ago:
    dw 0xFFFFFFFF
  history_three_ago:
    dw 0xFFFFFFFF
  history_pick_count:
    dw 0
  history_reserved0:
    dw 0
  history_reserved1:
    dw 0

}
