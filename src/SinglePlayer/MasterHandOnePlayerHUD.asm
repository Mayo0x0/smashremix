    // Use the original 1P boss HUD sprite and retained allocation to construct/update its auxiliary sprite.
    scope mh_1p_hp_hud_: {
        li t0, STAGE_FLAG
        lbu t1, 0x0(t0)
        ori t2, r0, 0xd
        bne t1, t2, _done
        nop
        li t0, K76_1P_SELECTED_CHARACTER
        lbu t1, 0x0(t0)
        ori t2, r0, 0xc
        bne t1, t2, _done
        nop
        OS.read_word(Global.p_struct_head, t0)
        _find_boss:
        bgez t0, _done
        nop
        lw t1, 0x8(t0)
        ori t2, r0, 0xc
        bne t1, t2, _next_fighter
        nop
        lbu t1, 0x23(t0)
        beqz t1, _next_fighter
        nop
        lb t1, 0x2b(t0)
        addiu t2, r0, -0x1
        beq t1, t2, _done
        nop
        lbu t1, 0xd(t0)
        sll t1, t1, 0x2
        lui t2, 0x8013
        ori t2, t2, 0x17d0
        addu t2, t2, t1
        lw t8, 0x0(t2)
        beqz t8, _done
        nop
        li t4, mh_1p_hud_original_sprite
        lw t3, 0x0(t4)
        bnez t3, _check_aux_sprite
        nop
        lw t3, 0x74(t8)
        beqz t3, _done
        nop
        sw t3, 0x0(t4)
        _check_aux_sprite:
        li t4, mh_1p_hud_aux_sprite
        lw t5, 0x0(t4)
        bnez t5, _update_sprite
        nop
        li t6, mh_1p_hud_resource
        lw t6, 0x0(t6)
        beqz t6, _done
        nop
        addu a0, t8, r0
        addiu a1, t6, 0x2800
        addiu sp, sp, -0x20
        sw ra, 0x1c(sp)
        sw t3, 0x18(sp)
        jal Render.TEXTURE_INIT_
        addiu sp, sp, -0x30
        addiu sp, sp, 0x30
        lw t3, 0x18(sp)
        lw ra, 0x1c(sp)
        addiu sp, sp, 0x20
        beqz v0, _done
        nop
        or t5, v0, r0
        li t4, mh_1p_hud_aux_sprite
        sw t5, 0x0(t4)
        _update_sprite:
        lhu t6, 0x24(t3)
        ori t6, t6, 0x4
        sh t6, 0x24(t3)
        lw t6, 0x58(t3)
        sw t6, 0x58(t5)
        lw t6, 0x5c(t3)
        sw t6, 0x5c(t5)
        lui t6, 0x3f20
        sw t6, 0x18(t5)
        sw t6, 0x1c(t5)
        lhu t6, 0x24(t5)
        andi t6, t6, 0xfffb
        sh t6, 0x24(t5)
        jr ra
        nop
        _next_fighter:
        b _find_boss
        lw t0, 0x0(t0)
        _done:
        jr ra
        nop
    }
    if pc() - mh_1p_hp_hud_ != 0x168 {
        error "K76 mh_1p_hp_hud_ size mismatch"
    }

