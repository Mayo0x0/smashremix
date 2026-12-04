scope WantedBountyRushCore {
  scene_setup_bridge_:
    addiu sp,sp,-0x10
    sw ra,0x0C(sp)
    jal Render.setup_                // exactly original Render.setup_
    nop
    li t0,VersusModeState.wanted_selected
    lw t1,0(t0)
    beqz t1,_done
    nop
    // Native scene lifecycle: returning to VS clears only the WANTED mode
    // identity, not the shared stock selection. No VS-stock restoration.
    lui t0,0x800A
    lbu t1,0x4AD0(t0)
    addiu t2,r0,0x09
    beq t1,t2,_clear_mode
    addiu t2,r0,0x15
    bne t1,t2,_done
    nop
    // CSS variant captured only on the WANTED stage-select edge.
    // Existing LI expands to two words: JAL+NOP keeps this site's size.
    lui t0,(WantedBountyRushCore.roster_mask >> 16)
    ori t0,t0,(WantedBountyRushCore.roster_mask & 0xFFFF)
    sw r0,0(t0)
    sw r0,4(t0)
    addiu t1,r0,-1
    sw t1,8(t0)
    sw r0,12(t0)
    sw r0,16(t0)                // clear KO telemetry for this new match
    sw t1,20(t0)                // t1 already -1: no credited winner yet
  _done:
    lw ra,0x0C(sp)
    jr ra
    addiu sp,sp,0x10
  _clear_mode:
    // Identity reset without executing the NEXT module's writable data.
    // K69 placed a branch at 0x805B57FC whose delay slot was 0x805B5800,
    // DraftKingCore.phase.  Once phase was nonzero, that DATA was executed
    // as an instruction (reserved-instruction exception at the branch PC).
    // Exactly four instructions end at 0x805B57FC; 805B5800 is never run.
    lui t0,(((VersusModeState.wanted_selected) + 0x8000) >> 16)
    sw r0,VersusModeState.wanted_selected & 0xFFFF(t0)
    j _done
    nop
}
