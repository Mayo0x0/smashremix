    validated_palette_costume_offset_:
    lw v1, 0x0008(a0)              // FT character ID
    sltiu a1, v1, Character.NUM_CHARACTERS
    beq a1, r0, _fallback_zero
    nop
    sll a1, v1, 1
    addu a1, a1, v1               // 3 * char ID
    lui v1, (char_costume_limits_ >> 16)
    ori v1, v1, (char_costume_limits_ & 0xFFFF)
    addu a1, a1, v1               // 3 bytes per character
    lbu v0, 0x0010(a0)             // currently selected costume
    lbu v1, 0x0000(a1)             // maximum vanilla costume ID
    sltu v1, v1, v0                // > vanilla max?
    beq v1, r0, _legal
    nop
    lbu v1, 0x0001(a1)             // first added (skips illegal gap)
    sltu v1, v0, v1                // selected < first additional?
    bne v1, r0, _fallback_zero
    nop
    lbu v1, 0x0002(a1)             // max allowed costume
    sltu v1, v1, v0                // max < selected?
    bne v1, r0, _fallback_zero
    nop
    _legal:
    sll v0, v0, 2                  // palette pointer entry offset
    jr ra
    nop
    _fallback_zero:
    or v0, r0, r0                 // valid native fallback, costume zero
    jr ra
    nop

