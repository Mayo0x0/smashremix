// Native BR-only HUD tail. The common constructor already restores f20 in
// its preceding delay slot. No Draft King or WANTED callback is installed.
scope K76BRNativeHudTail {
    finish_:
        lw ra, 0x0054(sp)
        j Global.native_entry.hud.setup_native_resume
        nop
}
