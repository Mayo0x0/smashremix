    // Initialize existing Tag Tug long roster bookkeeping and per-slot saved state.
    // For each eligible port, seed the long roster from its short queue and publish the head.
    // Existing initialization flags prevent a second initialization of that port.
    // @ Inputs: global Tag Tug flag and native live fighter records.
    // s0 = port, s1 = fighter, s2 = stock count + 1, s3 = short-queue index.
    // Preserve s0-s3/ra; each destination record uses 1 roster byte,
    // 1 damage word and 4 charge words. These are historical shared reservations.
    init_long_roster_:
        // Initialize the per-port long-queue arrays from the six selectable roster slots.
        addiu sp, sp, -0x30
        sw ra, 0x4(sp)
        sw s0, 0x8(sp)
        sw s1, 0xc(sp)
        sw s2, 0x10(sp)
        sw s3, 0x14(sp)
        lui t0, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.tag_tug_flag & 0xFFFF(t0)
        beqz t0, long_roster_init_restore_frame
        ori s0, r0, 0x0
    long_roster_init_scan_port:
        lui t0, (K76_LONG_QUEUE_INITIALIZED >> 16)
        ori t0, t0, (K76_LONG_QUEUE_INITIALIZED & 0xFFFF)
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        bnez t1, long_roster_init_next_port
        nop
        lui t1, ((Global.vs.p1) >> 16)
        ori t1, t1, (Global.vs.p1 & 0xFFFF)
        ori t2, r0, Global.vs.P_DIFF
        multu s0, t2
        mflo t2
        addu t1, t1, t2
        lw t1, Global.vs.P_GOBJ(t1)
        beqz t1, long_roster_init_next_port
        nop
        lw s1, Global.gobj.DATA(t1)
        beqz s1, long_roster_init_next_port
        nop
        lbu t2, Global.fighter.PORT(s1)
        bne t2, s0, long_roster_init_next_port
        nop
        lbu s2, Global.fighter.STOCKS(s1)
        addiu s2, s2, 0x1
        sltiu t2, s2, 0x100
        beqz t2, long_roster_init_next_port
        nop
        beqz s2, long_roster_init_next_port
        nop
        lui t2, (TagTeam.hold_counter >> 16)
        ori t2, t2, (TagTeam.hold_counter & 0xFFFF)
        addu t2, t2, s0
        lbu t7, 0x0(t2)
        bnez t7, long_roster_init_read_active_slot
        nop
        ori t7, r0, 0x1
    long_roster_init_read_active_slot:
        lui t2, (TagTeam.K76_ACTIVE_SLOT >> 16)
        ori t2, t2, (TagTeam.K76_ACTIVE_SLOT & 0xFFFF)
        addu t2, t2, s0
        lbu s3, 0x0(t2)
        sltu t3, s3, t7
        bnez t3, long_roster_init_reset_destination_index
        nop
        or s3, r0, r0
    long_roster_init_reset_destination_index:
        ori t2, r0, 0x0
    long_roster_init_copy_slot_loop:
        lui t3, (K76_LONG_QUEUE_ROSTER >> 16)
        ori t3, t3, (K76_LONG_QUEUE_ROSTER & 0xFFFF)
        sll t4, s0, 0x8
        addu t3, t3, t4
        addu t3, t3, t2
        sb s3, 0x0(t3)
        lui t3, (TagTeam.K76_LONG_QUEUE_DAMAGE >> 16)
        ori t3, t3, (TagTeam.K76_LONG_QUEUE_DAMAGE & 0xFFFF)
        sll t4, s0, 0xa
        addu t3, t3, t4
        sll t4, t2, 0x2
        addu t3, t3, t4
        sw r0, 0x0(t3)
        lui t3, (K76_LONG_QUEUE_CHARGE >> 16)
        ori t3, t3, (K76_LONG_QUEUE_CHARGE & 0xFFFF)
        sll t4, s0, 0xc
        addu t3, t3, t4
        sll t4, t2, 0x4
        addu t3, t3, t4
        sw r0, 0x0(t3)
        sw r0, 0x4(t3)
        sw r0, 0x8(t3)
        sw r0, 0xc(t3)
        lui t4, (TagTeam.character_queues >> 16)
        ori t4, t4, (TagTeam.character_queues & 0xFFFF)
        sll t5, s0, 0x3
        sll t6, s0, 0x4
        addu t5, t5, t6
        addu t4, t4, t5
        sll t5, s3, 0x2
        addu t4, t4, t5
        lbu t5, 0x0(t4)
        ori t6, r0, Character.id.PLACEHOLDER
        beql t5, t6, long_roster_init_check_resolved_character
        lbu t5, 0x3(t4)
    long_roster_init_check_resolved_character:
        ori t6, r0, 0x8
        beq t5, t6, long_roster_init_store_default_charge
        ori t6, r0, 0x30
        bne t5, t6, long_roster_init_advance_source_slot
        nop
    long_roster_init_store_default_charge:
        ori t6, r0, 0x8
        sw t6, 0x0(t3)
    long_roster_init_advance_source_slot:
        addiu s3, s3, 0x1
        sltu t3, s3, t7
        bnez t3, long_roster_init_advance_destination_slot
        nop
        or s3, r0, r0
    long_roster_init_advance_destination_slot:
        addiu t2, t2, 0x1
        sltu t3, t2, s2
        bnez t3, long_roster_init_copy_slot_loop
        nop
        lui t2, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t2, t2, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t2, t2, s0
        sb r0, 0x0(t2)
        lui t2, (K76_LONG_QUEUE_NEXT_SLOT >> 16)
        ori t2, t2, (K76_LONG_QUEUE_NEXT_SLOT & 0xFFFF)
        addu t2, t2, s0
        sb s3, 0x0(t2)
        lui t2, (K76_LONG_QUEUE_ELIMINATED >> 16)
        ori t2, t2, (K76_LONG_QUEUE_ELIMINATED & 0xFFFF)
        addu t2, t2, s0
        sb r0, 0x0(t2)
        lui t2, (K76_LONG_QUEUE_INITIALIZED >> 16)
        ori t2, t2, (K76_LONG_QUEUE_INITIALIZED & 0xFFFF)
        addu t2, t2, s0
        ori t3, r0, 0x1
        sb t3, 0x0(t2)
    long_roster_init_next_port:
        addiu s0, s0, 0x1
        sltiu t0, s0, 0x4
        bnez t0, long_roster_init_scan_port
        nop
    long_roster_init_restore_frame:
        lw ra, 0x4(sp)
        lw s0, 0x8(sp)
        lw s1, 0xc(sp)
        lw s2, 0x10(sp)
        lw s3, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - init_long_roster_ != 0x214 {
        error "init_long_roster_ recovered size changed"
    }

    // Advance existing Tag Tug long roster after a KO; clear replaced slot state.
    // a0 = fighter record. Read the surviving stock count and update the port-specific queue.
    // Preserve the original byte-sized head and next-slot arithmetic.
    advance_long_roster_on_ko_:
        // The KO path is enabled only by the existing Tag Tug mode flag.
        addiu sp, sp, -0x30
        sw ra, 0x4(sp)
        sw a0, 0x8(sp)
        sw s0, 0xc(sp)
        sw s1, 0x10(sp)
        sw s2, 0x14(sp)
        beqz a0, long_roster_ko_restore_frame
        nop
        lui t0, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.tag_tug_flag & 0xFFFF(t0)
        beqz t0, long_roster_ko_restore_frame
        nop
        lbu s0, Global.fighter.PORT(a0)
        sltiu t0, s0, 0x4
        beqz t0, long_roster_ko_restore_frame
        nop
        lui t0, (K76_LONG_QUEUE_INITIALIZED >> 16)
        ori t0, t0, (K76_LONG_QUEUE_INITIALIZED & 0xFFFF)
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        bnez t1, long_roster_ko_read_head_and_stock
        nop
        jal init_long_roster_
        nop
        b long_roster_ko_restore_frame
        nop
    long_roster_ko_read_head_and_stock:
        lw a0, 0x8(sp)
        lbu s1, 0x14(a0)
        lui t0, (TagTeam.K76_LONG_QUEUE_HEAD >> 16)
        ori t0, t0, (TagTeam.K76_LONG_QUEUE_HEAD & 0xFFFF)
        addu t0, t0, s0
        lbu t1, 0x0(t0)
        addu t2, t1, s1
        andi t2, t2, 0xff
        lui t0, (TagTeam.hold_counter >> 16)
        ori t0, t0, (TagTeam.hold_counter & 0xFFFF)
        addu t0, t0, s0
        lbu t7, 0x0(t0)
        bnez t7, long_roster_ko_read_next_slot
        nop
        ori t7, r0, 0x1
    long_roster_ko_read_next_slot:
        lui t0, (K76_LONG_QUEUE_NEXT_SLOT >> 16)
        ori t0, t0, (K76_LONG_QUEUE_NEXT_SLOT & 0xFFFF)
        addu t0, t0, s0
        lbu s2, 0x0(t0)
        sltu t3, s2, t7
        bnez t3, long_roster_ko_copy_slot
        nop
        or s2, r0, r0
    long_roster_ko_copy_slot:
        lui t3, (K76_LONG_QUEUE_ROSTER >> 16)
        ori t3, t3, (K76_LONG_QUEUE_ROSTER & 0xFFFF)
        sll t4, s0, 0x8
        addu t3, t3, t4
        addu t3, t3, t2
        sb s2, 0x0(t3)
        lui t3, (TagTeam.K76_LONG_QUEUE_DAMAGE >> 16)
        ori t3, t3, (TagTeam.K76_LONG_QUEUE_DAMAGE & 0xFFFF)
        sll t4, s0, 0xa
        addu t3, t3, t4
        sll t4, t2, 0x2
        addu t3, t3, t4
        sw r0, 0x0(t3)
        lui t3, (K76_LONG_QUEUE_CHARGE >> 16)
        ori t3, t3, (K76_LONG_QUEUE_CHARGE & 0xFFFF)
        sll t4, s0, 0xc
        addu t3, t3, t4
        sll t4, t2, 0x4
        addu t3, t3, t4
        sw r0, 0x0(t3)
        sw r0, 0x4(t3)
        sw r0, 0x8(t3)
        sw r0, 0xc(t3)
        lui t4, (TagTeam.character_queues >> 16)
        ori t4, t4, (TagTeam.character_queues & 0xFFFF)
        sll t5, s0, 0x3
        sll t6, s0, 0x4
        addu t5, t5, t6
        addu t4, t4, t5
        sll t5, s2, 0x2
        addu t4, t4, t5
        lbu t5, 0x0(t4)
        ori t6, r0, Character.id.PLACEHOLDER
        beql t5, t6, long_roster_ko_check_resolved_character
        lbu t5, 0x3(t4)
    long_roster_ko_check_resolved_character:
        ori t6, r0, 0x8
        beq t5, t6, long_roster_ko_store_default_charge
        ori t6, r0, 0x30
        bne t5, t6, long_roster_ko_advance_source_slot
        nop
    long_roster_ko_store_default_charge:
        ori t6, r0, 0x8
        sw t6, 0x0(t3)
    long_roster_ko_advance_source_slot:
        addiu s2, s2, 0x1
        sltu t3, s2, t7
        bnez t3, long_roster_ko_publish_next_slot
        nop
        or s2, r0, r0
    long_roster_ko_publish_next_slot:
        lui t0, (K76_LONG_QUEUE_NEXT_SLOT >> 16)
        ori t0, t0, (K76_LONG_QUEUE_NEXT_SLOT & 0xFFFF)
        addu t0, t0, s0
        sb s2, 0x0(t0)
        lui t0, (K76_LONG_QUEUE_ELIMINATED >> 16)
        ori t0, t0, (K76_LONG_QUEUE_ELIMINATED & 0xFFFF)
        addu t0, t0, s0
        sb r0, 0x0(t0)
        bnez s1, long_roster_ko_restore_frame
        nop
        ori t1, r0, 0x1
        sb t1, 0x0(t0)
    long_roster_ko_restore_frame:
        lw ra, 0x4(sp)
        lw s0, 0xc(sp)
        lw s1, 0x10(sp)
        lw s2, 0x14(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - advance_long_roster_on_ko_ != 0x1C8 {
        error "advance_long_roster_on_ko_ recovered size changed"
    }

