    private_history_initialize_legacy_fighter_record:
        lui t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) & 0xFFFF)
        addiu t1, r0, 0x6
        sb t1, 0x8(t0)
        j BRDynamicParticipantsFinal.br_compute_initial_mask_
        nop
        private_history_initialize_record_fields:
        addiu t1, r0, 0x1
        sb t1, 0xa(t0)
        sb r0, 0xb(t0)
        lui t1, 0xff
        ori t1, t1, 0xffff
        sw t1, 0xc(t0)
        lbu t1, 0x9(t0)
        sw t1, 0x0(t0)
        sw r0, 0x4(t0)
        jr ra
        nop
        nop
    private_slot_initialization_second:
        lui t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) >> 16)
        ori t0, t0, ((K76PrivateFighterHistory.legacy_fighter_record_base) & 0xFFFF)
        addiu t1, r0, 0x5
        sb t1, 0x8(t0)
        addiu t1, r0, 0x1f
        sb t1, 0x9(t0)
        sb r0, 0xa(t0)
        sb r0, 0xb(t0)
        lui t1, 0xf
        ori t1, t1, 0xffff
        sw t1, 0xc(t0)
        addiu t1, r0, 0x1f
        sw t1, 0x0(t0)
        sw r0, 0x4(t0)
        jr ra
