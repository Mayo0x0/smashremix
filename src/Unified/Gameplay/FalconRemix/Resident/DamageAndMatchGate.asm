scope K76FalconRemix {
    // @ Arguments: a0 = fighter struct. @ Returns: v0 = per-port Remix flag or zero.
    // The original roster ends immediately before Character.id.BOSS.
    falcon_match_enabled_:
        lw v0, 0x8(a0)
        ori at, r0, Character.id.FALCON
        bne v0, at, falcon_damage_match_disabled
        nop
        lbu at, 0xd(a0)
        sll at, at, 0x2
        lui v0, (K76Original12State.falcon >> 16)
        ori v0, v0, (K76Original12State.falcon & 0xFFFF)
        addu v0, v0, at
        lw v0, 0x0(v0)
        jr ra
        nop
    falcon_damage_match_disabled:
        jr ra
        or v0, r0, r0
    if pc() - falcon_match_enabled_ != 0x38 {
        error "falcon_match_enabled_ recovered size changed"
    }

    include "../../Original12/Damage.asm"

    // Resolve the existing five-port private state record from a fighter object.
}
