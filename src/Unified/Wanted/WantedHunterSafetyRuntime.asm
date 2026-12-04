scope WantedHunterSafetyK38 {
  // @ Hook context: t5 = candidate GObj, t2 = expected bounty port.
  // Validate aligned RDRAM object and data pointers, then verify owner port.
  // Success forwards t9=fighter and t3=fighter+0xEC to competition logic.
  guard_bounty_:
    andi t1,t5,0x3
    bnez t1,_bounty_invalid
    nop
    srl t1,t5,23
    addiu t1,t1,-0x100
    bnez t1,_bounty_invalid
    nop
    lui t1,0x807F
    sltu t1,t5,t1
    beqz t1,_bounty_invalid
    nop
    lw t9,Global.gobj.DATA(t5)
    andi t1,t9,0x3
    bnez t1,_bounty_invalid
    nop
    srl t1,t9,23
    addiu t1,t1,-0x100
    bnez t1,_bounty_invalid
    nop
    lui t1,0x807F
    sltu t1,t9,t1
    beqz t1,_bounty_invalid
    nop
    lbu t1,Global.fighter.PORT(t9)
    bne t1,t2,_bounty_invalid
    nop
    lw t3,0x00EC(t9)
    j WantedHunterCompetition.wanted_check_target_state
    nop
  _bounty_invalid:
    // Target record invalid: preserve existing native target and exit.
    j WantedHunterCompetition._finish
    nop

  // @ Hook context: t7 = candidate GObj, t5 = bounty GObj, t4 = scan counter.
  // Reject self and invalid pointers; expected port = 4 - t4.
  // Accepted path forwards fighter pointer in t9.
  guard_candidate_:
    beq t7,t5,_candidate_invalid
    nop
    andi t1,t7,0x3
    bnez t1,_candidate_invalid
    nop
    srl t1,t7,23
    addiu t1,t1,-0x100
    bnez t1,_candidate_invalid
    nop
    lui t1,0x807F
    sltu t1,t7,t1
    beqz t1,_candidate_invalid
    nop
    lw t9,Global.gobj.DATA(t7)
    andi t1,t9,0x3
    bnez t1,_candidate_invalid
    nop
    srl t1,t9,23
    addiu t1,t1,-0x100
    bnez t1,_candidate_invalid
    nop
    lui t1,0x807F
    sltu t1,t9,t1
    beqz t1,_candidate_invalid
    nop
    // Native roster slot must still own the fighter's port.
    addiu t1,r0,4
    subu t1,t1,t4
    lbu t0,Global.fighter.PORT(t9)
    bne t0,t1,_candidate_invalid
    nop
    j WantedHunterCompetition.wanted_check_candidate_self_and_platform
    nop
  _candidate_invalid:
    j WantedHunterCompetition._next
    nop

  guard_filter_:
    // No new global state. Temporaries restored on either exit.
    addiu sp,sp,-0x8
    sw t0,0(sp)
    sw t6,4(sp)
    andi t5,t3,0x3
    bnez t5,_filter_invalid
    nop
    lui t5,0x807F
    sltu t5,t3,t5
    beqz t5,_filter_invalid
    nop
    lui t5,((Global.vs.p1 + Global.vs.P_GOBJ + 0x8000) >> 16)
    addiu t5,t5,((Global.vs.p1 + Global.vs.P_GOBJ) & 0xFFFF)
    addiu t0,r0,4
  _filter_scan:
    lbu t6,-0x36(t5)
    sltiu t6,t6,2
    beqz t6,_filter_next
    lw t6,0(t5)
    beq t6,t3,_filter_found
    nop
  _filter_next:
    addiu t0,t0,-1
    bnez t0,_filter_scan
    addiu t5,t5,Global.vs.P_DIFF
    b _filter_invalid
    nop
  _filter_found:
    lw t3,0x0084(t3)
    andi t5,t3,0x3
    bnez t5,_filter_invalid
    nop
    lui t5,0x807F
    sltu t5,t3,t5
    beqz t5,_filter_invalid
    nop
    srl t5,t3,23
    addiu t5,t5,-0x100
    bnez t5,_filter_invalid
    nop
    lui t5,0x807F
    sltu t5,t3,t5
    beqz t5,_filter_invalid
    nop
    addiu t5,r0,4
    subu t5,t5,t0
    lbu t6,0x000D(t3)
    bne t6,t5,_filter_invalid
    nop
    lw t6,4(sp)
    lw t0,0(sp)
    addiu sp,sp,8
    j WantedHunterCompetition.wanted_read_candidate_port
    nop
  _filter_invalid:
    lw t6,4(sp)
    lw t0,0(sp)
    addiu sp,sp,8
    j WantedHunterCompetition._fallback
    nop
}

fill 0x40, 0 // existing zero padding between named owners
validate_release_owner_:
    addiu sp, sp, -0x10
    sw t5, 0x0(sp)
    sw t6, 0x4(sp)
    sw t7, 0x8(sp)
    sw r0, 0xc(sp)
    b validate_native_owner_gobj_
    nop // retained zero delay slot
