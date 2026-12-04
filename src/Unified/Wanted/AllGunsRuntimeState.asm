scope AllGunsGameplay {
    blocked_shot_return_:
        lw t5,0x14(sp)
        lw t4,0x10(sp)
        lw t3,0x0C(sp)
        lw t2,0x08(sp)
        lw t1,0x04(sp)
        lw t0,0x00(sp)
        addiu sp,sp,0x20
        j Item.GoldenGun.projectile_no_ammo_fgm_fix._return
        nop
}
