// WANTED: All Guns — integrated gameplay owner.
// Hooks: match-start GoldenEye gun assignment for four native ports;
// opening 300-frame lockout and 300-frame per-shot timers; drop/throw guards;
// fighter/projectile collision filters; blocked-shot native cleanup.
//
// Code and per-port deadlines live in their accepted K76 fixed slots.
// The match-start hook is owned by Item.asm; the native projectile and
// item-collision hooks below retain original game-ROM hook locations.
// Per-port cooldowns belong to next_fire_frame_; no heap-floor writes here.
// Existing CPU behavior is unchanged. P5 and special-capture regressions
// remain separately documented as testing/feature-scope limitations.
pushvar origin,base
// This is the native Ray Gun shoot dispatcher, BEFORE its native ammo
// check. Original displaced LHU T7,0x33E(V0) is supplied by shot_gate_.
// Native ADDIU T8,T8,-0x79A0 remains the original JAL delay slot.
origin 0x000C1A50
base 0x80147010
jal AllGunsGameplay.shot_gate_
pullvar base,origin

pushvar origin,base
// Keep the GoldenEye weapon held while an All Guns hunter is alive.
// 0x80172AEC = native dropped/knocked-away item release entry.
// 0x80172B78 = native voluntary item throw entry.
// The native 2-instruction prologues are relocated verbatim to the
// delegate paths; no broad global table rewrite is necessary.
// KO/dead fighter actions 0..4 deliberately delegate to native cleanup.
origin 0x000ED52C
base 0x80172AEC
j AllGunsGameplay.guard_drop_entry_
nop
origin 0x000ED5B8
base 0x80172B78
j AllGunsGameplay.guard_throw_entry_
nop
pullvar base,origin

// Fighter collision interception, preserve displaced LBU in helper.
pushvar origin,base
origin 0x000600FC
base 0x800E48FC
jal AllGunsGameplay.guard_direct_collision_
lw s7,0x0084(t3)
pullvar base,origin

// Projectile-to-fighter collision guard: leave native GoldenEye bullets intact.
pushvar origin,base
origin 0x00060730
base 0x800E4F30
jal AllGunsGameplay.guard_projectile_collision_
lw t1,0x0008(s8) // displaced projectile-owner load
pullvar base,origin



// Native drop/throw guards and validated hunter-ownership predicate.
// Existing implementation emitted in sequential recovered resident source.

// AG-only attack collision filters, with no fighter attribute or CPU changes.
// The native body/throw action still animates; only collision delivery is
// skipped. Other modes delegate with the original load instruction replayed.
// Both native parent routines have their original return addresses on stack;
// the redirect to the next candidate is a local continue, not a return.
// Existing implementation emitted in sequential recovered resident source.

// Projectile filter preserves the native owner-skip and iterator semantics.
pushvar origin,base
scope AllGunsGameplay {
// Existing implementation emitted in sequential recovered resident source.
}
pullvar base,origin

// Early return on a blocked shot, after restoring every volatile register
// owned by our frame. 0x801471A8 is the verified native gun-action cleanup
// followed by the existing epilogue and preserved parent return address.
// Reuse 36 bytes of the existing repacked menu tail (805B5734..805B5757).
// No new RAM allocation or heap change. DK owns 805B5758..576F;
// 805B5770..577F is the reserved 16-byte tail.
// Retire the corrupted legacy slot; no executable references remain.
// Existing implementation emitted in sequential recovered resident source.

// Native collision ownership and pointer validation. The K46 corrections are now
// emitted directly by the release and collision routines above. These two
// helpers share the validated fighter-pointer path and return to those routines.
// Existing implementation emitted in sequential recovered resident source.

// Native five-second projectile-cadence fix, user-tested on K40.
// K40 All Guns: game-tested projectile-cadence fix, native MIPS source.
// K40 original intercepts 0x80147010 shooting routine at 0x80504E80.
// Rejecting the native firing action for 300 frames caused Tag Tug -> All Guns freeze.
// Keep the 300-frame deadline, but prevent projectile creation rather than action progression.
// K39/K40 pointer safety, menu, drop, collision and other mode code is unchanged.
// Match reference: K40_PROJECTILE_COOLDOWN_NATIVE_COMPLETE_EXPERIMENTAL.z64 (user gameplay passed).

// Native GoldenGun callback has a JAL at ROM 0x000C1ADC (RAM 0x8014709C).
// Original delay slot at 0x000C1AE0 must remain unchanged (addiu a1,sp,0x50).
pushvar origin, base
origin 0x000C1ADC
base 0x8014709C
jal AllGunsInterop.projectile_spawn_dispatch_
pullvar base, origin

// This new gate wraps native projectile creation 0x80175AD8.
// It is invoked with a0=shooter's GObj and a1=shot-vector.
// Only t0..t6 and v0 (on suppress) are clobbered; a0/a1/sp/ra preserved.
// Outside active All Guns, j to the *original* native spawner without change.
// Existing implementation emitted in sequential recovered resident source.

// Mode-isolated native delegates and register-preserving entry guards.
// Existing implementation emitted in sequential recovered resident source.
