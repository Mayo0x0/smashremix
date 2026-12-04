scope WantedBountyRushK26Planner {
  _one_side:
    // One-sided blocker scoring: determine whether selected travel
    // corridor is presently occupied within native attack range.
    mtc1 r0,f12
    c.lt.s f14,f12
    bc1f _on_right
    nop
    neg.s f14,f14
    c.lt.s f14,f16
    bc1f _next
    nop
    mov.s f16,f14
    b _next
    nop
  _on_right:
    c.lt.s f14,f18
    bc1f _next
    nop
    mov.s f18,f14
  _next:
    addiu t8,t8,-1
    bnez t8,_scan
    addiu t9,t9,0x74
    beqz t7,_exit
    nop

    lui t0,(((WantedBountyRushCore.history_reserved1) + 0x8000) >> 16)
    lw t5,WantedBountyRushCore.history_reserved1 & 0xFFFF(t0)             // old commitment
    lw t6,WantedBountyRushCore.history_pick_count & 0xFFFF(t0)             // native history selection serial
    srl t1,t5,16
    andi t2,t6,0xFFFF
    bne t1,t2,_replan
    nop
    andi t1,t5,3                 // 1 = left, 2 = right
    beqz t1,_replan
    nop
    srl t3,t5,8
    andi t3,t3,0xFF             // frames left to commitment
    beqz t3,_replan
    nop
    addiu t5,t5,-0x100
    sw t5,WantedBountyRushCore.history_reserved1 & 0xFFFF(t0)
    lw t2,WantedBountyRushCore.history_reserved0 & 0xFFFF(t0)
    mtc1 t2,f14                 // persisted goal X
    b _go
    nop

  _replan:
    // Choose endpoint with more worst-case separation from ALL hunters.
    // Do not choose a currently pressured ledge as the goal merely
    // because hunters are all on its inward side.
    addiu t1,r0,1               // default choose LEFT
    c.lt.s f6,f8                // right anchor safer than left?
    bc1f _corner_override
    nop
    addiu t1,r0,2               // choose RIGHT
  _corner_override:
    lui t2,0x4360               // 224 world units of nearest pressure
    mtc1 t2,f12
    c.lt.s f10,f12
    bc1f _select_goal
    nop
    // Evaluate a broad corner BAND, not a one-pixel ledge boundary.
    // When cornered, prefer the route across the opponent to open stage.
    lui t2,0x42C8                  // 100f corner band from anchor
    mtc1 t2,f14
    sub.s f12,f4,f14
    c.lt.s f12,f0
    bc1t _force_left
    nop
    add.s f12,f2,f14
    c.lt.s f0,f12
    bc1t _force_right
    nop
    b _select_goal
    nop
  _force_left:
    addiu t1,r0,1
    b _select_goal
    nop
  _force_right:
    addiu t1,r0,2
  _select_goal:
    addiu t3,r0,128             // commit for ~2 seconds at 60 fps
    addiu t2,r0,2
    beq t1,t2,_goal_right
    nop
    mov.s f14,f2
    b _save_goal
    nop
  _goal_right:
    mov.s f14,f4
  _save_goal:
    mfc1 t2,f14
    sw t2,WantedBountyRushCore.history_reserved0 & 0xFFFF(t0)
    lw t2,WantedBountyRushCore.history_pick_count & 0xFFFF(t0)
    sll t2,t2,16
    sll t3,t3,8
    or t2,t2,t3
    or t2,t2,t1
    sw t2,WantedBountyRushCore.history_reserved1 & 0xFFFF(t0)

  _go:
    sub.s f12,f14,f0             // signed target - current X
    abs.s f14,f12
    lui t2,0x4230               // ~44 units destination tolerance
    mtc1 t2,f6
    c.lt.s f14,f6
    bc1f _direction
    nop
    // Arrived at an anchor. Do not freeze at a 'safe' edge. Patrol
    // 120 units back toward stage center if nobody threatens nearby;
    // replan immediately under pressure. The side/goal are still saved.
    lw t2,WantedBountyRushCore.history_reserved1 & 0xFFFF(t0)
    andi t3,t2,4                 // mini-route already completed?
    bnez t3,_expire_goal
    nop
    lui t3,0x4370                // 240 world units
    mtc1 t3,f6
    c.lt.s f10,f6
    bc1t _expire_goal            // threatened: select a fresh safe lane
    nop
    // Build a temporary short safe-area repositioning leg.
    andi t3,t2,3
    addiu t5,r0,1
    beq t3,t5,_mini_from_left
    nop
    lui t5,0x42F0                // 120f inward from right
    mtc1 t5,f6
    sub.s f14,f0,f6
    c.lt.s f14,f2
    bc1f _store_mini
    nop
    mov.s f14,f2
    b _store_mini
    nop
    j WantedBountyRushK26Planner._mini_from_left
    // The next existing instruction is the K76 delay-slot word.
  _mini_from_left:
    lui t5,0x42F0
    mtc1 t5,f6
    add.s f14,f0,f6
    c.lt.s f4,f14
    bc1f _store_mini
    nop
    mov.s f14,f4
  _store_mini:
    mfc1 t3,f14
    sw t3,WantedBountyRushCore.history_reserved0 & 0xFFFF(t0)
    lui t3,0xFFFF
    and t2,t2,t3                 // retain selection serial
    ori t2,t2,0x4604            // 70 frames, mini-goal flag
    lw t3,WantedBountyRushCore.history_reserved1 & 0xFFFF(t0)
    andi t3,t3,3                // retain safe side
    or t2,t2,t3
    sw t2,WantedBountyRushCore.history_reserved1 & 0xFFFF(t0)
    b _go
    nop
  _expire_goal:
    lui t3,0xFFFF
    and t2,t2,t3
    sw t2,WantedBountyRushCore.history_reserved1 & 0xFFFF(t0)
    sb r0,0x01C8(s0)
    b _exit
    nop
  _direction:
    mtc1 r0,f6
    c.lt.s f12,f6
    bc1t _go_left
    nop
    // Escape RIGHT if route is not immediately occupied by a hunter.
    lui t2,0x4320               // 160 units = native fight boundary
    mtc1 t2,f6
    c.lt.s f18,f6
    bc1t _exit                   // native level-10 combat while blocked
    nop
    addiu t3,r0,76              // native-scale stick, no speed buff
    b _move
    nop
  _go_left:
    lui t2,0x4320
    mtc1 t2,f6
    c.lt.s f16,f6
    bc1t _exit                   // preserve native attack/defense input
    nop
    addiu t3,r0,-76
  _move:
    sb t3,0x01C8(s0)             // override only horizontal move
  _exit:
    j WantedBountyRushCPUSafe._exit
    // The next routine begins in the existing K76 delay slot.
}

