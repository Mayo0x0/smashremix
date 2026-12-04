    // Existing target eligibility comparison.
    check_target_eligibility_:
        beqz a0, target_eligibility_return_invalid_inputs
        nop
        beqz a1, target_eligibility_return_invalid_inputs
        nop
        beqz a2, target_eligibility_return_invalid_inputs
        nop
        lw t0, 0x78(a0)
        beqz t0, target_eligibility_return_invalid_inputs
        nop
        lui t3, 0x8000
        sltu at, t0, t3
        bnez at, target_eligibility_return_invalid_inputs
        lui t3, 0x8080
        sltu at, t0, t3
        beqz at, target_eligibility_return_invalid_inputs
        andi t3, t0, 0x3
        bnez t3, target_eligibility_return_invalid_inputs
        nop
        lw t1, 0x78(a1)
        beqz t1, target_eligibility_return_invalid_inputs
        nop
        lui t3, 0x8000
        sltu at, t1, t3
        bnez at, target_eligibility_return_invalid_inputs
        lui t3, 0x8080
        sltu at, t1, t3
        beqz at, target_eligibility_return_invalid_inputs
        andi t3, t1, 0x3
        bnez t3, target_eligibility_return_invalid_inputs
        nop
        lwc1 f0, 0x0(t0)
        lwc1 f2, 0x0(t1)
        sub.s f4, f2, f0
        mtc1 r0, f6
        lw t2, 0x10(a2)
        bgtz t2, target_eligibility_compare_facing_right
        nop
        bltz t2, target_eligibility_compare_facing_left
        nop
        b target_eligibility_return_geometry_rejected
        nop
    target_eligibility_compare_facing_right:
        c.le.s f4, f6
        nop
        bc1t target_eligibility_return_geometry_rejected
        nop
        b target_eligibility_return_accepted
        nop
    target_eligibility_compare_facing_left:
        c.le.s f6, f4
        nop
        bc1t target_eligibility_return_geometry_rejected
        nop
    target_eligibility_return_accepted:
        addiu v0, r0, 0x1
        jr ra
        or v1, r0, r0
    target_eligibility_return_geometry_rejected:
        or v0, r0, r0
        jr ra
        addiu v1, r0, 0x19
    target_eligibility_return_invalid_inputs:
        or v0, r0, r0
        jr ra
        addiu v1, r0, 0x1a
    if pc() - check_target_eligibility_ != 0xF0 {
        error "check_target_eligibility_ recovered size changed"
    }

    // Existing contact search wrapper used by the command module.
