// Native engine interfaces used by K76. Included inside Global; constants emit no bytes.
// Addresses belong to the original scene overlays (or explicitly identified reclaimed K76 code).
// Caller-role names are not complete native ABIs. Continuations require original register/stack state.
    scope native_entry {
        scope camera {
            // no incoming arguments consumed. Reads the camera selector at 0x801314B0 into a0 and
            // calls 0x8010CEF4; saves/restores ra in a 0x18-byte frame. No defined scalar return.
            constant boss_camera_expanded_update(0x8010CF20)
            // Interior entry 0x8010CF4C: caller must already have allocated 0x18 bytes and saved ra
            // at +0x14. Saves a0-a3, calls 0x8010CEF4 with selector 1, writes the original six
            // argument words to camera state 0x801314B0+0x44..0x58. Returns via existing ra; final
            // store is in the return delay slot.
            constant boss_first_hook_resume(0x8010CF4C)
            // Interior entry 0x8010CFB0: same displaced frame/ra contract; calls 0x8010CEF4 with
            // selector 5, writes six argument words to camera state 0x801314B0+0x74..0x88 and
            // returns via the existing ra.
            constant boss_second_hook_resume(0x8010CFB0)
            // a0/a1 point to readable XYZ vectors (3 words each). Selects camera mode 4; copies the
            // vectors to 0x8013150C and 0x80131518, calls 0x8001902C and 0x80018F7C on a local
            // vector, stores f0 to 0x801314C0. No scalar return contract; f0 remains the last
            // helper result. Frame 0x28, ra restored.
            constant update_from_bounds(0x8010D0A4)
            // a0 points to writable XY floats. Repeatedly calls 0x8010B810 for an out-of-bounds
            // bitmask; clamps x/y from signed stage halfwords +0x72/+0x70/+0x6E/+0x6C until mask is
            // zero. v0 is zero on return; s0/s1/ra restored; frame 0x20.
            constant private_bounds_native_query(0x8010B8BC)
            // a0 = fighter record, a1 = float bits; f0 = camera zoom scale.
            // Native size multipliers at +0x860/+0x864 and conditional 0.75 factor apply.
            // Size.adjust_camera_zoom_ modifies f12 before the native loads.
            constant private_bounds_native_update(0x8010BB98)
            // Resume native camera update after private constructor-resource bridge; existing
            // native frame remains active. K76: Existing 0x148-byte camera frame; initializes f20
            // to 1000.0 and scans from v1, using sp+0x6C scratch. The native camera loop and
            // private extensions update bounds before the common epilogue.
            constant private_bounds_resume(0x8010BFC0)
        }

        scope css {
            // CharacterSelect.asm upstream: do white flash. Native: Port-indexed CSS panel lookup
            // (0xBC stride); creates or updates selection-flash objects and texture fields. Frame
            // 0x40; active flash hooks must be read with this body.
            constant flash_selection_token(0x8013647C)
            // CharacterSelect.asm and TwelveCharBattle.asm upstream: fix handicap display / clean
            // up CPU panel. Native: Port-indexed handicap display cleanup/reconstruction; calls
            // 0x801368C4, 0x80136910, 0x80136C8C, 0x80137120 and 0x80136E90 on its conditional
            // paths. Frame 0x30.
            constant refresh_handicap_display(0x80137004)
            // CSS header adapter restores t6, t8 and releases 0x20-byte temporary frame before
            // native continuation. K76: Existing CSS header frame; saves ra at sp+0x14 and copies
            // two native template words to sp+0x24 before object/text construction. K76 continues
            // through the modified header paths.
            constant header_setup_resume(0x8013533C)
            // WantedSubmenuRuntime.asm caller comment: original native left-arrow hit test. Native:
            // a0 cursor object; sprite at +0x74. For finite coordinates, returns 1 when sprite Y+3
            // lies in [12,35] and X+20 lies in [210,230], otherwise 0. No stores in original body.
            constant left_stock_arrow_hit_test(0x80134F64)
            // WantedSubmenuRuntime.asm caller comment: original native right-arrow hit test.
            // Native: a0 cursor object; sprite at +0x74. For finite coordinates, returns 1 when
            // sprite Y+3 lies in [12,35] and X+20 lies in [140,160], otherwise 0. No stores in
            // original body.
            constant right_stock_arrow_hit_test(0x8013502C)
        }

        scope fighter {
            // s0 = fighter record, t6 = character ID. BGM patch hosts the additional boss guard and
            // jumps back into Hitbox._original or its non-grabbable path. Cross-hook continuation,
            // not a callable function. K76: K76 code island, not original music body: kind t6==0xC,
            // battle-screen and s0+0x23 gates select Hitbox's immunity or original continuation.
            // Requires the enclosing Hitbox frame, not the music caller ABI.
            constant grab_immunity_native_resume(0x801131B8)
            // a0=fighter record; CPU or enabled tap jump restores native 0x18-byte prologue and
            // saved ra. K76: Signed fighter stick byte +0x1C3 threshold 0x35; checks jump counter
            // +0x269 and native helper on other paths. Enclosing 0x18-byte frame remains live.
            constant first_jump_check_resume(0x8013F47C)
            // Second jump check uses the same fighter argument and reconstructs the native stack
            // prologue. K76: Signed stick +0x1C3 threshold 0x2D, then jump-counter/helper gate; K76
            // also reaches another adapter path. Do not normalize the different threshold to the
            // first check.
            constant second_jump_check_resume(0x8013F544)
            // Third jump check uses the same fighter argument and reconstructs the native stack
            // prologue. K76: Signed stick +0x1C3 threshold 0x35; high input returns 1; lower input
            // calls 0x8014012C and returns 0 or 2. Existing 0x18-byte frame.
            constant third_jump_check_resume(0x80140158)
            // TagTeam.asm and TugOfWar.asm upstream: ftCommonRebirthDownSetStatus(GObj *this_gobj).
            // Native: a0 fighter object, record at +0x84; initializes revival position, state
            // fields +0xB18..+0xB38 and flags. Frame 0x90. K76 Tag Team replaces the entry path.
            constant rebirth_down_set_status(0x8013CF60)
            // ftMainProcUpdateMain. a0 = fighter GObj. Advances counters, physics, hitlag and event callbacks.
            // Callback fields +0x9F0/+0x9F4/+0x9F8/+0xA04 are conditional and runtime-dependent.
            // Active K76 hooks include custom reflection dispatch; require a live object and valid callback ownership.
            constant main_proc_update_main(0x800E61EC)
            // Private damage credit adapter publishes a1 to the match-state owner slot before
            // continuing native damage handling. K76: Stores a3 at record+0x824 and t6+1 at +0x810;
            // uses halfword sp+0x16 to gate further damage-owner bookkeeping. Leaf continuation
            // with no frame adjustment.
            constant damage_owner_resume(0x800EAA38)
            // Match reset adapter clears private state and writes -1 to the owner slot before
            // native reset continuation. K76: Computes indexed offset from a1, allocates 0x50-byte
            // frame and initializes native match-associated state through allocation and helper
            // calls. Existing K76 reset hooks remain in this path.
            constant match_reset_resume(0x800D7194)
            // Stopwatch.asm upstream: ftMainProcUpdate (animations/actions). Native: a0 fighter
            // object; record +0x84, bit 1 of +0x18C gates counter +0x1C; processes input, timers
            // and action callbacks. Frame 0x20.
            constant main_proc_update(0x800E1260)
            // Private constructor clears three state words and writes t3 to sp+0x73 in the delay
            // slot. j; emitted delay slot: sb t3, 0x73(sp). K76: Copies v1 bytes +0x27,+0x21,+0x20
            // to sp+0x74..0x76, zeros sp+0x80 in the K76 call delay slot; continues match
            // construction using the existing 0xB8 frame.
            constant private_constructor_flag_resume(0x8018D494)
            // Return from private constructor bridge: restore saved nonvolatile registers and
            // release 0xb0 temporary frame. j; emitted delay slots: lbu t1, 0xd(a0); nop. K76:
            // Restores ra from sp+0x3C and s0-s4 from sp+0x28..0x38; releases 0xB8 in return delay
            // slot.
            constant private_constructor_resume(0x8018D5C0)
            // Call the original match constructor before the private-player extension. Original
            // caller arguments are live. Native: Caller-role name only: native routine advances a
            // bounded global counter at 0x800D6464 against 0x800D6460 and decrements 0x800D6468
            // when nonzero; expiry path invokes 0x80009A84. Not a general constructor. Frame 0x18.
            constant private_match_constructor_native_call(0x800D4060)
            // Non-private status path replays the native 0x20-byte frame and ra save. K76: Saves s0
            // at sp+0x18, copies a0 to s0 in call delay slot; initializes native HUD and event
            // state with the private match/KO adapters active. Existing 0x20 frame.
            constant match_setup_resume(0x8013BD6C)
            // Projectile collision path keeps s1=s7; delay slot reads t2 from fighter+0x5bc. j;
            // emitted delay slot: lw t2, 0x5bc(s1). K76: Forms s0=s1+0x5BC and dispatches candidate
            // collision using s6/s4 as a0/a1, gated by t2. Later scans linked projectile owners and
            // collision slots; 0xB8 frame.
            constant projectile_index_resume(0x800E5508)
            // FranklinBadge.asm upstream: skip collision check when player is immune. K76:
            // Increments candidate index s4 and slot pointer s5 by 4; compares s4 against v0 then
            // loops or advances owner chain. Skips the current collision; 0xB8 frame.
            constant skip_projectile_collision_immune(0x800E558C)
            // Item collision path keeps s1=s7; delay slot reads t7 from fighter+0x5bc. j; emitted
            // delay slot: lw t7, 0x5bc(s1). K76: Forms s0=s1+0x5BC and dispatches candidate
            // collision using s6/s4; item-specific gate uses t7 rather than t2. Later scans item
            // owners; 0xB8 frame.
            constant item_index_resume(0x800E5B5C)
            // FranklinBadge.asm upstream: skip collision check when player is immune. K76:
            // Increments s4 and advances s5 by four; loops while index<v0, otherwise proceeds to
            // next item owner; 0xB8 frame.
            constant skip_item_collision_immune(0x800E5BE0)
            // Stopwatch.asm upstream: ftMainProcPhysicsMapDefault. K76: Callable entry saves ra in
            // 0x18 frame, then enters K76 default-map adapter before native capture/physics
            // conditions. Do not conflate with capture-only entry.
            constant main_proc_physics_map_default(0x800E2604)
            // Stopwatch.asm upstream: ftMainProcPhysicsMapCapture. K76: Callable 0x18 frame; tests
            // fighter record +0x844 and +0x840 contact links and +0x190 flags, conditionally
            // dispatching 0x800E2048. Restores frame.
            constant main_proc_physics_map_capture(0x800E2660)
            // Legacy HUD resource lane writes context selector 3 before continuing original
            // resource handling. K76: Callable 0x20 frame: saves s0/s1, sets s0=object+0x84 record
            // and s1=object, invokes 0x800E1EE8; conditionally dispatches callback through t9 and
            // 0x800E5E58.
            constant legacy_resource_entry_two_resume(0x800E6100)
            // Legacy HUD resource lane writes context selector 2 before continuing original
            // resource handling. K76: Callable 0x20 frame; uses record +0x190 flags to gate
            // fighter, projectile and item collision passes. Not merely a frame epilogue.
            constant legacy_resource_entry_three_resume(0x800E6178)
            // Status adapter restores t1 and releases its 8-byte temporary frame before native
            // status handling. j; emitted delay slot: sltiu at, t1, 0x4. K76: Tests t6 and record
            // fp+0x18C flags; one path writes byte v1+1=1 and calls native 0x801119AC. Exit
            // restores enclosing 0x148 frame.
            constant private_status_resume(0x800F2B5C)
            // Private stock word-write guard restores at and releases 0x10-byte frame before
            // continuation. K76: K76 hook takes v1+8 in delay slot; dispatches active
            // stock/mode-dependent write before the native constructor/status body. Existing 0x30
            // frame.
            constant stock_word_write_resume(0x800D7A4C)
            // Private stock byte-write guard restores at and releases 0x10-byte frame before
            // continuation. K76: Loads unsigned source stock byte s6+0x16 and sentinel 0xFF, then
            // calls K76 adapter before remaining fighter construction. Enclosing frame released by
            // native constructor.
            constant stock_byte_write_resume(0x800D8048)
            // All Guns direct-collision adapter restores v0 and releases 0x20-byte scratch frame.
            // K76: Advances linked object at sp+0xA4 via +4 and stores new pointer in branch delay
            // slot; loops or restores 0xA8 frame.
            constant direct_collision_resume(0x800E4E94)
            // Projectile owner gate restores v0/v1 and releases 0x20-byte scratch frame. K76: Loads
            // current owner from sp+0xB4, advances +4 and stores back in delay slot; loops to
            // collision scan or restores 0xB8 frame.
            constant projectile_owner_validation_resume(0x800E559C)
            // Projectile collision allowed: restores saved v0 and releases temporary frame. K76:
            // Loads match pointer through a1+0x50E8 and tests match byte +2 against 1 before
            // candidate eligibility. Existing scan frame remains live.
            constant projectile_collision_fallthrough(0x800E4F3C)
            // Projectile owner gate rejected the collision; native skip path uses existing caller
            // frame. j; emitted delay slot: lw t9, 0xb4(sp). K76: Uses live t9 as current linked
            // owner, loads +4, commits to sp+0xB4 and loops or exits. Same scan epilogue; t9 cannot
            // be arbitrary.
            constant projectile_owner_skip_resume(0x800E55A0)
            // Falcon action gate: normal native path reserves eight stack bytes in delay slot. j;
            // emitted delay slot: addiu sp, sp, -0x8. K76: Selects float at +0x14 or +0x18 of
            // native attribute pointer at a0+0x9C8 for action 0xED or 0xEE; other path returns
            // existing stack float. Returns f0 and releases 8-byte frame.
            constant action_dispatch_native_resume(0x8014D53C)
            // Falcon Dive Catch path skips incompatible native dispatch; reserves same eight-byte
            // frame. j; emitted delay slot: addiu sp, sp, -0x8. K76: Reads float [a0+0x9C8]+0x10,
            // saves to sp+4 and returns it in f0; releases existing 8-byte frame.
            constant action_dispatch_skip_resume(0x8014D558)
            // s1 identifies attacker; a1 points to damage word which has been conditionally scaled
            // before resuming. K76: Tests bit in record +0x190, compares record +0x30 against *a1
            // and updates throw-related fields conditionally; v0 is initialized zero. No new frame.
            constant throw_damage_resume(0x800E2CC0)
            // Falcon Punch action cleanup restores original ra/frame, reloads a3 from native
            // sp+0x1c. j; emitted delay slot: lw a3, 0x1c(sp). K76: Loads record a3+0x818, restores
            // a0 from sp+0x20 and sets a1=9,a2=0 before conditional cleanup. Existing 0x20 frame.
            constant action_cleanup_resume(0x800E9A60)
            // a0=fighter GObj from sp+0x18 after action change. Caller uses side effects (upstream
            // comments identify common jump setup). jal; emitted delay slot: lw a0, 0x18(sp).
            // Native: a0 fighter object; calls 0x800E07D4 then 0x800E02A8, restoring a0 between
            // calls. Frame 0x18; no independent scalar result asserted.
            constant common_post_action_setup(0x800E0830)
            // Original12 hook restores scratch regs, stores f6 to fighter+0x4c, reloads t7 from
            // native sp+0x30. K76: Loads f16 from v0+0x38; stores jump count byte t8 and flag byte
            // t1 to s0+0x269/+0x192. Converts t7 to float, scales by f16 and stores velocity at
            // +0x48; releases 0x40 frame.
            constant jump_attribute_resume(0x8013F970)
            // Original12 jump calculation leaves f10 as adjusted result and restores t0/t1/at/f2.
            // K76: K76 jump-calculation hook at 0x805525B8 receives existing live fighter/float
            // state, then native paths compute and store jump motion. Existing 0x30 frame.
            constant jump_calculation_resume(0x8013FE80)
            // ftManagerDestroyFighter. a0 = live fighter GObj. Removes effects, walks fighter resource slots
            // and releases the record/object through native helpers. Do not reuse the destroyed object.
            constant destroy_fighter(0x800D78E8)
            // a0=fighter GObj; runs native physics update once normally and once extra when enabled
            // and threshold passes. Native: a0 fighter object; native physics and map/collision
            // update paths. Size, stopwatch and blast-zone hooks modify reachable code; no
            // independent balloon-specific ABI inferred.
            constant balloon_knockback_native_call(0x800E2048)
            // a0 = readable XYZ float vector (12 bytes). Returns f0 = sqrt(x*x+y*y+z*z).
            // 0x80018F7C..0x80018FB8 calls leaf sqrt.s at 0x80033510 with f12; restores ra/sp; no
            // writes through a0. Verified original and K76 body.
            constant vector_magnitude(0x80018F7C)
            // RunningTilts.asm caller comment: ftCommonSpecialNCheckInterruptCommon. a0 = fighter
            // GObj; reads fighter at +0x84, input masks +0x1BE/+0x1B6, attributes +0x9C8, signed
            // stick Y in [-39,39], X times facing for reversal. K76 executes
            // PokemonAnnouncer.ground_specials_announcement_ at 0x801510C0; that hook replays the
            // displaced attribute load/shift. Character.ground_nsp.table selects callback by
            // fighter kind; VsStats.increment_special_tracker counts the NSP (offset 0x14) before
            // calling it. Returns v0=0/1; frame 0x20.
            constant neutral_special_interrupt_check(0x80151098)
            // RunningTilts.asm caller comment: ftCommonSpecialHiCheckInterruptCommon. a0 = fighter
            // GObj; tests input masks +0x1BE/+0x1B6, signed attribute halfword +0x102 and stick Y
            // >=40. K76 uses SinglePlayerModes._giga_usp_prevent at 0x80151188 for an additional
            // Remix-1P guard, then Character.ground_usp.table and VsStats.increment_special_tracker
            // (offset 0) for successful dispatch. Returns v0=0/1; frame 0x18.
            constant up_special_interrupt_check(0x80151160)
            // RunningTilts.asm caller comment: ftCommonSpecialLwCheckInterruptCommon. a0 = fighter
            // GObj; tests input masks +0x1BE/+0x1B6, attribute bit 13 at +0x100, and signed stick Y
            // <=-40. K76 dispatches by fighter kind through Character.ground_dsp.table and
            // VsStats.increment_special_tracker (offset 0x28). Returns v0=0/1; frame 0x18.
            constant down_special_interrupt_check(0x801511E0)
            // RunningTilts.asm caller comment: ftCommon_Catch_CheckInterruptCommon. a0 = fighter
            // GObj; obtains fighter record at +0x84 and attributes +0x9C8. Checks 0x80146A8C first,
            // then input masks +0x1BC/+0x1B8 and +0x1BE/+0x1B4 and attribute bit 11. Calls
            // 0x801466EC or 0x80149BA8 on accepted paths. Returns v0=0/1; frame 0x20.
            constant catch_interrupt_check(0x80149CE0)
            // RunningTilts.asm caller comment: ftCommon_AttackS4_CheckInterruptCommon. a0 = fighter
            // GObj; checks abs(stick X)>=56, byte +0x268<3, and input masks +0x1BE/+0x1B4. Branches
            // on held object at fighter+0x84C, item state and attribute bit 25; accepted paths
            // dispatch attack/item action. Returns v0=0/1; frame 0x28.
            constant forward_smash_interrupt_check(0x80150470)
            // RunningTilts.asm caller comment: ftCommon_AttackHi4_CheckInterruptCommon. a0 =
            // fighter GObj; passes fighter record (+0x84) to 0x80150628. Requires stick Y>=53 and
            // input mask +0x1BE & +0x1B4, then byte +0x269<4. Returns 0 on rejected input or the
            // result of 0x80150660 (0/1); frame 0x20.
            constant up_smash_interrupt_check(0x8015070C)
            // RunningTilts.asm caller comment: ftCommon_AttackLw4_CheckInterruptCommon. a0 =
            // fighter GObj; passes fighter record (+0x84) to 0x80150798. Requires stick Y<=-53 and
            // input mask +0x1BE & +0x1B4, then byte +0x269<4. Returns 0 on rejected input or the
            // result of 0x801507D0 (0/1); frame 0x20.
            constant down_smash_interrupt_check(0x80150884)
            // RunningTilts.asm caller comment: ftCommon_AttackS3_CheckInterruptCommon. a0 = fighter
            // GObj; checks input masks +0x1BE/+0x1B4 and stick X times facing >=20, then absolute
            // result of 0x800E8000 against native float threshold. Held-object branches or
            // attribute bit 28 select accepted action. Returns v0=0/1; frame 0x20.
            constant forward_tilt_interrupt_check(0x8014F8C0)
            // RunningTilts.asm caller comment: ftCommon_AttackHi3_CheckInterruptCommon. a0 =
            // fighter GObj; checks input masks +0x1BE/+0x1B4, stick Y>=20, and result of 0x800E8000
            // greater than native float threshold. Item query 0x80146A8C may select action 0x6C;
            // otherwise attribute bit 27 gates tilt. Returns v0=0/1; frame 0x20.
            constant up_tilt_interrupt_check(0x8014FB1C)
            // RunningTilts.asm caller comment: ftCommon_AttackLw3_CheckInterruptCommon. a0 =
            // fighter GObj; checks input masks +0x1BE/+0x1B4, stick Y<=-20, and result of
            // 0x800E8000 less than native float threshold. Item query 0x80146A8C may select action
            // 0x6D; otherwise attribute bit 26 gates tilt. Returns v0=0/1; frame 0x20.
            constant down_tilt_interrupt_check(0x8014FD70)
            // RunningTilts.asm caller comment: ftCommon_Attack1_CheckInterruptCommon. a0 = fighter
            // GObj; checks +0x1BE/+0x1B4, held object +0x84C, fighter kind, combo state
            // (+0x150/+0x154/+0x158), and attribute flags. Accepted paths call action/item helpers,
            // may increment +0x158; other paths can update float +0x150 using joint data. Returns
            // v0=0/1; frame 0x20.
            constant jab_interrupt_check(0x8014EC78)
            // RunningTilts.asm caller comment: ftCommon_Appeal_CheckInterruptCommon. a0 = fighter
            // GObj; checks fighter input halfwords +0x1BE & +0x1BA. If nonzero calls 0x8014E6E0 and
            // returns 1, otherwise returns 0. Frame 0x18.
            constant appeal_interrupt_check(0x8014E764)
            // First running tilt success writes animation value f8 into record t7+0x34, then skips
            // native interrupt remainder. K76: Restores ra at sp+0x14, releases 0x20 frame and
            // returns without another helper.
            constant running_tilt_first_interrupt_return(0x8013F004)
            // Second running tilt success writes animation value f8 into record t7+0x34, then skips
            // native interrupt remainder. K76: Restores ra at sp+0x14, releases 0x20 frame and
            // returns without another helper.
            constant running_tilt_second_interrupt_return(0x8013F1F8)
            // CreditedKODispatch.asm: native BGEZL taken, LBU delay slot executed. K76: Masks v0
            // with 2 then enters active KO/sound adapter. Stock bookkeeping, sound and expanded
            // mode paths retain the native 0x20 frame.
            constant credited_ko_taken_branch(0x8013BEB4)
            // CreditedKODispatch.asm: native branch-likely not taken, delay slot annulled. K76:
            // Loads record s0+0x80C, multiplies by t0 and forms indexed pointer from a2; K76
            // dispatch continues with t1 loaded from +0x78 in delay slot. Existing KO frame.
            constant uncredited_ko_fallthrough(0x8013BE54)
            // a0 = queued object saved at sp+0; caller reloads a0 after call before writing byte
            // +0xC. Native: a0 linked object; removes it by reconnecting neighbors at +4/+8 and
            // updating category-indexed endpoints 0x800466F0 and 0x80046778 using unsigned +0xC.
            // Does not free the object.
            constant pending_elimination_native_call(0x80007B30)
            // a0 = saved queued object with byte +0xC set to 0x20, a1 = zero; enclosing wrapper
            // then restores registers. Native: Despite caller-role name, inserts a0 into a linked
            // list: +8=a1, +4=old a1->+4 or category head, then fixes adjacent links and category
            // endpoints. Does not free the object.
            constant pending_elimination_detach_call(0x800079D4)
            // command.asm upstream: play voice fx. Native: a0 fighter record, low16 of a1 sound ID;
            // calls 0x800269C0, stores returned pointer at +0xA18 and returned object's halfword
            // +0x26 at +0xA1C, or zero on failure. Frame 0x18; alternate-voice hook active.
            constant play_voice_effect(0x800E80F0)
        }

        scope results {
            // PlayerTag.asm upstream: position tag. Native: Constructs and positions tag sprite
            // using native coordinate templates and results-overlay helpers; writes sprite
            // +0x58/+0x5C. Frame 0x218; K76 modifies tag height.
            constant position_player_tag(0x801339F4)
            // Game-over adapter selects t9 page value before re-entering native menu code. K76:
            // Writes page t9 and t0/t1 to the three-word native block addressed by v1+0x4348;
            // clears globals 0x80134338/0x8013433C/0x80134354 and sets 0x80134364=-1 in return
            // delay slot. No frame adjustment.
            constant game_over_page_resume(0x80133958)
            // Native results-column fallback builds 0x48-byte stack frame and loads native table
            // high half into t7. K76: Existing results 0x48 frame; saves ra at +0x14 and copies
            // coordinate template words to sp+0x40 before selecting column X. f0 carries result.
            constant column_position_resume(0x80135304)
            // VsRemixMenu.asm upstream: mnResultsGetColumnX. Native: a0 port; selects native
            // 2/3/4-player coordinate tables using 0x8013205C and 0x801320B8; f0 returns X. Frame
            // 0x48. K76 private results entry hook handles expanded players.
            constant get_column_x(0x801352FC)
            // VsRemixMenu.asm upstream: mnResultsDrawNumber. Native: a0 object; a1/a2 X/Y float
            // bits, a3 signed number. Creates digit/sign sprites, colors and positions them using
            // results helpers. K76 time-seconds adapter modifies a reachable site.
            constant draw_number(0x80134AC4)
            // Results scale loop: s1 advanced by four; nonfinal iteration continues native loop.
            // K76: Loads next sprite pointer from s1 and checks null; taken delay slot advances s0.
            // K76 expanded placement traversal uses existing 0x58 frame.
            constant scale_sprite_next(0x8013620C)
            // Results scale loop exits when s0 equals s4; native frame remains active. K76:
            // Branches into expanded results scaling adapter at 0x805B8280 before restoring 0x58
            // frame. Not simply a native epilogue.
            constant scale_sprite_exit(0x8013626C)
            // a1=0, a2=resource value in v0, a3=4; v0 returned sprite/object is tested for null and
            // stored in s2. Native: Creates native placement sprite and sets fields +0x54/+0x24;
            // invokes color helper 0x80134770, returns sprite in v0. Frame 0x68.
            constant create_placement_sprite(0x801348F8)
            // Caller preserves a0-a2 in scratch frame and invokes native sprite positioning before
            // BR-specific layout. Native: a0 sprite, a1 column, a2 selector, a3 Y float bits;
            // obtains native column coordinate, adjusts X based on selector and sprite fields;
            // stores +0x58/+0x5C. Frame 0x18.
            constant position_sprite_native_call(0x80135FF0)
            // Native results gate executes only when BR flag is clear; BR path returns directly
            // instead. K76: Callable results constructor path with 0x60 frame; uses overlay texture
            // data and constructs first presentation gate sprites. Preserve incoming object and
            // f20.
            constant first_gate_resume(0x801358F0)
            // Second native results gate executes only when BR flag is clear; BR path returns
            // directly instead. K76: Callable 0x28 frame; stores incoming object and allocates
            // object via 0x80009968 with category 0x16. Uses subsequent display initialization;
            // returns normally.
            constant second_gate_resume(0x80135D58)
            // Third native results gate executes only when BR flag is clear; BR path returns
            // directly instead. K76: Callable 0x50 results frame; uses native texture template
            // offset 0x10D8, constructs presentation sprites, restores saved registers.
            constant third_gate_resume(0x80135DCC)
            // Both linked and tail paths invoke native results object callback; tail path restores
            // a0 and ra before transfer. j/jal; emitted delay slot: nop. Native: Full native frame
            // 0x30; indexes results object table 0x80139BE0 and dispatches results-overlay helpers.
            // K76 gate at 0x80137580; do not assume role name means interior entry.
            constant object_callback_resume(0x801374F4)
            // VsRemixMenu.asm upstream: create new row using the KOs row routine. Native:
            // Constructs KO-row label and per-player number sprites through results helpers. Frame
            // 0x60; active K76 row changes.
            constant create_ko_row(0x8013569C)
            // a0=s0 (results sprite/object); caller sets y-position field at +0x5c before the
            // native call. Native: a0 sprite; clears bytes +0x60..+0x62, clears bit 5 and sets bit
            // 0 of halfword +0x24, writes FF to bytes +0x28..+0x2A. No nested call.
            constant presentation_native_call(0x80135468)
            // Restore native results presentation register/frame state, then continue original
            // code. K76: Restores f22/f24, s0-s7 and fp from existing results frame; returns
            // through already-live ra, releasing 0x90.
            constant presentation_resume(0x8013563C)
            // Fourth native results gate executes only when BR flag is clear; BR path returns
            // directly instead. K76: Callable results 0x58 frame; saves incoming a0 and s0, loads
            // native presentation template and runs placement/tag construction paths with K76
            // hooks.
            constant fourth_gate_resume(0x80133C58)
            // StockResultsDispatch.asm caller comment: stock results use KO-scoring rank. K76:
            // Loads results mode byte at 0x80139C14, allocates 0x18 frame and selects team/nonteam
            // placement helper paths.
            constant stock_ko_rank_resume(0x801372F4)
            // StockResultsDispatch.asm caller comment: exact pre-existing stock results. K76: Uses
            // results global 0x80139BD0 and mode-dependent table selection to calculate
            // placement/rank; leaf with no frame adjustment.
            constant default_stock_rank_resume(0x80137334)
            // Native placement layout continuation; BR/special-mode path uses its own row layout
            // instead. K76: K76 place-layout hook at 0x804E7E40 handles mode-specific layout before
            // releasing existing 0x18 frame.
            constant place_layout_resume(0x8013634C)
            // VsRemixMenu.asm upstream: draw place line. Native: a0 results object; creates and
            // positions placement-line sprites, chooses rank and color through native results
            // helpers. Frame 0x58; expanded-player hooks active.
            constant draw_place_line(0x80136100)
            // VsRemixMenu.asm upstream: mnResultsGetNumberColorIndex. Native: a0 port; branches on
            // results team-mode byte 0x80139C14 and uses native team color table on team path. v0
            // color index; K76 Teams hook extends result.
            constant get_number_color_index(0x801353F4)
            // VsRemixMenu.asm upstream: mnResultsSetNumberColor. Native: a0 sprite, a1 color index;
            // indexes six-byte color records, copies three bytes to +0x60..+0x62 and three to
            // +0x28..+0x2A. Frame 0x20, no nested call.
            constant set_number_color(0x80134770)
            // Native results time-row iterator exit after four-port bound check; delay increment
            // already executed. K76: K76 expanded time-row iteration adapter at 0x805B4950;
            // resumes/finishes native row with 0x60 frame.
            constant time_row_iteration_exit(0x801358B0)
            // Noncustom results seconds display uses original path; custom-mode handler returns
            // separately. K76: Calls 0x80134718 with a0 loaded from sp+0x3C in delay slot, then
            // returns through native digit/presentation epilogue; existing 0x30 frame.
            constant seconds_mode_native_resume(0x80134C18)
            // Native placement calculation runs first; wrapper then checks Master Hand eliminated
            // state. Native: a0 port; native placement query has special four-player non-team
            // branch and otherwise computes standard place plus one. Returns placement in v0.
            constant place_override_native_call(0x8013607C)
            // Return to original placement recalculation after boss-specific results adjustment.
            // K76: Reads 0x80139BD0 and native mode tables, recomputes placement ordering; no new
            // frame.
            constant recalculate_places_resume(0x8013315C)
        }

        scope boss {
            // a0 = fighter object; s0 preserves it. Caller reads object+0x84 and +0x74 after call
            // and performs local vertical correction; return value unused. Native: a0 fighter
            // object; passes record +0x78 as argument to 0x800D9FCC and forwards result. Frame
            // 0x18.
            constant floor_adjustment_native_call(0x800DE324)
            // Null owner path restores s0, ra and sp before tail jump; no local floor correction.
            // K76: Callable 0x20 frame; loads position via object+0x74+0x1C, compares with fighter
            // record +0xB20 and conditionally invokes native floor helper 0x800DE348.
            constant floor_null_owner_resume(0x80159CA4)
            // Master Hand 1P constructor adapter replays original native entry state before tail
            // transfer. K76: Decrements timer at [a3+0xADC]+0x10, tests expiry and performs boss
            // target/position helpers on expiry. Existing 0x50 frame.
            constant one_player_constructor_resume(0x80158C48)
            // Boss action path selected by character-ID dispatch; native boss frame remains active.
            // K76: Callable 0x20 frame; calls native action change with ID 0xDC, start frame zero,
            // speed 1.0, fifth word zero. Returns after restoring ra.
            constant action_dispatch_boss_path(0x80158784)
            // Nonboss action path selected by character-ID dispatch; native fighter frame remains
            // active. K76: Callable 0x40 frame; reads fighter record from a0+0x84, checks +0x44,
            // performs native state/action and effect transitions. K76 hooks retained.
            constant action_dispatch_native_path(0x8013DBE0)
            // Boss revival callback resumes after initializing the native revival record. K76:
            // Callable 0x28 frame; action change ID 0xEA, frame 0, speed 1.0, fifth word zero; uses
            // saved fighter record for revival writes.
            constant revival_record_initialized_resume(0x80159DD4)
            // Boss revival/idle adapter returns to native continuation after resetting its recorded
            // state. K76: Callable 0x40 frame; action change ID 0xDD with frame zero/speed 1.0,
            // then native floor queries and boss revival helper. Stores object in home slot.
            constant revival_clear_resume(0x80159040)
            // Native final-stock call executes before Master Hand special final-stock handling.
            // Native: a0 fighter object; initializes record +0xB18 to 0x2D, clears velocity through
            // helper, updates status/effect flags and voice state. KOTH and Stamina hooks affect
            // native body.
            constant final_stock_native_call(0x8013C120)
            // Boss final-stock continuation uses original native stamina path. K76: Starts by
            // calling 0x80141648 with a0 from sp+0xA0. Continues common update/death processing
            // including 0x801586A0 and an indirect action callback; existing 0xA0 frame.
            constant final_stock_boss_path(0x800E6418)
            // Native fighter KO cleanup called before branch back to the original knockout path.
            // jal; emitted delay slot: lw a0, 0x84(t1). Native: Caller-role name only: native
            // score-effect path uses fighter record a0, port +0xD and coordinate tables at
            // 0x80131580; constructs local XYZ and calls 0x801040E0. K76 HUD/ComboMeter hooks
            // active.
            constant knockout_cleanup_call(0x801149CC)
            // Return to native knockout handling from the boss cleanup adapter. K76: Reconstructs
            // match pointer address 0x800A50E8 and loads a2 in branch delay slot; joins credited KO
            // dispatch path. Existing 0x20 frame.
            constant knockout_cleanup_resume(0x8013BE74)
            // s0=boss GObj; wrapper restores caller registers, loads a1 from native sp+0x44 and t0
            // from a1+0xadc. K76: Tests fighter input halfwords a1+0x1BE and +0x1B6, dereferences
            // *t0 to obtain target record in delay slot. Conditional target refresh/action
            // processing; 0x48 frame.
            constant refresh_target_resume(0x80158884)
            // a0=boss GObj, a1=position output buffer; native fallback reconstructs 0x18-byte frame
            // and saves ra. K76: Loads fighter and target record through +0x84/+0xADC. Tests target
            // floor field +0xEC for -1/-2; continues position fallback with existing 0x18 frame.
            constant target_position_native_resume(0x801580E8)
            // Tail jump after recreating native 0x18-byte frame and saving ra at sp+0x14; fallback
            // when the boss X query has no local result. K76: Calls 0x800F41EC with a2=1 in delay
            // slot, then releases existing 0x18 frame.
            constant floor_query_x_resume(0x800F4410)
            // Tail jump after recreating native 0x18-byte frame and saving ra at sp+0x14; fallback
            // when the boss Y query has no local result. K76: Calls 0x800F41EC with a2=-1 in delay
            // slot, then releases existing 0x18 frame.
            constant floor_query_y_resume(0x800F4430)
            // Boss floor-output adapter selects native continuation when private query does not
            // supply replacement. K76: Saves ra at sp+0x1C and writes fifth/sixth stack words t6/1
            // before calling 0x800F3A78; releases existing 0x20 frame.
            constant floor_output_native_resume(0x800F3DE0)
            // Boss floor-ID adapter selects native continuation when private query does not supply
            // replacement. K76: a0 floor ID: -1 enters diagnostic loop including 0x800A3040; -2
            // returns zero; otherwise indexes 10-byte records and tests referenced object word
            // +0x84 <3. Existing 0x20 frame. Diagnostic target mapping unresolved.
            constant floor_id_native_resume(0x800FC684)
            // a0=boss GObj restored from sp+0x18. Invoke action after grounded streak or approach
            // decision; no local return consumed. jal; emitted delay slot: lw a0, 0x18(sp). Native:
            // a0 fighter object; invokes native action change with a1=0xE7, a2=0, a3=float 1.0,
            // fifth argument zero. Frame 0x20.
            constant grounded_action_native_call(0x80159AC4)
            // a0=boss GObj restored from sp+0x18; v0 tested for readiness before issuing grounded
            // action. jal; emitted delay slot: lw a0, 0x18(sp). Native: a0 fighter object; target
            // link via record +0xADC, uses both joint position pointers. Returns 1 for -300<dy<500
            // and facing*dx<1200 (not absolute dx), else 0, for finite coordinates. Requires live
            // pointers.
            constant grounded_approach_native_call(0x801598C0)
            // Normal boss action path recreates native 0x18-byte frame and saved ra. K76: Calls
            // 0x801598C0 while preserving a0 at sp+0x18; conditional grounded action result and
            // 0x18-frame epilogue.
            constant grounded_action_resume(0x8015996C)
            // a0 = fighter GObj. Native wrapper calls 0x800DA034 with a0=fighter+0x78,
            // a1=0x800DE45C callback, a2=original GObj, a3=0. Returns that helper's v0; K76 checks
            // it for nonzero before revival. Full helper semantics not asserted. Frame 0x18; ra
            // restored.
            constant deferred_revival_native_check(0x800DE6B0)
            // Native revival continuation after deferred state handling. K76: Callable 0x18 frame;
            // saves object in home slot while invoking 0x800DE6B0, then follows result-dependent
            // revival handling.
            constant deferred_revival_resume(0x80159E20)
            // Tag roster boss adapter recreates native 0x18-byte idle frame and saved ra. K76:
            // Tests fighter record +0x14C against 1; selects two native idle/state helpers.
            // Existing 0x18 frame.
            constant tag_setup_native_idle_resume(0x800DEE5C)
        }

        scope tag {
            // After setup_all_playable_fighter_files_ and clearing CSS alt heap pointer, continue
            // native heap reset. K76: Calls 0x80114958 and continues match constructor/heap setup;
            // K76 private paths are in reachable body. Existing 0xB8 frame.
            constant alternate_heap_reset_resume(0x8018D4FC)
            // Death-load wrapper falls through to native replacement path when it does not return
            // early. K76: Saves s1 in existing 0x90 frame, sets s0=object/s1=record, and copies
            // native templates to local stack before revival/status helper calls.
            constant death_load_wrapper_resume(0x8013CF70)
        }

        scope hud {
            // Native stock icon count fallback; alternate path returns its result directly. K76:
            // Active K76 call to 0x80117040 takes saved object from sp+0x58; restores s0/s1/ra and
            // releases 0x58 frame.
            constant stock_icon_count_resume(0x8010FD10)
            // a0 = previous allocator result; a1 = pointer read from 0x80130D40 plus 0x30. v0
            // becomes next setup call argument. Native: a0 owner object or current object;
            // allocates child through 0x80007F84, appends to owner +0x74 list, initializes
            // ownership and a1 at +0x50, calls 0x8000926C. Returns child; native path assumes
            // successful allocation.
            constant create_object_for_private_hud(0x800092D0)
            // Resume native HUD setup with native ra restored from sp+0x54 (one caller); other HUD
            // setup paths preserve their frames. K76: Restores f22, s0-s7 and fp from existing HUD
            // frame, releases 0xB0 and returns through already-live ra.
            constant setup_native_resume(0x8010F73C)
            // BR path bypasses native HUD table work with v0=0 in delay slot. j; emitted delay
            // slot: ori v0, zero, 0x0. K76: Passes v0 to 0x801129DC, then calls 0x80009A84 with
            // zero and 0x8000B1E8 with one; releases existing 0x18 frame.
            constant native_table_bypass_resume(0x80112A58)
            // a0 = nonnegative integer, a1 = writable byte buffer with space for decimal digits
            // plus one glyph. Calls 0x8010E700 to encode decimal digit values, appends glyph 0x0B,
            // returns v0=total byte count. Frame 0x18; ra restored.
            constant damage_digit_conversion_setup(0x8010E808)
            // Same decimal-glyph contract as 0x8010E808, appending glyph 0x0A instead. a0 =
            // nonnegative integer, a1 = writable byte buffer; returns v0=count. Native helper
            // 0x8010E700 emits numeric digit indices, not ASCII.
            constant damage_native_conversion_setup(0x8010E7D4)
            // a0 = glyph count, a1 = byte-index array. Returns v0=sum of 32-bit entries at
            // 0x8012EBF0 + 4*glyph; zero for count<=0. No writes through a1; handles remainder then
            // unrolls groups of four. Caller converts this integer width to float for HUD
            // positioning.
            constant damage_value_conversion_call(0x8010E83C)
            // Restore a0/a1/ra and release 0x20-byte frame in delay slot before native palette
            // continuation. j; emitted delay slot: addiu sp, sp, 0x20. K76: K76-only reclaimed HUD
            // code: t1+t2 selects palette pointer, stores it at sprite v0+0x30. Sets sprite flags
            // +0x24=0x201 and XY=(236,185); restores 0x30 frame. No original executable counterpart
            // at this address.
            constant p5_palette_resume(0x80117230)
            // Private stockhead adapter prepares native table pointer t0 and t6 high half before
            // continuation. K76: K76-only reclaimed HUD code: loads match pointer through t6+0x50E8
            // and scans five native/private HUD records from t0; updates scale/presence using stock
            // helpers. Releases 0x18 frame. No original executable counterpart.
            constant p6_stockhead_setup_resume(0x80117324)
            // Sprite callback supplies a0=0x800365b0 and a1=sprite record; second call follows with
            // same arguments. jal; emitted delay slots: move a1, s0; sw v1, 0x4c(sp). Native:
            // Renderer overlay: a0 pointer to display-list cursor, a1 sprite; uses state 0x800D62B0
            // and sprite subrecord +0x10, conditionally emits commands, updates cursor through a0
            // in return delay slot.
            constant damage_sprite_first_native_call(0x800CC118)
            // Sprite update path supplies native context and sprite record; subsequent calls finish
            // the sprite update. jal; emitted delay slots: move a1, s0; swc1 f20, 0x18(s0). Native:
            // a0 display-list cursor pointer, a1 sprite; checks scale fields, computes tiled sprite
            // commands via renderer helper 0x800CB7D4, advances cursor. Frame 0xE0.
            constant damage_sprite_second_native_call(0x800CC818)
            // a0=sprite record+0x10 in delay slot; no immediate return value consumed. jal; emitted
            // delay slot: addiu a0, s0, 0x10. Native: a0 texture subrecord; copies halfword +0x14
            // to 0x800D62B0, byte +0x30 to halfword 0x800D62B2 and word +0x20 to 0x800D62B8 (return
            // delay slot).
            constant damage_sprite_third_native_call(0x800CCED8)
            // Called after private damage sprite loop; wrapper restores saved sprite registers and
            // returns. Native: No incoming arguments; resets renderer state: halfword
            // 0x800D62B0=0x800, 0x800D62B2=0xFFFF; words 0x800D62B4 and 0x800D62B8=0.
            constant damage_sprite_finish_native_call(0x800CCEAC)
            // Private HUD constructor adapter dispatches to original first constructor path. K76:
            // Restores ra from sp+0x24, s0/s1 from sp+0x1C/+0x20; releases existing 0x70 frame in
            // return delay slot.
            constant first_constructor_resume(0x8011118C)
            // Private HUD constructor adapter dispatches to original second constructor path. K76:
            // Restores ra from sp+0x14 and releases existing 0x28 frame before returning.
            constant second_constructor_resume(0x80111430)
            // s1 identifies HUD record (native table or private record chosen by adapter); continue
            // existing lookup. K76: Loads v1 from s1+4, saves ra/s0/s2 and incoming object, uses
            // v1's nested descriptor and a1 to call native record helpers. Existing 0x28 frame.
            constant record_lookup_resume(0x80115648)
            // PrivateHUDOwnerValidation.asm caller comment: restart native P5 stockhead
            // constructor. K76: K76-only reclaimed HUD entry: calls object constructor with
            // a0=0x3F8,a1=0,a2=0xB,a3=0x80000000, publishes object and creates sprite if needed;
            // existing 0x30 frame. No original executable counterpart.
            constant restart_p5_stockhead_constructor(0x8011716C)
            // t4 = record+0x6C or zero; existing native 0x78 frame.
            // Computes port-stride prefix, clamps percent to 999 and renders digits.
            // Existing P5 snapshot-clear path has a control transfer in a delay slot; see integration limitations.
            constant record_dispatch_a_resume(0x8010E92C)
            // t8 receives selected record pointer, including private fallback if required. K76:
            // Reads signed match status t8+0x2B, compares -1, selects native percent/stock HUD
            // constructor. Existing 0x20 frame.
            constant record_dispatch_b_resume(0x8010EE44)
            // t1 receives selected record pointer, including private fallback if required. K76:
            // Reads signed record status t1+0x2B, gates render via HUD flags and emits native
            // display-list commands through three render helpers. Existing 0x80 frame.
            constant record_dispatch_c_resume(0x8010EFA0)
            // Adapter stores v1 or zero at native sp+0x54 before resuming. K76: Reads
            // character/mode byte a1+0x23 then enters K76 percent adapter; native numeric
            // conversion and sprite path use existing 0x78 frame.
            constant record_stack_store_resume(0x8010E9F8)
            // Native HUD update first; wrapper then checks p5_active and updates private HUD.
            // Native: No incoming arguments in original body; sets 0x80131580+8 to 0x8012EC38 and
            // halfword +0xC to 210. K76 modifies vertical position.
            constant update_a_native_call(0x8010F3A0)
            // a0=s0 (HUD object), object+0x84=4; after native constructor call wrapper installs
            // callback. Native: a0 HUD object; obtains port via +0x84, indexes native 0x74-stride
            // match record, branches on signed byte +0x2B and HUD flags, calls 0x8010E8F4 or
            // 0x8010EC50. K76 private record dispatch changes lookup.
            constant construct_private_objects_native_call(0x8010EE18)
            // Native HUD update first; wrapper then calls private P6 HUD reset callback. Native:
            // Initializes HUD record list at 0x80131598 and constructs native per-player
            // objects/sprites; frame 0xB0. K76 stockhead and continuation hooks active.
            constant update_b_native_call(0x8010F3C0)
            // SinglePlayerModes.asm upstream: display percent. Native: Original no-argument routine
            // marks up to four existing HUD records dirty via byte +9. K76 adds BR stockhead
            // refresh at reachable hook.
            constant display_percent(0x8010E690)
            // a0 = s0 source object, a1 = zero; v0 used as sprite pointer, halfword +0x24 set to 4.
            // Native: a0 owner object or current object, a1 optional source; allocates sprite
            // through 0x80008030, links it to owner and initializes fields. v0 child, frame 0x18.
            constant stockhead_sprite_copy_native_call(0x80009614)
            // Stockhead palette/port adapter continues original native index path. K76: Restores ra
            // from sp+0x2C and s0-s5 from +0x14..+0x28; releases existing 0x30 frame.
            constant stockhead_port_adapter_resume(0x80113374)
            // a0 = non-null object from record+0x60; byte +0x69 set to 1 first; saved temporaries
            // restored after call. Native: a0 HUD object, port from +0x84; refreshes numeric
            // percent from native match record +0x6C, including threshold 1000, digit sprites and
            // flags. Frame 0x78; boss HP, palette and scale hooks active.
            constant refresh_boss_after_replacement(0x8010E8F4)
        }

        scope input {
            // Private dash bridge restores t5/t6 and 0x20-byte frame; delay slot replays native lui
            // at,0x8004. j; emitted delay slot: lui at, 0x8004. K76: Resumes native per-frame loop
            // at signed a0 gate; delay slot clears word at at-0x34E0. Backward loop has no
            // reachable ordinary return in the bounded direct graph; private dash helper has
            // already restored its temporary frame.
            constant dash_input_resume(0x80020464)
            // Private input special path clears word at t5+0x70 before native continuation. K76:
            // Loads match pointer 0x800A50E8, computes 116-byte record stride from t4 and clears
            // input word at +0x74, then continues native input clearing. Existing 0x20 frame.
            constant private_clear_input_resume(0x800E1A08)
            // Normal private input fallback resumes without the special clear operation. K76:
            // Writes f14 to fighter record a2+0x74/+0x70, tests +0x14C and +0x18C to select native
            // input processing. Existing 0x20 frame.
            constant private_input_resume(0x800E1A2C)
        }

        scope ai {
            // Rejected candidate: a1 advanced through link +4 before rejoining native loop. K76: If
            // a1 candidate non-null, loops with next-target record load in taken slot; otherwise
            // selects final candidate, writes target state in record+0x1CC substructure and calls
            // vector helper. K76 gates add extra paths.
            constant wait_target_enemy_check_resume(0x80132DE0)
            // Native find-target loop continuation after caller advances s2 through link +4. K76:
            // Tests s2 candidate and loops via s1+4 load in taken slot; finalization compares f24
            // to sentinel and updates target record. Active Wanted filters and original target
            // logic remain.
            constant advance_find_target_list(0x80132AF8)
            // Native evade loop continuation after caller advances s1 through link +4. K76: Tests
            // s1 candidate; taken slot loads next pointer from s2+4; exhausted path returns zero
            // after restoring 0x48 frame.
            constant advance_evade_list(0x80132CE0)
            // AI target accept path releases 0x20-byte frame; v0 loaded from s0+0x8e8 in delay
            // slot. j; emitted delay slot: lw v0, 0x8e8(s0). K76: Checks candidate action t9<10
            // while reading candidate position floats v0+0x1C/+0x20; otherwise checks floor/vector
            // and target priority. Active filters remain in scan loop.
            constant find_target_accept_resume(0x80132A00)
            // AI wait target accept path sets v0=a2+0x1cc before resuming. K76: Tests candidate
            // action t9<10; skip path advances a1 in taken delay slot; otherwise compares ownership
            // and target state before candidate acceptance. Active filters remain.
            constant wait_target_accept_resume(0x80132D60)
            // WantedCPURuntime.asm caller comment: required wait-target list advance. K76: Advances
            // linked candidate a1 through +4 then tests non-null with next record load in taken
            // slot; otherwise finalizes target state.
            constant advance_wait_target_list(0x80132DDC)
            // WantedCPURuntime.asm caller comment: original SP restore and return. K76: Releases
            // existing 0x20 frame and returns through already-restored ra; no stores/calls.
            constant restore_target_search_frame(0x8013A89C)
        }

        scope item {
            // Fallback replays addiu sp,-0x30 and saves ra at sp+0x1C before tail jump. Suppression
            // returns zero. K76: Saves a1/a2 home slots, loads item record +0x84, owner +8 and kind
            // +0xC, selects kind callback from native table; then native release/sound path.
            // Existing 0x30 frame.
            constant drop_native_resume(0x80172AF4)
            // Fallback replays addiu sp,-0x30 and saves ra at sp+0x1C before tail jump. Suppression
            // returns zero. K76: Saves all four incoming argument home slots, loads item
            // record/owner, checks throw flag a3 and dispatches kind callback plus release/effect
            // helpers. Existing 0x30 frame.
            constant throw_native_resume(0x80172B80)
            // AllGunsProjectileAndNativeRuntime.asm caller comment: native bullet spawn tailcall.
            // K76: Callable 0x20 frame: traverses object+0x84 fighter record, held item +0x84C and
            // its record +0x84; calls 0x80175A60 and decrements unsigned halfword item record
            // +0x33E.
            constant golden_gun_bullet_spawn(0x80175AD8)
            // TagTeam.asm upstream: itMainSetFighterRelease. Native: a0 item object, record at
            // +0x84, owner fighter via record +8; detaches ownership, computes position, clears
            // reciprocal fighter +0x84C and updates item flags/velocity. Frame 0x48; fifth argument
            // is stack-passed.
            constant release_from_fighter(0x80172984)
            // Native dropped/knocked-away item release entry for character ID 0xC; uses temporary
            // swap frame. Native: a0 item object; selects drop callback by item kind, calls it if
            // present, obtains owner halfword +0x290, calls 0x80172984 with release values and
            // a3=0x38, then processes sound. All Guns/drop-table hooks active.
            constant swap_countdown_native_handler(0x80172AEC)
            // a0 = non-null saved item/object at sp+0x30; delay slot reserves 0x30 bytes, caller
            // releases it on return. Native: a0 item object; clears record +8, writes byte +0x14=4
            // and sets bit 7 of byte +0x2CF. No nested call.
            constant swap_restore_native_handler(0x8017279C)
        }

        scope falcon {
            // Falcon Dive entry stores a0 at native sp+0x20, loads f6 from a0+0x78 and clears f4.
            // K76: Sets action speed bits 0x3F3851EC and arguments a2=0,a3=1; floating comparison
            // f6<=f4 selects Falcon dive state/action path with K76 hooks. Existing 0x28 frame.
            constant dive_entry_resume(0x801602C0)
            // Native Dive start fallback reconstructs 0x20-byte frame and saves ra at sp+0x1c. K76:
            // Saves s0/s1 in existing 0x20 frame, obtains fighter record, tests +0x14C and selects
            // physics paths using +0x17C and velocity/angle helpers.
            constant dive_start_resume(0x8015FDBC)
            // Native Dive end fallback reconstructs 0x18-byte frame and saves ra at sp+0x14. K76:
            // Calls native 0x8015FCE8 then restores ra and releases existing 0x18 frame.
            constant dive_end_resume(0x8015FFC8)
            // Call original ground physics before checking Falcon ID and applying enabled Remix
            // velocity adjustments. Native: a0 fighter object; uses joint/record geometry and
            // facing to update velocity +0x60/+0x68, calls 0x800D87D0. K76 translation multipliers
            // modify reachable code.
            constant kick_ground_physics_native_call(0x800D8C14)
            // a0=fighter GObj; wrapper saves it at sp+0x18 before native aerial kick physics.
            // Native: Caller-role name only: effect state gate using record +0x184 and flag +0x18F.
            // Starts effect through 0x80101ED8 or removes via 0x800E9C3C; clears handled request.
            // Frame 0x20.
            constant kick_air_physics_native_call(0x8015FC30)
            // a0 = fighter GObj. Loads fighter record via +0x84, passes its +0x48/+0x4C/+0x50
            // addresses in a1/a2/a3 to 0x800D9260. Frame 0x18, ra restored; exact transitive
            // physics helper ABI not established.
            constant kick_air_common_physics_call(0x800D93E4)
            // a0 = fighter GObj. Loads fighter record from a0+0x84; zeros all ten float words from
            // fighter+0x48 through +0x6C (last in return delay slot). No frame or scalar result; v0
            // is the loaded fighter pointer.
            constant contact_action_native_setup(0x800D9444)
            // a0/a1 restored from attacker/target stack slots; original contact routine called
            // before private state checks. jal; emitted delay slots: lw a1, 0x18(sp); lw a1,
            // 0x1c(sp). Native: a0/a1 fighter objects; clears old contact +0x840, sets link +0x844,
            // changes facing and flags and invokes native capture/status handling. Frame 0x40.
            constant resolve_native_contact(0x8014D2A0)
            // a0/a1=objects from sp+0x18/sp+0x2c; a2=sp+0x38 output buffer. Caller reads float from
            // buffer and compares magnitude. jal; emitted delay slot: addiu a2, sp, 0x38. Native:
            // a0/a1 fighter objects, a2 writable XYZ; either zeros vector or computes relative
            // position using 0x800EDF24 and 0x80018FF4. K76 Falcon dive offset changes active.
            constant contact_query_native_call(0x8014D0F0)
            // a0 = writable XYZ, a1 = readable XYZ. Adds corresponding float components to a0 in
            // place, returns v0=a0. No frame; third store occurs in jr ra delay slot. This is not
            // an output-only a1.
            constant contact_position_native_call(0x80018FBC)
            // a0/a1 loaded from saved object slots; native contact cleanup before clearing private
            // target link. jal; emitted delay slots: lw a1, 0x2c(sp); lw a1, 0x28(sp). Native:
            // a0/a1 fighter objects; selects argument to 0x8014ADB0 using bit 12 of first record
            // +0x190, clears second +0x844 and first +0x840. Frame 0x20.
            constant contact_owner_cleanup_call(0x8014AECC)
            // a0 = writable fighter record, a1 = contact control byte, a2/a3 = callbacks. Stores
            // low a1 byte at +0x194, sets bit 0x20 at +0x192, writes a2/a3 at +0x838/+0x83C. Spills
            // a1 to caller's sp+4; no frame or scalar return.
            constant ground_action_native_setup(0x800E80A4)
            // a0 = fighter record, not GObj. Loads attribute pointer at +0x9C8 and passes its +0x50
            // float bits in a1 to 0x800D8E78. That leaf clamps float[fighter+0x48] to
            // [-limit,+limit]; no scalar result. Wrapper restores ra and 0x18-byte frame.
            constant ground_transition_native_call(0x800D8EB8)
            // Native interrupt check runs with a filtered pressed-button halfword at fighter+0x1be;
            // wrapper restores original inputs afterward. Native: a0 fighter object; ordered
            // interrupt-check chain short-circuits on nonzero result. Frame 0x20; nested helpers
            // may themselves be hooked.
            constant recovery_interrupt_native_call(0x8013E070)
        }

        scope versus {
            // Versus submenu page flag selects skip path instead of ordinary native navigation.
            // K76: Reads native versus-menu state 0x8013497C and branches into page/button
            // handling; K76 expanded menu logic remains, exit releases 0x50 frame.
            constant page_navigation_skip(0x80133F20)
            // Versus submenu left/right skip restores ra from native sp+0x14 in delay slot. j;
            // emitted delay slot: lw ra, 0x14(sp). K76: Active K76 epilogue releases 0x50 frame and
            // returns (original used 0x40). Caller must have established the current frame.
            constant page_navigation_skip_lr(0x801345B8)
            // Store selected row via t7, then adjust v1 by 0x4d08 in delay slot before native
            // continuation. j; emitted delay slot: addiu v1, v1, 0x4d08. K76: Clears versus-menu
            // state 0x8013497C; reads v1 bytes +2/+3 and uses row/page-specific arithmetic to
            // compute cursor index. K76 differs from original selection logic.
            constant cursor_row_store_resume(0x801336DC)
        }

        scope command {
            // Restores 0x10-byte scratch frame, computes a1*t3 into t6 for original texture index
            // path. K76: Forms t2=s1+t6, selects texture pointer at +0x294 and branches on null.
            // Native texture update helpers and K76 texture mapping hooks operate inside existing
            // 0xC0 frame.
            constant texture_index_resume(0x800DF1F8)
            // Native texture-form path continues except excluded texture-form IDs, which return
            // directly. K76: Uses fighter record v0, costume byte +0xE and descriptor
            // +0x9C8->+0x330 to select texture data; updates record fields without additional
            // frame.
            constant texture_form_resume(0x800E9634)
            // Native hitbox action path reloads t8 from s2+0x18 and sets at=-0x401 before resuming.
            // K76: Passes s5 as a0, writes t8 at +0x808, loads owner/action values from s1/s2 and
            // saves masked halfword bit to fifth argument slot. Calls damage-owner helper; existing
            // 0xC8 frame.
            constant hitbox_action_load_resume(0x800E4474)
        }

    }

    scope native {
        // Native heap allocator (malloc): a0 = byte count, a1 = alignment; v0 = allocation.
        // CharacterSelect.use_custom_heap_structs_ selects the heap descriptor.
        // Use power-of-two alignment; cursor arithmetic overflow is unchecked.
        // The main heap expansion hook can retry between regions; exhaustion is not a NULL-return contract.
        // Non-main overflow reaches a diagnostic and infinite loop.
        constant allocate_heap_(0x80004980)

        // a0 = writable heap descriptor, a1 = initial word, a2 = base, a3 = extent.
        // Sets +0=a1, +4/+0xC=base, +8=base+extent. Does not clear the saved expansion interval.
        constant reset_heap_(0x80006D54)

        // a0 = object, a1/a2 = byte-sized parameters; forwards object byte +0x56.
        // Object must be live; native list insertion and pool operations require valid membership.
        constant apply_render_routine_(0x80008CC0)

        // Animation state-machine routine; ChargeSmashAttacks.asm and BowserSpecial.asm. Native: a0
        // object, a1 float bits; traverses joint chain starting at +0x74 using 0x8000BAA0, stores
        // value at each joint +0x78. Frame 0x28 saves s0/f20/ra.
        constant animation_fsm_(0x8000BB04)

        // Native sound-effect playback; BowserSpecial.asm identifies this as Play FGM. Native: a0
        // low16 sound ID; checks native sound table count and invokes 0x80026958 for valid ID, zero
        // otherwise. K76 FGM special-ID hook active.
        constant play_fgm_(0x800269C0)

        // Native bcopy: a0 source, a1 destination, a2 byte count; TagTeam.asm. Native: a0 source,
        // a1 destination, a2 nonnegative byte count; overlap-aware forward/backward copy with
        // alignment fast paths. Original destination returned in v0; no nested call.
        constant copy_bytes_(0x80035430)

        // ftManagerSetupFilesPlayablesAll; CharacterDataScreen.asm. No input consumed. Calls
        // 0x800D7710 for consecutive kinds starting at 0 until loop count. K76
        // Character.assign_file_pointers_ replaces count 12 with NUM_CHARACTERS (0x61). Frame 0x20,
        // saves s0/s1; helper internals not reviewed.
        constant setup_all_playable_fighter_files_(0x800D782C)

        // ftManagerSetupFilesAllKind; CharacterDataScreen.asm. a0=kind. Reads kind table 0x80116E10
        // and pointer at +0x28; if dereferenced value is zero, calls 0x800D7694 and 0x800D7710. K76
        // Costumes.icon_palette_override_ preserves kind and, when extra costumes exist, replaces
        // stock-icon palette pointer and copies palette entries before return. Native frame 0x18,
        // hook adds 0x10.
        constant setup_fighter_kind_files_(0x800D786C)

        // ftManagerAllocAnimHeapKind; TagTeam.asm. a0=character kind. Loads pointer from table
        // 0x80116E10 +4*kind, reads size word +0x74, calls native allocator 0x80004980 with
        // alignment 16; forwards v0. Frame 0x18; CSS custom heap hook applies transitively.
        constant allocate_fighter_animation_heap_(0x800D78B4)

        // ftManagerMakeFighter. a0 = constructor descriptor; constructs fighter GObj and record.
        // Links GObj+0x84 to fighter data and fighter+4 back to GObj; initializes action state.
        // K76 constructor hooks apply. Clears one-shot callback +0xA0C.
        // Construction failure recovery and resource ownership are not fully established.
        constant make_fighter_(0x800D7F3C)

        // Common grounded physics; MarinaSpecial.asm / MarthSpecial.asm. a0=fighter GObj. Uses
        // record +0x84, packed surface index (word +0xF4 & 0xFFFF00FF), attributes +0x9C8.
        // Multiplies indexed friction by attribute float +0x24; passes float bits in a1 to
        // 0x800D8978, then calls 0x800D87D0 with original GObj. K76 Surface.get_friction_ uses
        // extended friction table. Frame 0x18; helper internals not fully reviewed.
        constant ground_physics_(0x800D8BB4)

        // Horizontal aerial velocity/joystick routine; BowserSpecial.asm and ConkerSpecial.asm.
        // a0=fighter record; a1=absolute stick threshold, a2=acceleration float bits, a3=max-speed
        // float bits. Reads signed stick X +0x1C2; if abs(X)>=threshold, adds X*acceleration to
        // float +0x48 and clamps to +/-max speed. Else leaves velocity. Leaf; no call.
        constant air_horizontal_velocity_(0x800D8FC8)

        // Air physics allowing player control; DragonKingSpecial.asm / PeachSpecial.asm. a0=fighter
        // GObj. Loads record +0x84 and attributes +0x9C8; flag bit 19 of word +0x18C selects
        // 0x800D8DA0 vs 0x800D8E50. Calls 0x800D8FA8; if v0==0 calls 0x800D9044 and 0x800D9074 with
        // record/attributes. Frame 0x20, saves s0/s1; helper details not asserted.
        constant air_physics_with_control_(0x800D90E0)

        // Normal air physics without player control; DragonKingSpecial.asm / MarinaSpecial.asm.
        // a0=fighter GObj. Same flag-dependent calls 0x800D8DA0/0x800D8E50 and 0x800D8FA8 as
        // controlled path; if v0==0 calls 0x800D9074 only (omits 0x800D9044). Frame 0x20; saves
        // s0/s1.
        constant air_physics_without_control_(0x800D91EC)

        // ftAnimEndCheckSetStatus. a0 = fighter GObj, a1 = status callback.
        // Calls a1 with GObj when float[object+0x78] <= 0.0; returns v0=1, otherwise 0.
        // No null check of a1; callback must be valid.
        constant animation_end_check_set_status_(0x800D9480)

        // Transition to fall on animation end; SonicSpecial.asm. a0=fighter GObj. Calls 0x800D9480
        // with a1=0x8013F9E0 (fall callback), forwards v0; frame 0x18. Animation threshold and side
        // effects as above.
        constant animation_end_to_fall_(0x800D94E8)

        // Common ground collision; transition on lost floor; BanjoSpecial.asm. Native: a0 fighter
        // object, a1 callback; calls 0x800DDDA8, invokes callback on zero result, returns 0 on that
        // path or 1 otherwise. Frame 0x18.
        constant ground_collision_check_(0x800DDDDC)

        // Common air collision: landing without ledge grab; AirDodge.asm / BanjoSpecial.asm.
        // Native: a0 fighter object, a1 callback; calls 0x800DE6B0, invokes callback on nonzero
        // result and returns 1, otherwise 0. Frame 0x18.
        constant air_collision_check_no_ledge_(0x800DE6E4)

        // Transition to idle; AirDodge.asm / BanjoSpecial.asm. a0=fighter GObj; native uses record
        // +0x84, state word +0x14C==1 to select 0x8013F9E0 (air) else 0x8013E1C8. K76 TagTeam
        // boss_native_entry_guard_ checks mode/screen and kind 0xC, refreshes boss target then
        // jumps to revival_clear_resume; other cases replay native 0x18-byte prologue.
        constant transition_to_idle_(0x800DEE54)

        // Set grounded state; BanjoSpecial.asm / ConkerSpecial.asm. a0=fighter record (not GObj).
        // Clears +0x14C and jump byte +0x148, clears bit 3 of +0x28E; stores float(facing word
        // +0x44) * X velocity +0x48 at +0x60. Leaf; return delay stores velocity.
        constant set_grounded_state_(0x800DEE98)

        // Set aerial state; BanjoSpecial.asm. a0=fighter record. Sets +0x14C=1, clears float at
        // *(record+0x8E8)+0x24, copies it to +0x50. Normally sets +0x148=1; active
        // FootStool.num_jumps_no_reset skips that store for the footstool collision callback at
        // +0x9E4. No new stack frame.
        constant set_aerial_state_(0x800DEEC8)

        // Native action transition. a0 = fighter GObj, a1 = action, a2/a3 = frame/speed float bits,
        // fifth stack argument = flags. Updates fighter action and animation state.
        // Ordinary action descriptors install main/interrupt/physics/collision at +0x9D4/+0x9DC/+0x9E0/+0x9E4.
        // The alternate +0x20==3 path bypasses the ordinary action-bound callback reset.
        // Prior-action +0x9D8 may run first; one-shot +0xA0C receives the GObj and is cleared after use.
        // Character.on_action_changed and InputBuffer.on_action_change can modify state again.
        // Do not retain stale action callbacks across transitions.
        constant change_action_(0x800E6F24)

        // Movement/control enable routine; Training.asm. a0=fighter GObj. Gets record +0x84, clears
        // bit 1 of byte +0x18F in return delay. Leaf, no other record writes.
        constant enable_fighter_control_(0x800E7F68)

        // Sets fighter struct byte 0x193 to a1; DragonKingSpecial.asm; broader semantics not
        // asserted. a0=fighter record, a1=flag byte; stores a1 to caller home slot +4 and byte
        // +0x193. Active SinglePlayerModes.mh_set_fighter_flag_ ORs bit 3 for kind 0xC except
        // screen 1 with nonzero record byte +0x23; otherwise original byte. Requires valid record
        // on store path.
        constant set_fighter_control_byte_(0x800E8098)

        // Set fighter model part; Kirby.asm / KirbyHat.asm. a0=fighter GObj, a1=part index, a2=part
        // value. Gets record +0x84, stores byte at record+0x974+2*a1, ORs bit 4 in byte +0x18C
        // (return delay). Leaf; caller must supply valid index.
        constant set_model_part_(0x800E8EAC)

        // Swap fighter model part; Kirby.asm / KirbyHat.asm. Native: a0 fighter object; traverses
        // model nodes from +0x8F8, compares part indices at +0x97C/+0x97D, calls 0x800091F4 and
        // 0x800C8CB8. KirbyHats hook active.
        constant swap_model_part_(0x800E8ECC)

        // Sets costume ID and shade among other state; SinglePlayerModes.asm. Native: a0 fighter
        // object, a1 costume and a2 shade; iterates model nodes and reconstructs part/material
        // state. Frame 0x58; KirbyHats extension active.
        constant apply_fighter_costume_and_shade_(0x800E9248)

        // Ends graphics effect; Mewtwo.asm / WolfSpecial.asm. Native: a0 fighter object; calls
        // 0x800E9B64 with callback 0x800E9BE8, clears bit 4 of record +0x18F. Frame 0x20.
        constant end_graphics_effect_(0x800E9C3C)

        // Get team costume ID; Teams.asm / CharacterSelect.asm. a0=kind, a1=team ID; native returns
        // unsigned costume byte at table + kind*8 + team. K76 Teams.get_team_costume_ uses extended
        // table for team>=3, indexing kind*NUM_NEW_TEAMS+(team-3); original team path uses
        // relocated native table. No bounds check; valid IDs required.
        constant get_team_costume_(0x800EC104)

        // efManagerSetPrevStructAlloc; SSonic.asm. a0=effect record to return to list. Writes
        // previous head 0x801313BC into record+0, installs a0 as head, increments count at
        // 0x801313C0 in return delay. Leaf; inserts existing record rather than allocating bytes.
        constant allocate_previous_effect_struct_(0x800FD4F8)

        // Falcon Punch animation/effect struct routine; Mewtwo.asm / WolfSpecial.asm. Native: a0
        // fighter object; creates effect using descriptor, handles null return, links effect to
        // object, selects bone and scales transform by facing. K76 CaptainShared changes descriptor
        // and bone selection.
        constant falcon_punch_effect_(0x80101F84)

        // efManagerDeadExplodeMakeEffect: a0 position, a1 player, a2 type; Smashketball.asm.
        // Native: a0 position pointer, a1 port, a2 type; selects port/type effect color, creates
        // particle/environment objects with null checks, sets visual position/parameters. Frame
        // 0x40; accessibility scale hook active.
        constant make_death_explosion_effect_(0x801021C0)

        // Native match-end trigger; KingOfTheHill.asm / Smashketball.asm. Scene-specific entry
        // point. Native: Interior native continuation begins with jalr t9; needs valid callback and
        // preexisting native frame, not a normal callable entry. Performs match-end timing/audio
        // work with HRC hook active.
        constant trigger_match_end_(0x80113218)

        // mnVSModeUpdateButton; VsRemixMenu.asm. VS menu scene. Native: a0 menu object, a1
        // selection state; selects palette and traverses sprites, copying colors to +0x60..+0x62
        // and +0x28..+0x2A. Frame 0x28.
        constant update_vs_menu_button_(0x80131F4C)

        // mnVSModeMakeButton; VsRemixMenu.asm. VS menu scene. Native: Creates menu button sprite(s)
        // via 0x800CCFDC; uses owner and coordinate arguments, writes sprite flags and position.
        // Frame 0x28.
        constant make_vs_menu_button_(0x80132024)

        // mnBattleSaveMatchInfo; VsRemixMenu.asm. Native: CSS-overlay routine copies scene
        // selection globals into VS configuration 0x800A4D08, loops native port records and
        // counters. CharacterSelect random and Sonic hooks active.
        constant save_match_info_(0x8013A664)

        // Native bottom blast-zone KO routine; Blastzone.asm. Native: a0 fighter object; KO
        // preparation, native action 0, final stock processing and death effect/voice creation.
        // Frame 0x48; private-port and stage hooks active.
        constant ko_bottom_blastzone_(0x8013C1C4)

        // Returns 0xB, 0xC or 0xD based on stick input; DededeSpecial.asm. Native: Uses magnitude
        // of signed low byte of a0 (with native signed-byte overflow behavior); returns action 0xD
        // for magnitude >=62, 0xC for >=26, 0xB otherwise.
        constant get_stick_jump_action_(0x8013E340)

        // Returns zero if no jump, otherwise jump type; CrashSpecial.asm / LankySpecial.asm.
        // Native: a0 fighter record; signed stick Y +0x1C3 >=53 with byte +0x269<4 returns 1;
        // otherwise helper 0x8013F450 yields 2 if nonzero, else 0. Tap-jump/Dpad hooks active.
        constant check_jump_(0x8013F474)

        // ftCommonJumpAerialCheckInterruptCommon; LankySpecial.asm. Native: a0 fighter object;
        // early gate, jump-count +0x148 versus attribute +0x64 and character checks; invokes jump
        // handler and returns 1 if taken, else 0. Frame 0x20; air dodge/footstool/Marina hooks
        // active.
        constant check_aerial_jump_interrupt_(0x8014019C)

        // ftCommon_DamageFlyRoll_UpdateModelRoll; LankySpecial.asm. Native: a0 fighter object; sums
        // velocity X/Y components, calls 0x8001863C, multiplies f0 by facing and stores to model
        // node +0x30; calls 0x800EB528. Frame 0x20.
        constant update_damage_fly_roll_(0x80140744)

        // Aerial attack input check; SonicSpecial.asm / PeachSpecial.asm. Native: a0 fighter
        // object; input mask intersection, stick thresholds and held-item check determine aerial
        // attack/item throw path. Frame 0x58; PeachFloat/Item hooks active.
        constant check_aerial_attack_input_(0x80150B00)

        // Stage item spawn; Hazards.asm. Native: a0 owner/source, a1 item kind; dispatches
        // constructor table 0x8018946C with remaining register/stack args, returns object or null
        // and performs conditional initial effect setup. Extended spawn/GFX hooks active.
        constant spawn_stage_item_(0x8016EA78)

        // Native item pickup initiation; Item.asm / MarinaSpecial.asm. Native: a0 item object, a1
        // fighter object; links item owner +8 and fighter +0x84C reciprocally, copies owner
        // attributes, sets flags, clears velocity and invokes pickup/sound helpers. Frame 0x50;
        // item hooks active.
        constant initiate_item_pickup_(0x80172CA4)

    }
