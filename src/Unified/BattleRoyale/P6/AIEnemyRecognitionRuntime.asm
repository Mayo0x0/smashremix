scope BRP5P6AIEnemyRecognition {
    br_ai_enemy_gate_:
    // Different team is already an enemy in native logic.
    bne     t7, t8, _enemy
    nop

    // Same team: Battle Royale deliberately treats distinct fighter objects as
    // opponents. The caller already performed its native self-GObj check.
    lui     at, BR_FLAG_HI
    lw      at, BR_FLAG_LO(at)
    bne     at, r0, _enemy
    nop

    // Non-BR + same team: reproduce the original branch-likely destination and
    // delay-slot list advance. Identify the callsite by the JAL return address.
    andi    v0, ra, 0xFFFF
    addiu   at, r0, 0x29F8             // RA from 0x801329F0 JAL
    beq     v0, at, _skip_find_target
    nop
    addiu   at, r0, 0x2C40             // RA from 0x80132C38 JAL
    beq     v0, at, _skip_evade
    nop

    // The only remaining authorized caller is 0x80132D50 (RA 0x80132D58).
    lw      a1, 0x0004(a1)
    j       Global.native_entry.ai.wait_target_enemy_check_resume
    nop

_enemy:
    jr      ra
    nop

_skip_find_target:
    lw      s2, 0x0004(s2)
    j       Global.native_entry.ai.advance_find_target_list
    nop

_skip_evade:
    lw      s1, 0x0004(s1)
    j       Global.native_entry.ai.advance_evade_list
    nop

}
