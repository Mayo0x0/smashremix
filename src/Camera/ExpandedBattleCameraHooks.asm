// Native patch sites; included outside Camera scope.
// K76 expanded native camera frame: entry/exit and all relocated incoming
// argument accesses must agree on 0x148 bytes. Keep the five-player loop bound
// and skip branch with this patch family. Native ROM/VRAM mapping is unchanged.
OS.patch_start(0x87454, 0x8010BC54)
addiu sp, sp, -0x148
OS.patch_end()
OS.patch_start(0x87484, 0x8010BC84)
sw a0, 0x148(sp)
sw a1, 0x14C(sp)
sw a2, 0x150(sp)
OS.patch_end()
OS.patch_start(0x874C0, 0x8010BCC0)
slti at, s1, 5
OS.patch_end()
OS.patch_start(0x874CC, 0x8010BCCC)
b 0x8010BDFC
nop
OS.patch_end()
OS.patch_start(0x8760C, 0x8010BE0C)
lw t9, 0x148(sp)
OS.patch_end()
OS.patch_start(0x87924, 0x8010C124)
lw t2, 0x14C(sp)
OS.patch_end()
OS.patch_start(0x8793C, 0x8010C13C)
lw t3, 0x150(sp)
OS.patch_end()
OS.patch_start(0x87944, 0x8010C144)
lw t4, 0x148(sp)
OS.patch_end()
OS.patch_start(0x8794C, 0x8010C14C)
lw t5, 0x14C(sp)
lw t6, 0x150(sp)
OS.patch_end()
OS.patch_start(0x87984, 0x8010C184)
lw t7, 0x148(sp)
OS.patch_end()
OS.patch_start(0x87998, 0x8010C198)
lw t8, 0x148(sp)
OS.patch_end()
OS.patch_start(0x879B4, 0x8010C1B4)
lw t0, 0x148(sp)
OS.patch_end()
OS.patch_start(0x879BC, 0x8010C1BC)
lw t1, 0x148(sp)
OS.patch_end()
OS.patch_start(0x879C4, 0x8010C1C4)
lw t2, 0x150(sp)
OS.patch_end()
OS.patch_start(0x879CC, 0x8010C1CC)
lw t3, 0x14C(sp)
OS.patch_end()
OS.patch_start(0x879FC, 0x8010C1FC)
addiu sp, sp, 0x148
OS.patch_end()
// Existing K76 native engine hook: Camera.boss_camera_hook_1_.
OS.patch_start(0x00088744, 0x8010CF44)
    j Camera.boss_camera_hook_1_
    nop
OS.patch_end()

// Existing K76 native engine hook: Camera.boss_camera_hook_2_.
OS.patch_start(0x000887A8, 0x8010CFA8)
    j Camera.boss_camera_hook_2_
    nop
OS.patch_end()

// Existing K76 native engine hook: Camera.battle_camera_dispatch_.
OS.patch_start(0x000D419C, 0x8015975C)
    jal Camera.battle_camera_dispatch_
OS.patch_end()

// Existing K76 native engine hook: Camera.battle_camera_dispatch_.
OS.patch_start(0x000D5424, 0x8015A9E4)
    jal Camera.battle_camera_dispatch_
OS.patch_end()

// Existing K76 native engine hook: Camera.battle_camera_dispatch_.
OS.patch_start(0x000D56C8, 0x8015AC88)
    jal Camera.battle_camera_dispatch_
OS.patch_end()

