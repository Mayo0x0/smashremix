        private_hud_check_stack_store_port:
        addiu t0, r0, 0x4
        bne v1, t0, private_hud_resume_native_stack_store
        nop
        sw r0, 0x54(sp)
        j Global.native_entry.hud.record_stack_store_resume
        nop
    private_hud_resume_native_stack_store:
        sw v1, 0x54(sp)
        j Global.native_entry.hud.record_stack_store_resume
        nop