scope WantedHunterCompetition {
  choose_target_:
    // Inputs: s0=current hunter FT; t2=bounty port (0..3).
    // Executed after native ftComputerUpdateInputs: T- and F-temp registers
    // are caller-save and return uses only native restored S0/SP/RA.
    lw t8,0x00EC(s0)            // current supporting stage ID
    bltz t8,_finish            // -1 = airborne, preserve recovery
    lw t3,0x0078(s0)
    beqz t3,_finish
    nop
    lwc1 f0,0(t3)               // hunter X
    lwc1 f2,4(t3)               // hunter Y
    lui t3,0x800A
    addiu t3,t3,0x4D80
    sll t4,t2,7
    sll t5,t2,3
    subu t4,t4,t5
    sll t5,t2,2
    subu t4,t4,t5
    addu t3,t3,t4
    lw t5,0(t3)                 // bounty GObj
    srl t4,t5,23                 // also rejects null
    addiu t4,t4,-0x100
    bnez t4,_finish
    nop
    j WantedHunterSafetyK38.guard_bounty_
    nop
    wanted_check_target_state:
    bne t3,t8,_bounty_only
    lw t3,0x0078(t9)
    beqz t3,_bounty_only
    nop
    lwc1 f4,0(t3)               // bounty X
    sub.s f8,f4,f0              // direction to bounty
    abs.s f18,f8                // bounty horizontal separation
    lui t3,0x42C0               // 96 vertical units
    mtc1 t3,f16
    mov.s f6,f18               // candidates must beat bounty distance
    lui t3,0x800A
    addiu t3,t3,0x4D80
    addiu t4,r0,4
    or t6,r0,r0                 // best rival GObj, or zero
  _scan:
    lbu t7,-0x36(t3)           // live native slot types HMN=0 CPU=1
    sltiu t7,t7,2
    beqz t7,_next
    lw t7,0(t3)                 // contender GObj
    beqz t7,_next
    nop
    j WantedHunterSafetyK38.guard_candidate_
    nop
    beqz t9,_next
    nop
    wanted_check_candidate_self_and_platform:
    beq t9,s0,_next             // never target self
    lw t1,0x00EC(t9)
    bne t1,t8,_next             // same supporting platform required
    lw t1,0x0078(t9)
    beqz t1,_next
    nop
    lwc1 f10,0(t1)              // contender X
    lwc1 f12,4(t1)              // contender Y
    sub.s f12,f12,f2
    abs.s f12,f12
    c.lt.s f12,f16              // ignore vertically distant rivals
    bc1f _next
    sub.s f10,f10,f0            // contender relative X
    mul.s f12,f8,f10            // positive means same direction
    mtc1 r0,f14
    c.lt.s f14,f12
    bc1f _next
    abs.s f10,f10
    c.lt.s f10,f18              // strictly between hunter and bounty
    bc1f _next
    c.lt.s f10,f6              // prefer nearest rival to clear path
    bc1f _next
    nop
    mov.s f6,f10
    or t6,t7,r0
  _next:
    addiu t4,t4,-1
    bnez t4,_scan
    addiu t3,t3,0x74
    bnez t6,_set
    nop
  _bounty_only:
    or t6,t5,r0
  _set:
    sw t6,0x01FC(s0)            // native target GObj (no attack-input edits)
  _finish:
    j WantedBountyRushCPUSafe._exit
    nop

  filter_candidate_:
    // Inputs from K27: v0=1 find (CPU FT s1), 0 wait (CPU FT a2);
    // t1=bounty port; t4=candidate port. Native stack and list intact.
    // Restrict native candidate acquisition to the selected target.
    beqz v0,_wait
    or t5,a2,r0
    or t5,s1,r0
  _wait:
    lw t3,0x01FC(t5)
    beqz t3,_fallback
    srl t5,t3,23
    addiu t5,t5,-0x100
    bnez t5,_fallback
    nop
    j WantedHunterSafetyK38.guard_filter_
    nop
    nop
    wanted_read_candidate_port:
    lbu t3,0x000D(t3)
    b _compare
    nop
  _fallback:
    or t3,t1,r0                  // invalid/no incumbent => bounty
  _compare:
    // K71: far native _allow is >128 KiB away; branch locally to
    // a dedicated J trampoline in the second verified legacy gap.
    beq t3,t4,_allow_far
    nop
    j WantedBountyRushCPUSafe._reject
    nop
}

