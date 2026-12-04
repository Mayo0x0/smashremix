scope DraftKingCore {
    phase:
    dw 0
    bucket_remaining:
    dw 0
    bucket_initial:
    dw 0
    safe_streak:
    dw 0
    stocks_earned:
    dw 0, 0, 0, 0
    elimination_kos:
    dw 0, 0, 0, 0
    elimination_tkos:
    dw 0, 0, 0, 0

    // K76 DK repack: 500-byte core and gate tick, inside existing 576-byte owner.
    // Gate state separately owned by DKSafetyGateLive at 805B5758..576F.
}