validate_projectile_owner_:
    addiu sp, sp, -0x10
    sw t5, 0x0(sp)
    sw t6, 0x4(sp)
    sw t7, 0x8(sp)
    addiu t7, r0, 0x1
    sw t7, 0xc(sp)
// Shared validation entry: t2 = owner GObj. Caller-specific flag at sp+0xC
// selects release or projectile continuation. Scan four native match records;
// return t2 = matching validated fighter struct or zero to the selected path.
validate_native_owner_gobj_:
    beqz t2, invalid_native_owner_
    nop // retained zero delay slot
    andi t5, t2, 0x3
    bnez t5, invalid_native_owner_
    nop // retained zero delay slot
    srl t5, t2, 0x17
    addiu t5, t5, -0x100
    bnez t5, invalid_native_owner_
    nop // retained zero delay slot
    lui t5, 0x807f
    sltu t5, t2, t5
    beqz t5, invalid_native_owner_
    nop // retained zero delay slot
    lui t5, ((Global.vs.p1 + Global.vs.P_GOBJ + 0x8000) >> 16)
    addiu t5, t5, ((Global.vs.p1 + Global.vs.P_GOBJ) & 0xFFFF)
    addiu t6, r0, 0x4
scan_native_port_:
    lbu t7, -0x36(t5)
    sltiu t7, t7, 0x2
    beqz t7, next_native_port_
    lw t7, 0x0(t5)
    beq t7, t2, validate_owner_fighter_
    nop // retained zero delay slot
next_native_port_:
    addiu t6, t6, -0x1
    bnez t6, scan_native_port_
    addiu t5, t5, Global.vs.P_DIFF
    b invalid_native_owner_
    nop // retained zero delay slot
validate_owner_fighter_:
    lw t2, Global.gobj.DATA(t2)
    beqz t2, invalid_native_owner_
    nop // retained zero delay slot
    andi t7, t2, 0x3
    bnez t7, invalid_native_owner_
    nop // retained zero delay slot
    srl t7, t2, 0x17
    addiu t7, t7, -0x100
    bnez t7, invalid_native_owner_
    nop // retained zero delay slot
    lui t7, 0x807f
    sltu t7, t2, t7
    beqz t7, invalid_native_owner_
    nop // retained zero delay slot
    addiu t7, r0, 0x4
    subu t7, t7, t6
    lbu t5, Global.fighter.PORT(t2)
    bne t5, t7, invalid_native_owner_
    nop // retained zero delay slot
    b return_validated_owner_
    nop // retained zero delay slot
invalid_native_owner_:
    or t2, r0, r0
return_validated_owner_:
    lw t7, 0xc(sp)
    bnez t7, return_projectile_owner_
    nop // retained zero delay slot
    lw t7, 0x8(sp)
    lw t6, 0x4(sp)
    lw t5, 0x0(sp)
    j AllGunsGameplay.validated_release_owner_
    addiu sp, sp, 0x10
return_projectile_owner_:
    lw t7, 0x8(sp)
    lw t6, 0x4(sp)
    lw t5, 0x0(sp)
    j AllGunsGameplay.validated_projectile_owner_
    addiu sp, sp, 0x10
validate_direct_attacker_:
    andi t1, s7, 0x3
    bnez t1, invalid_direct_attacker_
    nop // retained zero delay slot
    srl t1, s7, 0x17
    addiu t1, t1, -0x100
    bnez t1, invalid_direct_attacker_
    nop // retained zero delay slot
    lui t1, 0x807f
    sltu t1, s7, t1
    beqz t1, invalid_direct_attacker_
    nop // retained zero delay slot
    lbu t2, 0xd(s7)
    sltiu t1, t2, 0x4
    beqz t1, invalid_direct_attacker_
    nop // retained zero delay slot
    lui t1, 0x800a
    addiu t1, t1, 0x4d80
find_attacker_port_:
    beqz t2, validate_attacker_gobj_
    nop // retained zero delay slot
    addiu t1, t1, 0x74
    addiu t2, t2, -0x1
    b find_attacker_port_
    nop // retained zero delay slot
validate_attacker_gobj_:
    lbu t2, -0x36(t1)
    sltiu t2, t2, 0x2
    beqz t2, invalid_direct_attacker_
    nop // retained zero delay slot
    lw t1, 0x0(t1)
    beqz t1, invalid_direct_attacker_
    nop // retained zero delay slot
    andi t2, t1, 0x3
    bnez t2, invalid_direct_attacker_
    nop // retained zero delay slot
    srl t2, t1, 0x17
    addiu t2, t2, -0x100
    bnez t2, invalid_direct_attacker_
    nop // retained zero delay slot
    lui t2, 0x807f
    sltu t2, t1, t2
    beqz t2, invalid_direct_attacker_
    nop // retained zero delay slot
    lw t1, 0x84(t1)
    bne t1, s7, invalid_direct_attacker_
    nop // retained zero delay slot
    addiu t2, r0, 0x1
    j AllGunsGameplay.validated_direct_attacker_
    nop // retained zero delay slot
invalid_direct_attacker_:
    or t2, r0, r0
    j AllGunsGameplay.validated_direct_attacker_
    nop // retained zero delay slot

fill 0xC, 0 // existing zero padding between named owners