fill 0x20, 0 // existing zero gap before WANTED resident routines
fill 0x520,0
// Reclaim the superseded DK-only menu implementation in its established
// allocation. Leave 805B5300..530F flags and 805B5780 onward untouched.

fill 0xC0, 0 // existing zero padding between named owners
scope WantedBountyRushK26Planner {
  plan_:
    // Non-grounded states (0x00EC=-1) must retain native air recovery.
    lw t1,0x00EC(s0)
    addiu t2,r0,-1
    beq t1,t2,_exit
    nop
    lw t6,0x0078(s0)
    beqz t6,_exit
    nop
    lwc1 f0,0(t6)                 // bounty world X
    lwc1 f2,0x0218(s0)            // left native ledge bound
    lwc1 f4,0x0220(s0)            // right native ledge bound
    c.lt.s f2,f4
    bc1f _exit
    nop
    // Choose inward anchors 128 units from each ledge.
    lui t1,0x4300                 // 128.0f
    mtc1 t1,f14
    add.s f2,f2,f14              // left target
    sub.s f4,f4,f14              // right target
    c.lt.s f2,f4
    bc1f _exit                   // narrow/missing platform: native AI
    nop

    // Threat scores = MIN horizontal separation of every living native
    // participant from each candidate; also track nearest attack blocker
    // on each side of the bounty for level-10 combat handoff.
    lui t1,0x7F80                 // +inf
    mtc1 t1,f6                    // left min separation
    mtc1 t1,f8                    // right min separation
    mtc1 t1,f10                   // nearest hunter overall
    mtc1 t1,f16                   // nearest hunter on bounty's left
    mtc1 t1,f18                   // nearest hunter on bounty's right
    lui t9,0x800A
    addiu t9,t9,0x4D80            // roster[0].GObj
    addiu t8,r0,4
    or t7,r0,r0                   // number of valid hunter positions
  _scan:
    lbu t1,-0x36(t9)             // native HMN=0, CPU=1, NA=2
    sltiu t1,t1,2
    beqz t1,_next
    lw t5,0(t9)
    beqz t5,_next
    nop
    srl t1,t5,23
    addiu t1,t1,-0x100
    bnez t1,_next
    nop
    lw t5,0x0084(t5)             // GObj -> FTStruct
    beqz t5,_next
    nop
    beq t5,s0,_next
    nop
    srl t1,t5,23
    addiu t1,t1,-0x100
    bnez t1,_next
    nop
    lw t5,0x0078(t5)             // hunter world-position ptr
    srl t1,t5,23
    addiu t1,t1,-0x100
    bnez t1,_next
    nop
    lwc1 f12,0(t5)
    addiu t7,t7,1
    sub.s f14,f12,f2             // hunter - left destination
    abs.s f14,f14
    c.lt.s f14,f6
    bc1f _score_right
    nop
    mov.s f6,f14
  _score_right:
    sub.s f14,f12,f4
    abs.s f14,f14
    c.lt.s f14,f8
    bc1f _score_current
    nop
    mov.s f8,f14
  _score_current:
    sub.s f14,f12,f0             // signed hunter - bounty
    abs.s f12,f14
    c.lt.s f12,f10
    bc1f _one_side
    nop
    mov.s f10,f12
    j WantedBountyRushK26Planner._one_side
    nop
}

fill 0x30, 0 // existing zero padding between named owners
scope WantedHunterCompetition {
  _allow_far:
    j WantedBountyRushCPUSafe._allow
    nop
}

fill 0x98, 0 // existing zero padding between named owners
