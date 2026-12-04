scope BRDynamicParticipantsFinal {
    br_compute_initial_mask_:
    addiu   t1, r0, 0x0033
    sb      t1, 0x0009(t0)

    lui     t1, (((Global.vs.p3 + Global.vs.P_TYPE) + 0x8000) >> 16)
    lbu     t1, Global.vs.p3 + Global.vs.P_TYPE & 0xFFFF(t1)             // P3 type
    sltiu   t1, t1, 0x0002             // MAN/CPU = active; Closed = inactive
    beq     t1, r0, _check_p4
    nop
    lbu     t1, 0x0009(t0)
    ori     t1, t1, 0x0004
    sb      t1, 0x0009(t0)

_check_p4:
    lui     t1, (((Global.vs.p4 + Global.vs.P_TYPE) + 0x8000) >> 16)
    lbu     t1, Global.vs.p4 + Global.vs.P_TYPE & 0xFFFF(t1)             // P4 type
    sltiu   t1, t1, 0x0002
    beq     t1, r0, _mask_ready
    nop
    lbu     t1, 0x0009(t0)
    ori     t1, t1, 0x0008
    sb      t1, 0x0009(t0)

_mask_ready:
    j       K76PrivateFighterHistory.private_history_initialize_record_fields
    nop

}
