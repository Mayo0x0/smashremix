    // Original 12 throw damage scaling hook, with the original rounding and continuation.
    // @ Hook context: s1 identifies the attacker; a1 points to the damage word.
    // t0/t1/at are scratch. Continue at the native throw damage site after updating the word.
    scale_throw_damage_:
        lbu t0, 0xb(s1)
        sltiu t1, t0, Character.id.BOSS
        beqz t1, falcon_damage_throw_resume_native
        nop
        sll at, t0, 0x2
        lui t1, (K76_ORIGINAL12_MATCH_TABLE >> 16)
        ori t1, t1, (K76_ORIGINAL12_MATCH_TABLE & 0xFFFF)
        addu t1, t1, at
        lw t1, 0x0(t1)
        lbu at, 0xd(s1)
        sll at, at, 0x2
        addu t1, t1, at
        lw t1, 0x0(t1)
        beqz t1, falcon_damage_throw_resume_native
        nop
        lw t0, 0x0(a1)
        beqz t0, falcon_damage_throw_resume_native
        nop
        ori t1, r0, K76Original12Multipliers.DAMAGE_BONUS_PERCENT
        multu t0, t1
        mflo t1
        addiu t1, t1, K76Original12Multipliers.DAMAGE_ROUNDING_BIAS
        ori at, r0, K76Original12Multipliers.DAMAGE_PERCENT_DIVISOR
        divu t1, at
        mflo t1
        addu t0, t0, t1
        sw t0, 0x0(a1)
    falcon_damage_throw_resume_native:
        j Global.native_entry.fighter.throw_damage_resume
        nop
    if pc() - scale_throw_damage_ != 0x74 {
        error "scale_throw_damage_ recovered size changed"
    }

    // Original 12 direct damage scaling hook, preserving the original stack store.
    // @ Hook context: s0 = attacker fighter struct, a1 = damage.
    // Preserve the overwritten v1 stack store; return the adjusted a1 to the native caller.
    scale_direct_damage_:
        sw v1, 0x58(sp)
        lw t0, 0x8(s0)
        sltiu t1, t0, Character.id.BOSS
        beqz t1, falcon_damage_direct_damage_return
        nop
        sll at, t0, 0x2
        lui t1, (K76_ORIGINAL12_MATCH_TABLE >> 16)
        ori t1, t1, (K76_ORIGINAL12_MATCH_TABLE & 0xFFFF)
        addu t1, t1, at
        lw t1, 0x0(t1)
        lbu at, 0xd(s0)
        sll at, at, 0x2
        addu t1, t1, at
        lw t1, 0x0(t1)
        beqz t1, falcon_damage_direct_damage_return
        nop
        beqz a1, falcon_damage_direct_damage_return
        nop
        ori t0, r0, K76Original12Multipliers.DAMAGE_BONUS_PERCENT
        multu a1, t0
        mflo t0
        addiu t0, t0, K76Original12Multipliers.DAMAGE_ROUNDING_BIAS
        ori t1, r0, K76Original12Multipliers.DAMAGE_PERCENT_DIVISOR
        divu t0, t1
        mflo t0
        addu a1, a1, t0
    falcon_damage_direct_damage_return:
        jr ra
    if pc() - scale_direct_damage_ != 0x6C {
        error "scale_direct_damage_ recovered size changed"
    }

