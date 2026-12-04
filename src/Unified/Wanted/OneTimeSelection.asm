scope WantedBountyRushCore {
  select_once_:
    li t0,initialized
    lw t1,0(t0)
    bnez t1,_return
    nop
    li t3,0x800A4D80 // first VS native GObj slot
    or t4,r0,r0     // port 0..3
    or t5,r0,r0     // roster bitmask
    or t6,r0,r0     // roster count
  _roster_loop:
    // Native match entry P1 starts at 800A4D28; GObj pointer is at +0x58.
    // Player type byte is entry+0x22 = -0x36 relative to this GObj slot.
    // 0=human, 1=CPU, 2=inactive. Old fighter pointers can survive CSS edits.
    lbu t8,-0x36(t3)
    sltiu t8,t8,2
    beqz t8,_roster_next
    lw t7,0(t3)          // safe branch delay: only reads the slot pointer
    beqz t7,_roster_next
    nop
    lw t8,Global.gobj.DATA(t7)    // fighter struct must be genuine 0x80000000..0x807FFFFF
    addiu t9,r0,1
    srl t8,t8,23        // 0x80000000..0x807FFFFF => 0x100 after shift
    addiu t8,t8,-0x100
    bnez t8,_roster_next
    sllv t9,t9,t4      // computed even for rejected pointer; no side effects
    or t5,t5,t9
    addiu t6,t6,1
  _roster_next:
    addiu t4,t4,1
    sltiu t7,t4,4 // native VS slots are P1..P4
    bnez t7,_roster_loop
    addiu t3,t3,0x74 // branch delay slot, always advances native slot
    // M5E roster guard: only four native VS fighter slots.
    // No cross-mode fighter ownership or constructor dependency.
    sltiu t7,t6,2
    bnez t7,WantedBountyRushCore._return
    // Delay slot of this branch is the first half of li t0,roster_mask.
    li t0,roster_mask
    sw t5,0(t0)
    sw t6,4(t0)
    // Continue only after at least two native P1..P4 fighters exist.
    addiu sp,sp,-0x10
    sw ra,0x0C(sp)
    or a0,t5,r0                // native fighter mask: bits 0..3
    jal choose_history_
    nop
    li t0,roster_mask
    sw v0,8(t0)                // selected zero-based port
    addiu t1,r0,1
    sw t1,12(t0)               // selection complete, only once per match
    lw ra,0x0C(sp)
    addiu sp,sp,0x10
  _return:
    jr ra
    nop
}
