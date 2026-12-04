scope DKSafetyGateLive {
    register_process_:
        // 805B5D84 replaced the s4 restore with a JAL.  Caller stack is
        // unchanged here, so restore s4 from that saved frame.
        lw s4, 0x2C(sp)
        // The upper bit of roster_mask is our registration sentinel. Only
        // low four bits represent actual players, and safe_callback_ masks
        // to 0x000F. Existing begin_ clears roster_mask for every new match.
        li t0, roster_mask
        lw t1, 0(t0)
        bltz t1, _registered
        nop
        addiu sp, sp, -0x20
        sw ra, 0x1C(sp)
        addiu a0, r0, 0x03F9       // dedicated DK logic-only GObj ID
        li a1, process_tick_
        addiu a2, r0, 0x000B       // native VS logic linked list
        jal Render.CREATE_OBJECT_             // native GObj.proc.add
        lui a3, 0x8000
        lw ra, 0x1C(sp)
        addiu sp, sp, 0x20
        beqz v0, _registered        // don't mark a failed registration
        nop
        li t0, roster_mask
        lw t1, 0(t0)
        lui t2, 0x8000
        or t1, t1, t2
        sw t1, 0(t0)
    _registered:
        jr ra
        nop

    process_tick_:
        // Procs may outlive one scene edge: never run DK rules in another
        // mode, even if its old phase was nonzero.
        addiu sp, sp, -0x20
        sw ra, 0x1C(sp)
        sw s0, 0x18(sp)
        sw s1, 0x14(sp)
        sw s2, 0x10(sp)
        li t0, VersusModeState.draft_selected
        lw t1, 0(t0)
        beqz t1, _proc_return
        nop
    if !{defined DK_NATIVE_ONLY} {
        li t0, VersusModeState.br_mode_flag         // BR mode active (also fences WANTED)
        lw t1, 0(t0)
        bnez t1, _proc_return
        nop
    }
        li t0, Global.current_screen
        lbu t1, 0(t0)
        addiu t2, r0, 0x16
        bne t1, t2, _proc_return
        nop
        // tick_ checks live stockpile/gate phase and ongoing game_status.
        jal DraftKingCore.tick_
        nop
    _proc_return:
        lw s2, 0x10(sp)
        lw s1, 0x14(sp)
        lw s0, 0x18(sp)
        lw ra, 0x1C(sp)
        jr ra
        addiu sp, sp, 0x20
}

fill 0x24, 0 // existing zero padding between named owners
scope DraftKingPhase1NativeAdapter {
    credited_native_:
        addiu sp,sp,-0x30
        sw ra,0x2C(sp)
        sw s0,0x28(sp)
        sw s1,0x24(sp)
        sw s2,0x20(sp)
        sw a0,0x1C(sp)
        sw a1,0x18(sp)
        addiu v0,r0,0
        sltiu t0,a0,4
        beqz t0,_award_exit
        nop
        sltiu t0,a1,4
        beqz t0,_award_exit
        nop
        beq a0,a1,_award_exit
        nop
        beqz a2,_award_exit
        nop
        li t0,DraftKingCore.phase
        lw t0,0(t0)
        addiu t1,r0,1
        bne t0,t1,_award_exit
        nop
        li t0,VersusModeState.draft_selected
        lw t0,0(t0)
        beqz t0,_award_exit
        nop
    if !{defined DK_NATIVE_ONLY} {
        li t0,VersusModeState.br_mode_flag
        lw t0,0(t0)
        bnez t0,_award_exit
        nop
    }
        // a2 + a0*0x74 = a2 + (a0*128 - a0*12)
        sll t0,a0,7
        sll t1,a0,3
        sll t2,a0,2
        addu t1,t1,t2
        subu t0,t0,t1
        addu s1,a2,t0
        lw s0,0x78(s1)
        beqz s0,_award_exit
        nop
        lw s0,0x84(s0)
        beqz s0,_award_exit
        nop
        lbu t0,0x14(s0)
        sltiu t1,t0,254
        beqz t1,_award_exit
        nop
        lbu t0,0x2B(s1)
        sltiu t1,t0,254
        beqz t1,_award_exit
        nop
        // No native change until core accepts exactly one KO.
        lw a0,0x1C(sp)
        lw a1,0x18(sp)
        jal DraftKingCore.credited_ko_
        nop
        beqz v0,_award_exit
        nop
        lbu t0,0x14(s0)
        addiu t0,t0,1
        sb t0,0x14(s0)
        lbu t0,0x2B(s1)
        addiu t0,t0,1
        sb t0,0x2B(s1)
        addiu v0,r0,1
    _award_exit:
        lw s2,0x20(sp)
        lw s1,0x24(sp)
        lw s0,0x28(sp)
        lw ra,0x2C(sp)
        jr ra
        addiu sp,sp,0x30

    // Stock-loss suppression is called before native elimination decisions;
    // never defer this helper until after the victim's death animation.
    retain_victim_:
        addiu v0,r0,0
        sltiu t0,a0,4
        beqz t0,_retain_exit
        nop
        beqz a1,_retain_exit
        nop
        beqz a2,_retain_exit
        nop
        li t0,DraftKingCore.phase
        lw t1,0(t0)
        addiu t2,r0,1
        beq t1,t2,_retain_continue
        nop
        addiu t2,r0,2
        bne t1,t2,_retain_exit
        nop
    _retain_continue:
        li t1,VersusModeState.draft_selected
        lw t1,0(t1)
        beqz t1,_retain_exit
        nop
    if !{defined DK_NATIVE_ONLY} {
        li t1,VersusModeState.br_mode_flag
        lw t1,0(t1)
        bnez t1,_retain_exit
        nop
    }
        sll t1,a0,2
        addiu t2,t0,0x10
        addu t2,t2,t1
        lw t3,0(t2)              // personal stocks earned, 0-based
        sltiu t4,t3,255
        beqz t4,_retain_exit
        nop
        sb t3,0x14(a1)
        sll t1,a0,7
        sll t2,a0,3
        sll t4,a0,2
        addu t2,t2,t4
        subu t1,t1,t2
        addu t1,a2,t1
        sb t3,0x2B(t1)
        addiu v0,r0,1
    _retain_exit:
        jr ra
        nop
}


fill 0x128, 0 // original zero-filled gap between WANTED routines
