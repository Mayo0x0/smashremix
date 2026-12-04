// VsRemixMenu.asm
if !{defined __VS_REMIX_MENU__} {
define __VS_REMIX_MENU__()
print "included VsRemixMenu.asm\n"

// @ Description
// This file allows for a VS menu for Remix modes

scope VsRemixMenu {

    // Modes
    scope mode {
        constant DEFAULT(0x0)
        constant TWELVE_CB(0x1)
        constant TAG_TEAM(0x2)
        constant KOTH(0x3)
        constant SMASHKETBALL(0x4)
        constant TUG_OF_WAR(0x5)
    }

    page_flag:
    dw 0;

    // Flag for VS Modes
    vs_mode_flag:
    dw mode.DEFAULT;

    // Existing K76 flag distinguishing Tag Tug from ordinary Tag Team.
    tag_tug_flag:
    dw OS.FALSE

    // @ Description
    // The game mode setting as set on VS Mode menu before entering CSS
    global_game_mode:
    dw 1

    // @ Description
    // The time setting as set on VS Mode menu before entering CSS
    global_time:
    dw 8

    // @ Description
    // The stocks setting as set on VS Mode menu before entering CSS
    global_stocks:
    dw 8

    // @ Description
    // The teams flag as set on VS Mode menu before entering CSS
    global_teams:
    dw OS.FALSE

    // @ Description
    // The stage select flag before entering CSS
    global_stage_select:
    dw OS.TRUE

    // @ Description
    // The stage value stored before entering CSS
    global_stage:
    dw Stages.id.PEACHS_CASTLE

    // @ Description
    // The stockmode_table values stored before entering CSS
    global_stockmode_table:
    dw 0, 0, 0, 0

    // @ Description
    // The stock_count_table values stored before entering CSS
    global_stock_count_table:
    db -1, -1, -1, -1

    // @ Description
    // The previous_stock_count_table values stored before entering CSS
    global_previous_stock_count_table:
    db -1, -1, -1, -1

    // @ Description
    // These tables help render the menu buttons.
    // Each row is size 0x10:
    // 0x00 = (word) routine to create button, or 0 if generic
    // 0x04 = (byte) screen to jump to
    // 0x05 = (byte) vs_mode_flag value to set when selected
    // 0x06 = (byte) page_flag value to set when selected
    // 0x07 = (byte) TwelveCharBattle.twelve_cb_flag value to set when selected
    // 0x08 = (hw) button text X, float (loaded with lui)
    // 0x0A = (hw) button text Y, float (loaded with lui)
    // 0x0C = (word) offset to button text texture
    menu_button_table:
    dw 0;           db 0x10, mode.DEFAULT,      0x0, 0x0; dh 0x4319, 0x4210; dw 0x000024C8 // VS Start
    dw 0x80132A4C;  db 0x00, mode.DEFAULT,      0x0, 0x0; dh 0x42D8, 0x4296; dw 0x00002748 // Rule
    dw 0x80132D04;  db 0x00, mode.DEFAULT,      0x0, 0x0; dh 0x42C2, 0x42E2; dw 0x00000000 // Time Stock
    dw 0;           db 0x0A, mode.DEFAULT,      0x0, 0x0; dh 0x428E, 0x4317; dw 0x00003828 // VS Options
    dw 0;           db 0x09, mode.DEFAULT,      0x1, 0x0; dh 0x4238, 0x433E; dw 0x000075B8 // Remix Modes
    constant PAGE_1_MAX(0x4)

    remix_menu_button_table:
    dw 0;           db 0x10, mode.TWELVE_CB,    0x1, 0x1; dh 0x4304, 0x4210; dw 0x00006760 // 12cb
    dw 0;           db 0x10, mode.TAG_TEAM,     0x1, 0x0; dh 0x4305, 0x4292; dw 0x00007D38 // Tag Team
    dw 0;           db 0x10, mode.KOTH,         0x1, 0x0; dh 0x42AA, 0x42E0; dw 0x000084B8 // King of the Hill
    dw 0;           db 0x10, mode.SMASHKETBALL, 0x1, 0x0; dh 0x428E, 0x4317; dw 0x00008C38 // Smashketball
    dw 0;           db 0x09, mode.DEFAULT,      0x2, 0x0; dh 0x4260, 0x433E; dw 0x000093B8 // Tug of War
    constant PAGE_2_MAX(0x4)

    // K76 third page: Tug of War and Tag Tug share the page.
    tug_menu_button_table:
    dw 0; db 0x10, mode.TUG_OF_WAR, 0x2, 0; dh 0x4314, 0x4208; dw 0x000093B8
    tag_tug_button_record:
    dw 0; db 0x10, mode.TAG_TEAM, 0x2, 0; dh 0x4313, 0x4292; dw 0x00009B38


    // @ Description
    // The following patches enable a new button on the VS Game Mode menu (on page 1)
    scope add_button_: {
        // Adjust max index from 3 to 4 when pressing up
        OS.patch_start(0x124828, 0x80133E78)
        jal     K76RemixMenuDispatch.vs_menu_count_dispatch_ // K76 recovered call target
        lw      v0, 0x0000(v1)              // original line 1 - v0 = cursor index
        OS.patch_end()
        // Adjust max index from 3 to 4 when pressing down
        OS.patch_start(0x124990, 0x80133FE0)
        jal     K76RemixMenuDispatch.menu_secondary_row_count // K76 recovered call target
        lw      v0, 0x4948(v0)              // original line 1 - v0 = cursor index
        OS.patch_end()
        // Adjust scroll wrap pause time index check from 3 to 4 when pressing down
        OS.patch_start(0x12495C, 0x80133FAC)
        jal     K76RemixMenuDispatch.menu_last_row_index // K76 recovered call target
        lw      v0, 0x4948(v0)              // original line 1 - v0 = cursor index
        OS.patch_end()

        // This adds the new button's object pointer to the stack (makes GObj** buttons[/* */] be length 5 instead of length 4)
        OS.patch_start(0x12456C, 0x80133BBC)
        jal     add_button_
        lui     v1, 0x8013                  // original line 1
        OS.patch_end()

        li      t0, 0x80134940              // t0 = address of new button object pointer
        sw      t0, 0x0010(t6)              // save it to the stack

        jr      ra
        addiu   v1, v1, 0x4980              // original line 2

        _wrap_fix_up:
        OS.read_word(page_flag, t8)
        lli     t7, 1
        lli     t9, 2
        beq     t8, t9, _up_return
        nop
        lli     t7, 4
        _up_return:
        jr      ra
        nop

        _wrap_fix_down:
        OS.read_word(page_flag, t8)
        lli     at, 1
        lli     t9, 2
        beq     t8, t9, _down_return
        nop
        lli     at, 4
        _down_return:
        jr      ra
        nop

        _wrap_fix_down_timer:
        OS.read_word(page_flag, t8)
        lli     at, 0
        lli     t9, 2
        beq     t8, t9, _timer_return
        nop
        lli     at, 3
        _timer_return:
        jr      ra
        nop
    }

    // Select the native menu-record table for the current page.
    scope select_button_table_: {
        OS.read_word(page_flag, t7)
        beqz    t7, _page_one
        lli     t8, 1
        beq     t7, t8, _page_two
        nop
        li      at, tug_menu_button_table
        jr      ra
        nop
        _page_two:
        li      at, remix_menu_button_table
        jr      ra
        nop
        _page_one:
        li      at, menu_button_table
        jr      ra
        nop
    }

    // Store mode selection and distinguish the Tag Tug record by identity.
    scope select_mode_from_record_: {
        li      v0, vs_mode_flag
        sw      a0, 0(v0)
        li      t0, tag_tug_flag
        sw      r0, 0(t0)
        li      t1, tag_tug_button_record
        bne     at, t1, _return
        nop
        lli     t2, 1
        sw      t2, 0(t0)
        _return:
        jr      ra
        nop
    }


    // @ Description
    // Overwrite button creation routine starting at 0x80132154 and ending at 0x80132238, as well as 0x80132EBC - 0x80132FD8.
    // This saves RAM space.
    OS.patch_start(0x122B04, 0x80132154)
        button_positions:
        dh 0x42F0, 0x41F8; // 1
        dh 0x42C2, 0x428C; // 2
        dh 0x4294, 0x42DA; // 3
        dh 0x424C, 0x4314; // 4
        dh 0x41E0, 0x433B; // 5

        // Re-write the 1P Game button creation routine to be generic.
        // It starts at 0x80131E34 (ROM 0x11DF44).
        // @ Arguments
        // a0 - index in menu_button_table
        scope create_menu_button_: {
            addiu   sp, sp, -0x0028             // allocate stack space
            sw      ra, 0x001C(sp)              // save ra
            sw      a0, 0x0020(sp)              // save index in menu_button_table

            sll     t6, a0, 0x0004              // t6 = offset in menu_button_table
            jal     K76RemixMenuDispatch.vs_menu_descriptor_and_title_dispatch_
            nop
            nop
            nop
            nop
            nop
            nop
            addu    at, at, t6                  // at = menu_button_table entry
            sw      at, 0x0018(sp)              // save menu_button_table entry address in stack

            lw      at, 0x0000(at)              // at = button creation routine, or 0
            beqz    at, _generic_creation       // if no button routine, use generic creation routine
            nop

            jalr    at                          // call button routine
            nop

            b       _finish                     // skip the rest of the routine
            nop

            _generic_creation:
            j       create_button_generic_
            nop

            _finish:
            lw      ra, 0x001C(sp)              // restore ra
            jr      ra
            addiu   sp, sp, 0x0028              // deallocate stack space
        }
    OS.patch_end()
    OS.patch_start(0x12386C, 0x80132EBC)
        // @ Description
        // Had to split things up
        scope create_button_generic_: {
            or      a0, r0, r0                  // a0 = Global Object ID
            or      a1, r0, r0                  // a1 = routine to run every frame (none)
            addiu   a2, r0, 0x0004              // a2 = group
            jal     Render.CREATE_OBJECT_       // v0 = button object
            lui     a3, 0x8000                  // a3 = display order

            sw      v0, 0x0024(sp)              // save v0

            lw      t6, 0x0020(sp)              // t6 = index in menu_button_table
            sll     t6, t6, 0x0002              // t6 = offset in menu button object array
            li      at, 0x80134930              // at = menu button object array start
            addu    at, at, t6                  // at = address to store menu button object reference
            sw      v0, 0x0000(at)              // store menu button object reference
            lw      at, 0x0018(sp)              // at = menu_button_table entry address
            sw      at, 0x0084(v0)              // save menu_button_table entry address on object

            or      a0, v0, r0                  // a0 = object
            li      a1, Render.TEXTURE_RENDER_  // a1 = texture render routine
            addiu   a2, r0, 0x0002              // a2 = room
            addiu   t6, r0, 0xFFFF              // t6 = -1
            sw      t6, 0x0010(sp)              // 0x0010(sp) = -1
            jal     Render.DISPLAY_INIT_        // initialize display object
            lui     a3, 0x8000                  // a3 = display order

            jal     K76RemixMenuDispatch.menu_title_select
            nop
            lw      t6, 0x0020(sp)              // t6 = index in button_positions
            sll     t6, t6, 0x0002              // t6 = offset inbutton_positions
            addu    at, at, t6                  // at = address in button_positions
            lw      a0, 0x0024(sp)              // a0 = button object

            lhu     a1, 0x0000(at)              // a1 = button X, unshifted
            sll     a1, a1, 0x0010              // a1 = button X
            lhu     a2, 0x0002(at)              // a2 = button Y, unshifted
            sll     a2, a2, 0x0010              // a2 = button Y
            jal     0x80132024                  // mnVSModeMakeButton()
            addiu   a3, r0, 0x0011              // a3 = width

            lui     t7, 0x8013
            lw      t7, 0x4948(t7)              // t7 = cursor index
            lw      a0, 0x0020(sp)              // a0 = index in menu_button_table
            or      a1, r0, r0                  // a1 = button_status (0 = default; 1 = highlighted; 2 = selected)
            beql    t7, a0, pc() + 8            // if this button should be highlighed, then set it
            lli     a1, 0x0001                  // a1 = button_status highlighed
            jal     0x80131F4C                  // mnVSModeUpdateButton()
            lw      a0, 0x0024(sp)              // a0 = button object

            lw      a0, 0x0024(sp)              // a0 = button object
            lui     t8, 0x8013
            lw      t8, 0x4A4C(t8)              // t8 = file 0x006 start
            lw      at, 0x0018(sp)              // at = menu_button_table entry
            lw      t9, 0x000C(at)              // t9 = button text offset
            jal     Render.TEXTURE_INIT_        // draw button text texture
            addu    a1, t8, t9                  // a1 = address of text texture

            lli     t2, 0x0201                  // t2 = image flags
            sh      t2, 0x0024(v0)              // update image flags

            lw      at, 0x0018(sp)              // at = menu_button_table entry
            lhu     t9, 0x0008(at)              // t9 = button text X, unshifted
            sll     t9, t9, 0x0010              // t9 = button text X
            sw      t9, 0x0058(v0)              // save X
            lhu     t9, 0x000A(at)              // t9 = button text Y, unshifted
            sll     t9, t9, 0x0010              // t9 = button text Y
            sw      t9, 0x005C(v0)              // save Y
            lli     t2, 0x00FF                  // t2 = 0x000000FF (black)

            j       create_menu_button_._finish
            sw      t2, 0x0028(v0)              // update color
        }
    OS.patch_end()

    // @ Description
    //  Renders the menu buttons
    scope render_menu_buttons_: {
        OS.patch_start(0x1250A0, 0x801346F0)
        j       K76RemixMenuDispatch.vs_menu_mode_setup_dispatch_
        nop
        _return:
        jal     create_menu_button_
        lli     a0, 0x0004                  // a0 = 5 (Remix Modes)
        // only draw on first page
        OS.read_word(page_flag, a0)         // a0 = page_flag
        bnez    a0, _finish                 // if on the 2nd page, don't draw
        nop
        jal     0x80132238                  // mnVSModeMakeRuleValue()
        nop
        jal     0x80132BA0                  // mnVSModeMakeTimeStockValue()
        nop
        _finish:
        OS.patch_end()

        OS.read_word(page_flag, t0)
        lli     t1, 2
        beq     t0, t1, _tug_page
        nop
        jal     create_menu_button_
        lli     a0, 0
        jal     create_menu_button_
        lli     a0, 1
        jal     create_menu_button_
        lli     a0, 2
        jal     create_menu_button_
        lli     a0, 3
        j       _return
        nop
        _tug_page:
        jal     create_menu_button_
        lli     a0, 0
        jal     create_menu_button_
        lli     a0, 1
        j       _finish
        nop
    }

    // @ Description
    // Checks the page to make sure we go back to page 1 from the Remix Modes page.
    // Make sure to exit the main function to avoid a crash.
    scope page_2_exit: {
        OS.patch_start(0x12474C, 0x80133D9C)
        jal     page_2_exit
        addiu   t6, r0, 0x0007                  // original line 2 - t6 = main menu screen ID
        jal     0x80005C74                      // original line 4 - syTaskmanSetLoadScene()
        sb      t5, 0x0001(v0)                  // original line 5 - set prev screen_id
        b       0x801345B4                      // exit main function early
        OS.patch_end()

        li      t5, page_flag
        lw      t0, 0(t5)
        beqz    t0, _exit
        lli     t1, 2
        addiu   t6, t6, 2
        beq     t0, t1, _third_page
        nop
        sw      r0, 0(t5)
        b       _exit
        nop
        _third_page:
        lli     t0, 1
        sw      t0, 0(t5)
        _exit:
        lbu     t5, 0(v0)
        jr      ra
        sb      t6, 0(v0)
    }

    // @ Description
    // Fixes a crash when pressing a button on the VS Mode menu due to the function
    // not being exited.
    scope fix_a_button_crash_: {
        OS.patch_start(0x1245FC, 0x80133C4C)
        b       0x80133C08                      // branch to a jal to 0x80005C74 that properly exits after
        OS.patch_end()
    }

    // @ Description
    // Overwrite button click handler code starting at 0x80133CD0 and ending at 0x80133D7C.
    // This saves RAM space.
    OS.patch_start(0x124680, 0x80133CD0)
    // v0 = button index
    sll     at, v0, 0x0002                  // at = offset to button object
    lui     a0, 0x8013
    addu    a0, a0, at                      // adjust for offset
    lw      a0, 0x4930(a0)                  // a0 = button object

    lw      at, 0x0084(a0)                  // at = menu_button_table entry or 0 if not a generic button
    beqz    at, 0x80133D7C                  // skip if not a generic button
    sw      at, 0x0018(sp)                  // save to stack

    jal     0x80131F4C                      // mnVSModeUpdateButton()
    addiu   a1, r0, 0x0002                  // a1 = highlight type clicked

    jal     0x800269C0                      // play FGM
    addiu   a0, r0, 0x009E

    jal     0x801337B8                      // mnVSModeSaveSettings()
    nop

    lli     t1, 0x0001                      // t1 = TRUE
    lui     at, 0x8013
    sw      t1, 0x4974(at)                  // sMNVSModeExitInterrupt = TRUE

    lw      at, 0x0018(sp)                  // at = menu_button_table entry
    lbu     a0, 0x0005(at)                  // a0 = value to set vs_mode_flag to
    jal     K76RemixMenuDispatch.menu_mode_write_adapter_
    nop
    nop
    lbu     t1, 0x0006(at)                  // t1 = value to set page_flag to
    li      v0, page_flag
    sw      t1, 0x0000(v0)                  // update page_flag
    lbu     t1, 0x0007(at)                  // t1 = value to set TwelveCharBattle.twelve_cb_flag to
    li      v0, TwelveCharBattle.twelve_cb_flag
    sw      t1, 0x0000(v0)                  // update TwelveCharBattle.twelve_cb_flag

    lui     v0, 0x800A
    addiu   v0, v0, 0x4AD0                  // v0 = address of current screen
    lbu     t9, 0x0000(v0)                  // t9 = current screen
    lbu     t0, 0x0004(at)                  // t0 = screen to jump to
    sb      t0, 0x0000(v0)                  // update next screen
    sb      t9, 0x0001(v0)                  // update prev screen

    jal     save_global_settings_           // save globals
    nop

    b       0x801345B4                      // finish
    nop
    OS.patch_end()

    // @ Description
    // Saves global values before leaving VS Mode menu
    // @ Arguments
    // a0 - vs_mode_flag
    scope save_global_settings_: {
        // Top-level stack frame so we can safely call into Toggles.vs_options_save_
        // (which jals further). All existing exit paths fall through _end, which
        // now restores ra. _apply_teams_costumes' nested frame still works — it
        // sits inside this outer frame and tears itself down before reaching _end.
        addiu   sp, sp, -0x0010
        sw      ra, 0x0004(sp)

        // Persist the live VS settings to SRAM so they survive a reboot. Runs
        // unconditionally on every menu-button exit; cheap, no Custom-Profile
        // dependency.
        jal     Toggles.vs_options_save_
        nop

        li      at, Global.vs.game_mode     // at = game_mode address
        lbu     t0, 0x0000(at)              // t0 = game_mode
        li      t1, global_game_mode
        sw      t0, 0x0000(t1)              // save game mode

        li      at, Global.vs.time          // at = time address
        lbu     t0, 0x0000(at)              // t0 = time
        li      t1, global_time
        sw      t0, 0x0000(t1)              // save time

        li      at, Global.vs.stocks        // at = stocks address
        lbu     t0, 0x0000(at)              // t0 = stocks
        li      t1, global_stocks
        sw      t0, 0x0000(t1)              // save stocks

        li      at, Global.vs.teams         // at = teams address
        lbu     t0, 0x0000(at)              // t0 = teams
        li      t1, global_teams
        sw      t0, 0x0000(t1)              // save teams

        li      at, Global.vs.stage_select  // at = stage_select address
        lbu     t0, 0x0000(at)              // t0 = stage_select
        li      t1, global_stage_select
        sw      t0, 0x0000(t1)              // save stage_select

        li      at, Global.vs.stage         // at = stage address
        lbu     t0, 0x0000(at)              // t0 = stage
        li      t1, global_stage
        sw      t0, 0x0000(t1)              // save stage

        li      at, StockMode.stockmode_table // at = stockmode_table address
        li      t1, global_stockmode_table  // t1 = global stockmode_table address
        lw      t0, 0x0000(t1)              // t0 = global stockmode_table p1
        sw      t0, 0x0000(at)              // set stockmode_table p1
        lw      t0, 0x0004(t1)              // t0 = global stockmode_table p2
        sw      t0, 0x0004(at)              // set stockmode_table p2
        lw      t0, 0x0008(t1)              // t0 = global stockmode_table p3
        sw      t0, 0x0008(at)              // set stockmode_table p3
        lw      t0, 0x000C(t1)              // t0 = global stockmode_table p4
        sw      t0, 0x000C(at)              // set stockmode_table p4

        OS.read_word(StockMode.stock_count_table, t0) // t0 = stock_count_table address
        li      t1, global_stock_count_table // t1 = global stock_count_table
        sw      t0, 0x0000(t1)              // save stock_count_table

        OS.read_word(StockMode.previous_stock_count_table, t0) // t0 = previous_stock_count_table address
        li      t1, global_previous_stock_count_table // t1 = global previous_stock_count_table
        sw      t0, 0x0000(t1)              // save previous_stock_count_table

        // This should run to sync costumes when it's going to be teams
        OS.read_word(vs_mode_flag, t0)      // t0 = vs_mode_flag
        lli     t1, mode.SMASHKETBALL
        beq     t0, t1, _apply_teams_costumes // always apply teams costumes for Smashketball
        OS.read_word(global_teams, at)      // at = default VS teams flag (yes, delay slot)
        beqz    t0, _check_teams            // if default VS, use at
        lli     t1, mode.KOTH
        OS.read_word(KingOfTheHill.teams, at) // at = KOTH teams flag
        beq     t0, t1, _check_teams        // if KOTH, check teams
        lli     t1, mode.TUG_OF_WAR
        bne     t0, t1, _end                // if not TUG_OF_WAR, skip
        OS.read_word(TugOfWar.teams, at)    // at = TUG_OF_WAR teams flag, yes, delay slot
        _check_teams:
        beqz    at, _end                    // if not teams, skip
        nop

        _apply_teams_costumes:
        addiu   sp, sp, -0x0010             // allocate stack space
        sw      ra, 0x0004(sp)              // save ra

        // force team colors to be used when calling mnVSModeSetCostumesAndShades
        li      at, 0x8013494C              // at = rule value
        lli     t0, 0x0003                  // t0 = stock team
        sw      t0, 0x0000(at)              // t0 = game mode

        jal     0x80133A8C                  // mnVSModeSetCostumesAndShades()
        nop

        lw      ra, 0x0004(sp)              // save ra
        addiu   sp, sp, 0x0010              // deallocate stack space

        _end:
        lw      ra, 0x0004(sp)
        addiu   sp, sp, 0x0010
        jr      ra
        nop
    }

    // @ Description
    // Mode-specific setup when entering CSS (in mnBattleLoadMatchInfo())
    scope mode_specific_setup_: {
        OS.patch_start(0x1391CC, 0x8013AF4C)
        jal     mode_specific_setup_
        addiu   s1, s1, 0xBA88              // original line 1
        OS.patch_end()

        addiu   sp, sp, -0x0030             // allocate stack space
        sw      ra, 0x0004(sp)              // save registers

        li      t0, CharacterSelect.showing_time
        sw      r0, 0x0000(t0)              // initialize showing_time to FALSE

        OS.read_word(vs_mode_flag, a0)      // a0 = vs_mode_flag

        li      t0, mode_setup_table
        sll     t1, a0, 0x0002              // t1 = offset to setup routine
        addu    t0, t0, t1                  // t0 = routine address
        lw      t0, 0x0000(t0)              // t0 = routine, or 0
        bnez    t0, _specific_routine       // if specific routine necessary, do it
        or      s0, r0, r0                  // original line 2

        // Normal VS stuff
        li      at, StockMode.stockmode_table // at = stockmode_table address
        li      t1, global_stockmode_table  // t1 = global_stockmode_table address
        lw      t0, 0x0000(t1)              // t0 = global_stockmode_table p1
        sw      t0, 0x0000(at)              // set stockmode_table p1
        lw      t0, 0x0004(t1)              // t0 = global_stockmode_table p2
        sw      t0, 0x0004(at)              // set stockmode_table p2
        lw      t0, 0x0008(t1)              // t0 = global_stockmode_table p3
        sw      t0, 0x0008(at)              // set stockmode_table p3
        lw      t0, 0x000C(t1)              // t0 = global_stockmode_table p4
        sw      t0, 0x000C(at)              // set stockmode_table p4

        li      at, StockMode.stock_count_table // at = stock_count_table address
        OS.read_word(global_stock_count_table, t0) // t0 = global_stock_count_table
        sw      t0, 0x0000(at)              // set stock_count_table

        // only reset previous_stock_count_table if coming from menu
        OS.read_byte(Global.previous_screen, at) // at = current screen
        lli     t0, Global.screen.VS_GAME_MODE_MENU
        bne     at, t0, _end                // if not coming from menu, skip
        nop

        li      at, StockMode.previous_stock_count_table // at = previous_stock_count_table address
        OS.read_word(global_previous_stock_count_table, t0) // t0 = global_previous_stock_count_table
        b       _end
        sw      t0, 0x0000(at)              // set previous_stock_count_table

        _specific_routine:
        jalr    t0                          // call mode-specific routine
        nop

        _end:
        lbu     t2, 0x0010(s2)              // restore t2
        lw      ra, 0x0004(sp)              // restore registers
        jr      ra
        addiu   sp, sp, 0x0030              // deallocate stack space

        mode_setup_table:
        dw 0                                // default
        dw TwelveCharBattle.before_css_setup_ // 12cb
        dw TagTeam.before_css_setup_        // Tag Team
        dw KingOfTheHill.before_css_setup_  // KOTH
        dw Smashketball.before_css_setup_   // Smashketball
        dw TugOfWar.before_css_setup_       // Tug of War
    }

    // @ Description
    // Mode-specific setup when returning from CSS
    scope mode_specific_setup_returning_: {
        OS.patch_start(0x136388, 0x80138108)
        addiu   t7, r0, 0x0009              // original line 1 - VS Mode screen_id
        sb      t7, 0x0000(v0)              // original line 2 - set screen_id
        jal     mode_specific_setup_returning_
        sb      t6, 0x0001(v0)              // original line 4 - set prev screen_id
        OS.patch_end()

        _screen_id_done:
        addiu   sp, sp, -0x0030             // allocate stack space
        sw      ra, 0x0004(sp)              // save registers

        OS.read_word(vs_mode_flag, a0)      // a0 = vs_mode_flag

        li      t0, mode_setup_returning_table
        sll     t1, a0, 0x0002              // t1 = offset to setup routine
        addu    t0, t0, t1                  // t0 = routine address
        lw      t0, 0x0000(t0)              // t0 = routine, or 0
        bnez    t0, _specific_routine       // if specific routine necessary, do it
        nop

        // Normal VS stuff
        li      at, VsRemixMenu.global_teams // at = saved teams address
        OS.read_word(0x8013BDA8, t0)        // t0 = teams
        sw      t0, 0x0000(at)              // restore teams

        li      at, global_stockmode_table  // at = global_stockmode_table address
        li      t1, StockMode.stockmode_table // t1 = stockmode_table address
        lw      t0, 0x0000(t1)              // t0 = stockmode_table p1
        sw      t0, 0x0000(at)              // set global_stockmode_table p1
        lw      t0, 0x0004(t1)              // t0 = stockmode_table p2
        sw      t0, 0x0004(at)              // set global_stockmode_table p2
        lw      t0, 0x0008(t1)              // t0 = stockmode_table p3
        sw      t0, 0x0008(at)              // set global_stockmode_table p3
        lw      t0, 0x000C(t1)              // t0 = stockmode_table p4
        sw      t0, 0x000C(at)              // set global_stockmode_table p4

        li      at, global_stock_count_table // at = global_stock_count_table address
        OS.read_word(StockMode.stock_count_table, t0) // t0 = stock_count_table address
        sw      t0, 0x0000(at)              // set global_stock_count_table

        li      at, global_previous_stock_count_table // at = global_previous_stock_count_table address
        OS.read_word(StockMode.previous_stock_count_table, t0) // t0 = previous_stock_count_table
        b       _end
        sw      t0, 0x0000(at)              // set global_previous_stock_count_table

        _specific_routine:
        jalr    t0                          // call mode-specific routine
        nop

        _end:
        li      at, 0x8013BDAC              // at = game_mode address
        OS.read_word(global_game_mode, t0)  // t0 = saved game_mode
        sw      t0, 0x0000(at)              // restore game mode

        li      at, Global.vs.stage_select  // at = stage_select
        OS.read_word(global_stage_select, t0) // t0 = saved stage_select
        sb      t0, 0x0000(at)              // restore stage_select

        _return:
        jal     0x8013A664                  // original line 3 - mnBattleSaveMatchInfo()
        nop

        li      at, Global.vs.teams         // at = teams address
        OS.read_word(VsRemixMenu.global_teams, t0) // t0 = saved teams
        sb      t0, 0x0000(at)              // restore teams

        lw      ra, 0x0004(sp)              // restore registers
        jr      ra
        addiu   sp, sp, 0x0030              // deallocate stack space

        mode_setup_returning_table:
        dw 0                                // default
        dw TwelveCharBattle.leave_css_setup_ // 12cb
        dw TagTeam.leave_css_setup_         // Tag Team
        dw KingOfTheHill.leave_css_setup_   // KOTH
        dw Smashketball.leave_css_setup_    // Smashketball
        dw TugOfWar.leave_css_setup_        // Tug of War
    }

    // @ Description
    // Mode-specific setup when starting match
    scope mode_specific_setup_start_: {
        OS.patch_start(0x138CC0, 0x8013AA40)
        jal     mode_specific_setup_start_
        nop
        OS.patch_end()

        addiu   sp, sp, -0x0030             // allocate stack space
        sw      ra, 0x0004(sp)              // save registers

        OS.read_word(vs_mode_flag, a0)      // a0 = vs_mode_flag

        li      t0, mode_setup_start_table
        sll     t1, a0, 0x0002              // t1 = offset to setup routine
        addu    t0, t0, t1                  // t0 = routine address
        lw      t0, 0x0000(t0)              // t0 = routine, or 0
        bnez    t0, _specific_routine       // if routine necessary, do specific routine
        nop

        // Normal VS stuff
        li      at, global_stockmode_table  // at = global_stockmode_table address
        li      t1, StockMode.stockmode_table // t1 = stockmode_table address
        lw      t0, 0x0000(t1)              // t0 = stockmode_table p1
        sw      t0, 0x0000(at)              // set global_stockmode_table p1
        lw      t0, 0x0004(t1)              // t0 = stockmode_table p2
        sw      t0, 0x0004(at)              // set global_stockmode_table p2
        lw      t0, 0x0008(t1)              // t0 = stockmode_table p3
        sw      t0, 0x0008(at)              // set global_stockmode_table p3
        lw      t0, 0x000C(t1)              // t0 = stockmode_table p4
        sw      t0, 0x000C(at)              // set global_stockmode_table p4

        li      at, 0x8013BDAC              // at = game_mode address
        OS.read_word(global_game_mode, t0)  // t0 = saved game_mode
        b       _end
        sw      t0, 0x0000(at)              // restore game mode

        _specific_routine:
        jalr    t0                          // call mode-specific routine
        nop

        _end:
        jal K76TagPortState.tag_reset_closed_port_state_
        nop                                 // original line 2
        lw      ra, 0x0004(sp)              // restore registers
        jr      ra
        addiu   sp, sp, 0x0030              // deallocate stack space

        mode_setup_start_table:
        dw 0                                // default
        dw TwelveCharBattle.start_match_setup_ // 12cb
        dw TagTeam.start_match_setup_       // Tag Team
        dw KingOfTheHill.start_match_setup_ // KOTH
        dw Smashketball.start_match_setup_  // Smashketball
        dw TugOfWar.start_match_setup_      // Tug of War
    }

    // @ Description
    // Allows us to control start conditions
    // Compatibility labels and native engine hooks for the single K76 VS implementation.
    constant control_match_start_(K76VsMode.control_match_start_)
    scope control_match_start_ {
        constant _smashketball(K76VsMode.control_match_start_ + 0x28)
    }
    scope control_match_start_ {
        constant _squad_strike(K76VsMode.control_match_start_ + 0x38)
    }
    scope control_match_start_ {
        constant _end(K76VsMode.control_match_start_ + 0x40)
    }
    constant check_match_end_(K76VsMode.check_match_end_)
    scope check_match_end_ {
        constant _normal(K76VsMode.versus_match_end_native_path)
    }
    scope check_match_end_ {
        constant _koth(K76VsMode.versus_match_end_koth_path)
    }
    scope check_match_end_ {
        constant _smashketball(K76VsMode.versus_match_end_smashketball_path)
    }
    constant page_2_no_arrows_(K76VsMode.page_two_navigation_)
    scope page_2_no_arrows_ {
        constant _up_check(K76VsMode.page_two_navigation_)
    }
    scope page_2_no_arrows_ {
        constant _down_check(K76VsMode.page_two_navigation_ + 0x18)
    }
    scope page_2_no_arrows_ {
        constant _lr_check(K76VsMode.page_two_navigation_ + 0x30)
    }
    scope page_2_no_arrows_ {
        constant _normal(K76VsMode.versus_page_navigation_native_return)
    }
    constant set_cursor_index_(K76VsMode.menu_cursor_and_mode_guards_)
    scope set_cursor_index_ {
        constant _check_page(K76VsMode.versus_cursor_check_menu_page)
    }
    scope set_cursor_index_ {
        constant _custom(K76VsMode.versus_cursor_set_custom_row)
    }
    scope set_cursor_index_ {
        constant _finish(K76VsMode.versus_cursor_set_custom_row + 0x4)
    }
    constant disable_mode_toggle_(K76VsMode.versus_cursor_check_secondary_page + 0xC)
    scope disable_mode_toggle_ {
        constant _normal(K76VsMode.versus_cursor_check_secondary_page + 0x20)
    }
    scope disable_mode_toggle_ {
        constant _end(K76VsMode.versus_cursor_set_native_row)
    }
    constant update_announcer_on_toggle_(K76VsMode.results_layout_and_mode_rows_)
    constant add_row_to_results_(K76VsMode.results_layout_and_mode_rows_)
    scope add_row_to_results_ {
        constant _delay_place(K76VsMode.results_layout_and_mode_rows_)
    }
    scope add_row_to_results_ {
        constant _do_delay_place(K76VsMode.versus_results_check_delay_place)
    }
    scope add_row_to_results_ {
        constant _normal(K76VsMode.versus_results_native_place_check)
    }
    scope add_row_to_results_ {
        constant _j_8013634C(K76VsMode.versus_results_resume_place_layout)
    }
    scope add_row_to_results_ {
        constant _move_place(K76VsMode.versus_results_resume_place_layout + 0x8)
    }
    scope add_row_to_results_ {
        constant _draw_alt_texture(K76VsMode.versus_results_draw_place_texture + 0x10)
    }
    scope add_row_to_results_ {
        constant _check_smashketball_alt_texture(K76VsMode.versus_results_check_alt_texture)
    }
    scope add_row_to_results_ {
        constant _end_draw_alt_texture(K76VsMode.versus_results_return_alt_texture)
    }
    scope add_row_to_results_ {
        constant _draw_times(K76VsMode.versus_results_return_alt_texture + 0x8)
    }
    scope add_row_to_results_ {
        constant _loop(K76VsMode.versus_results_iterate_time_rows)
    }
    scope add_row_to_results_ {
        constant _next(K76VsMode.versus_results_advance_time_row)
    }
    scope add_row_to_results_ {
        constant _end_draw_times(K76VsMode.versus_results_finish_time_rows)
    }
    scope add_row_to_results_ {
        constant _draw_goals(K76VsMode.versus_results_finish_time_rows + 0x8)
    }
    scope add_row_to_results_ {
        constant _end_draw_goals(K76VsMode.versus_results_finish_time_rows + 0x38)
    }
    scope add_row_to_results_ {
        constant _show_seconds_tens_digit_(K76VsMode.versus_results_finish_time_rows + 0x40)
    }
    scope add_row_to_results_ {
        constant _normal_check(K76VsMode.versus_results_advance_active_slot + 0x10)
    }
    scope add_row_to_results_ {
        constant _j_80134C18(K76VsMode.versus_results_advance_active_slot + 0x20)
    }
    scope add_row_to_results_ {
        constant _change_teams_routine(K76VsMode.versus_results_advance_active_slot + 0x28)
    }
    scope add_row_to_results_ {
        constant _set_routine(K76VsMode.versus_results_resume_native_routine)
    }
    scope add_row_to_results_ {
        constant _end_change_teams_routine(K76VsMode.versus_results_resume_native_routine + 0x4)
    }
    scope add_row_to_results_ {
        constant _no_contest_new_row(K76VsMode.results_seconds_adapter_ + 0x4)
    }
    scope add_row_to_results_ {
        constant _do_add_no_contest_new_row(K76VsMode.results_seconds_adapter_ + 0x24)
    }
    scope add_row_to_results_ {
        constant _end_no_contest_new_row(K76VsMode.results_teams_adapter_ + 0xC)
    }
    scope add_row_to_results_ {
        constant new_row(K76VsMode.results_teams_adapter_ + 0x14)
    }
    scope control_match_start_ {
        OS.patch_start(0x1388D4, 0x8013A654)
        j       control_match_start_
        addiu   sp, sp, 0x0020              // original line 1
        _return:
        OS.patch_end()
    }
    scope check_match_end_ {
        OS.patch_start(0x8E980, 0x80113180)
        j       check_match_end_
        lbu     t2, 0x0006(a0)              // original line 1 - t2 = Global.vs.time
        _return:
        OS.patch_end()
    }
    scope page_2_no_arrows_ {
        OS.patch_start(0x124874, 0x80133EC4)
        addiu   t2, r0, 0x0001              // original line 3
        lui     at, 0x8013                  // original line 4
        sw      t2, 0x4978(at)              // original line 5
        jal     page_2_no_arrows_._up_check
        lui     v0, 0x8013                  // original line 1
        OS.patch_end()
    }
    scope page_2_no_arrows_ {
        OS.patch_start(0x1249E8, 0x80134038)
        addiu   t9, r0, 0x0002              // original line 3
        lui     at, 0x8013                  // original line 4
        sw      t9, 0x4978(at)              // original line 5
        jal     page_2_no_arrows_._down_check
        lui     v0, 0x8013                  // original line 1
        OS.patch_end()
    }
    scope page_2_no_arrows_ {
        OS.patch_start(0x124A44, 0x80134094)
        jal     page_2_no_arrows_._lr_check
        lui     v0, 0x8013                  // original line 1
        OS.patch_end()
    }
    scope set_cursor_index_ {
        OS.patch_start(0x124064, 0x801336B4)
        j       set_cursor_index_
        lui     v1, 0x800A                      // original line 2
        _return:
        OS.patch_end()
    }
    scope change_time_options {
        constant ARRAY_LENGTH(13)
        OS.patch_start(0x139BBC, 0x8013B93C)
        dw 1, 2, 3, 5, 8, 10, 12, 15, 20, 30, 60, 99, 0x64
        OS.patch_end()
    }
    scope change_time_options {
        scope get_next_value {
            OS.patch_start(0x138D80, 0x8013AB00)
            // a0 = current value
            // t7 = default array
            lli     t8, mode.KOTH
            OS.read_word(CharacterSelect.showing_time, t9) // t9 = showing_time flag
            bnez    t9, _continue               // if in Time mode, keep using default array
            nop

            OS.read_word(VsRemixMenu.vs_mode_flag, t9) // t9 = vs_mode_flag
            beq     t9, t8, _koth               // if KOTH, use KOTH array
            lli     t8, mode.SMASHKETBALL
            beq     t9, t8, _smashketball       // if SMASHKETBALL, use SMASHKETBALL array
            nop
            b       _continue                   // Otherwise, keep using default array
            nop

            _koth:
            li      t7, KingOfTheHill.time_value_array // t7 = KOTH time values
            b       _continue
            nop

            _smashketball:
            li      t7, Smashketball.score_value_array // t7 = SMASHKETBALL values

            _continue:
            or      v1, t7, r0                  // v1 = array
            lli     t0, 0                       // t0 = loop index
            _loop:
            lw      v0, 0x0000(v1)              // v0 = next value, maybe
            sltu    at, a0, v0                  // at = 1 if current value is less than this value
            bnez    at, _return                 // if current value is less, take this as next value
            addiu   t0, t0, 0x0001              // t0 = loop index + 1
            sltiu   at, t0, ARRAY_LENGTH        // at = 1 if more looping to do
            bnez    at, _loop                   // loop if more to do
            addiu   v1, v1, 0x0004              // v1 = next element address

            // if here, then it was the last one so set to first one
            lw      v0, 0x0000(t7)              // v0 = next value

            _return:
            jr      ra
            nop
            OS.patch_end()
        }
    }
    scope change_time_options {
        scope get_prev_value {
            OS.patch_start(0x138E5C, 0x8013ABDC)
            // a0 = current value
            li      t7, 0x8013B93C              // t7 = default array
            lli     t8, mode.KOTH
            OS.read_word(CharacterSelect.showing_time, t9) // t9 = showing_time flag
            bnez    t9, _continue               // if in Time mode, keep using default array
            nop

            OS.read_word(VsRemixMenu.vs_mode_flag, t9) // t9 = vs_mode_flag
            beq     t9, t8, _koth               // if KOTH, use KOTH array
            lli     t8, mode.SMASHKETBALL
            beq     t9, t8, _smashketball       // if SMASHKETBALL, use SMASHKETBALL array
            nop
            b       _continue                   // Otherwise, keep using default array
            nop

            _koth:
            li      t7, KingOfTheHill.time_value_array // t7 = KOTH time values
            b       _continue
            nop

            _smashketball:
            li      t7, Smashketball.score_value_array // t7 = SMASHKETBALL values

            _continue:
            addiu   v1, t7, (ARRAY_LENGTH - 1) * 4 // v1 = last element address
            or      t7, v1, r0                  // t7 = last element address
            lli     t0, ARRAY_LENGTH - 1        // t0 = index
            _loop:
            lw      v0, 0x0000(v1)              // v0 = prev value, maybe
            sltu    at, v0, a0                  // at = 1 if this value is less than current value
            bnez    at, _return                 // if current value is less, take this as next value
            addiu   t0, t0, -0x0001             // t0 = index - 1
            bgez    t0, _loop                   // loop if not past first element
            addiu   v1, v1, -0x0004             // v1 = prev element address

            // if here, then it was the first one so set to last one
            lw      v0, 0x0000(t7)              // v0 = last value

            _return:
            jr      ra
            nop
            OS.patch_end()
        }
    }
    scope disable_mode_toggle_ {
        OS.patch_start(0x1334F0, 0x80135270)
        j K76VsMode.disable_mode_toggle_resume_
        nop
        _return:
        OS.patch_end()
    }
    scope update_announcer_on_toggle_ {
        OS.patch_start(0x13363C, 0x801353BC)
        OS.read_word(VsRemixMenu.vs_mode_flag, t0) // t0 = vs_mode_flag
        bnez    t0, _skip_announcer         // if Tag Team, KOTH, Smashketball or Tug of War, skip announcer call
        lli     a0, FGM.announcer.css.FREE_FOR_ALL
        bnezl   t6, pc() + 8                // if teams, use teams call
        lli     a0, FGM.announcer.css.TEAM_BATTLE
        jal     0x800269C0                  // original line 3
        nop
        _skip_announcer:
        OS.patch_end()
    }
    scope add_row_to_results_ {
        OS.patch_start(0x1554D8, 0x80136338)
        j       add_row_to_results_._delay_place
        lw      ra, 0x0014(sp)              // original line 2
        _return_delay_place:
        OS.patch_end()
    }
    scope add_row_to_results_ {
        OS.patch_start(0x1554E0, 0x80136340)
        j       add_row_to_results_._move_place
        addiu   a0, r0, 0x007C              // original line 2 - a0 = y
        _return_move_place:
        OS.patch_end()
    }
    scope add_row_to_results_ {
        OS.patch_start(0x154878, 0x801356D8)
        jal     add_row_to_results_._draw_alt_texture
        sdc1    f20, 0x0038(sp)             // original line 2
        OS.patch_end()
    }
    scope add_row_to_results_ {
        OS.patch_start(0x154930, 0x80135790)
        jal     add_row_to_results_._draw_times
        sb      a0, 0x002A(t5)              // original line 1
        OS.patch_end()
    }
    scope add_row_to_results_ {
        OS.patch_start(0x15481C, 0x8013567C)
        j       add_row_to_results_._draw_goals
        lli     t1, VsRemixMenu.mode.SMASHKETBALL
        _return_draw_goals:
        OS.patch_end()
    }
    scope add_row_to_results_ {
        OS.patch_start(0x153D80, 0x80134BE0)
        jal K76VsMode.results_seconds_adapter_
        lw      t3, 0x0028(sp)
        OS.patch_end()
    }
    scope add_row_to_results_ {
        OS.patch_start(0x1558AC, 0x8013670C)
        jal K76VsMode.results_teams_adapter_
        lui     t1, 0x8014                  // original line 1
        OS.patch_end()
    }
    scope add_row_to_results_ {
        OS.patch_start(0x1556E0, 0x80136540)
        addiu   sp, sp, -0x0018             // original line 3
        sw      ra, 0x0014(sp)              // original line 5
        lui     v0, 0x8014                  // original line 1
        j K76VsMode.results_no_contest_adapter_
        lw      v0, 0x9B78(v0)              // original line 4
        _return_no_contest_new_row:
        OS.patch_end()
    }
}

// The verified resident implementation follows the native setup table directly.
// Exact K76 instruction-level source recovery. Temporary layout anchors.
// Named entry points and documented state references are recovered from actual K76 callers.
// Branch labels describe the observed control flow; native field meanings may still need review.
// Fixed expansion-memory owners and duplicated native emissions still need reconciliation.
scope K76VsMode {
    constant NATIVE_MATCH_PORTS(0x800A4D28)
    constant NATIVE_HUD_RECORD(0x80131748)

    include "SinglePlayer/MasterHandVersusLifecycle.asm"

    // Dispatch mode-specific end-of-match callbacks.
    check_match_end_:
        lui at, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw at, VsRemixMenu.vs_mode_flag & 0xFFFF(at)
        ori t3, r0, 0x3
        beq at, t3, versus_match_end_koth_path
        ori t3, r0, 0x4
        beq at, t3, versus_match_end_smashketball_path
        nop
    versus_match_end_native_path:
        lbu t2, 0x6(a0)
        j VsRemixMenu.check_match_end_._return
        addiu at, r0, 0x64
    versus_match_end_koth_path:
        jal KingOfTheHill.check_match_end_
        nop
        b versus_match_end_native_path
        nop
    versus_match_end_smashketball_path:
        jal Smashketball.check_match_end_
        nop
        b versus_match_end_native_path
        nop
    if pc() - check_match_end_ != 0x48 {
        error "check_match_end_ recovered size changed"
    }

    // Original second-page menu direction handling.
    page_two_navigation_:
        lui t2, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.page_flag & 0xFFFF(t2)
        beqz t2, versus_page_navigation_native_return
        nop
        j Global.native_entry.versus.page_navigation_skip
        nop
        lui t2, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.page_flag & 0xFFFF(t2)
        beqz t2, versus_page_navigation_native_return
        nop
        j Global.native_entry.versus.page_navigation_skip_lr
        lw ra, 0x14(sp)
        lui t2, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.page_flag & 0xFFFF(t2)
        beqz t2, versus_page_navigation_native_return
        nop
        j Global.native_entry.versus.page_navigation_skip_lr
        lw ra, 0x14(sp)
    versus_page_navigation_native_return:
        jr ra
        lw v0, 0x4948(v0)
    if pc() - page_two_navigation_ != 0x50 {
        error "page_two_navigation_ recovered size changed"
    }

    // Original cursor and mode-toggle callbacks with native fallback.
    menu_cursor_and_mode_guards_:
        lui t0, (CharacterSelect.id_table_pointer >> 16)
        ori t0, t0, (CharacterSelect.id_table_pointer & 0xFFFF)
        lui t1, (CharacterSelect.id_table >> 16)
        ori t1, t1, (CharacterSelect.id_table & 0xFFFF)
        sw t1, 0x0(t0)
        lui t0, (CharacterSelect.portrait_id_table_pointer >> 16)
        ori t0, t0, (CharacterSelect.portrait_id_table_pointer & 0xFFFF)
        lui t1, (CharacterSelect.portrait_id_table >> 16)
        ori t1, t1, (CharacterSelect.portrait_id_table & 0xFFFF)
        sw t1, 0x0(t0)
        lui t0, (CharacterSelect.portrait_offset_table_pointer >> 16)
        ori t0, t0, (CharacterSelect.portrait_offset_table_pointer & 0xFFFF)
        lui t1, (CharacterSelect.portrait_offset_table >> 16)
        ori t1, t1, (CharacterSelect.portrait_offset_table & 0xFFFF)
        sw t1, 0x0(t0)
        lui t0, (CharacterSelect.portrait_x_position_pointer >> 16)
        ori t0, t0, (CharacterSelect.portrait_x_position_pointer & 0xFFFF)
        lui t1, (CharacterSelect.portrait_x_position >> 16)
        ori t1, t1, (CharacterSelect.portrait_x_position & 0xFFFF)
        sw t1, 0x0(t0)
        ori at, r0, 0x9
        beq t6, at, versus_cursor_check_menu_page
        nop
        lui at, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw at, VsRemixMenu.vs_mode_flag & 0xFFFF(at)
        bnez at, versus_cursor_check_secondary_page
        nop
        j VsRemixMenu.set_cursor_index_._return
        addiu at, r0, 0xa
    versus_cursor_check_menu_page:
        lui at, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw at, VsRemixMenu.page_flag & 0xFFFF(at)
        beqz at, versus_cursor_set_custom_row
        or t7, r0, r0
        b versus_cursor_store_row
        nop
    versus_cursor_set_custom_row:
        b versus_cursor_store_row
        ori t7, r0, 0x4
    versus_cursor_check_secondary_page:
        lui t0, ((VsRemixMenu.page_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.page_flag & 0xFFFF(t0)
        ori t1, r0, 0x2
        bne t0, t1, versus_cursor_set_native_row
        nop
        lui t2, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.tag_tug_flag & 0xFFFF(t2)
        sltu t7, r0, t2
        b versus_cursor_store_row
        nop
    versus_cursor_set_native_row:
        addiu t7, at, -0x1
    versus_cursor_store_row:
        lui at, 0x8013
        sw t7, 0x4948(at)
        j Global.native_entry.versus.cursor_row_store_resume
        addiu v1, v1, 0x4d08
    disable_mode_toggle_resume_:
        j K76NativeHudCamera.br_mode_dispatch_gate_
        nop
        versus_disable_toggle_check_value:
        ori v0, r0, 0x1
        beq at, v0, versus_disable_toggle_return_zero
        lui at, 0x41a0
        j VsRemixMenu.disable_mode_toggle_._return
        lw v0, 0x74(a0)
    versus_disable_toggle_return_zero:
        jr ra
        or v0, r0, r0
    if pc() - disable_mode_toggle_resume_ != 0x24 {
        error "menu_cursor_and_mode_guards_ recovered size changed"
    }

    // Original mode-dependent results layout, extra rows, time and goals display, and continuation hooks.
    results_layout_and_mode_rows_:
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x3
        beq t0, t1, versus_results_check_delay_place
        ori t1, r0, 0x4
        bne t0, t1, versus_results_native_place_check
        nop
    versus_results_check_delay_place:
        bne v0, at, versus_results_native_place_check
        addiu at, at, 0x14
        lui t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) >> 16)
        ori t0, t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) & 0xFFFF)
        ori t1, r0, 0x1
        sw t1, 0x0(t0)
        jal Global.native_entry.results.create_ko_row
        ori a0, r0, 0x7c
        lui t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) >> 16)
        ori t0, t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) & 0xFFFF)
        sw r0, 0x0(t0)
    versus_results_native_place_check:
        bne v0, at, versus_results_resume_place_layout
        nop
        j VsRemixMenu.add_row_to_results_._return_delay_place
        nop
    versus_results_resume_place_layout:
        j Global.native_entry.results.place_layout_resume
        nop
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x3
        beql t0, t1, versus_results_check_smashketball_mode
        addiu a0, a0, 0x10
    versus_results_check_smashketball_mode:
        ori t1, r0, 0x4
        beql t0, t1, versus_results_draw_place_texture
        addiu a0, a0, 0x10
    versus_results_draw_place_texture:
        jal Global.native_entry.results.draw_place_line
        nop
        j VsRemixMenu.add_row_to_results_._return_move_place
        nop
        lui a0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw a0, VsRemixMenu.vs_mode_flag & 0xFFFF(a0)
        ori t1, r0, 0x3
        bne a0, t1, versus_results_check_alt_texture
        lui t1, (((K76VsMode.versus_results_resume_native_no_contest + 8) + 0x8000) >> 16)
        lw t1, K76VsMode.versus_results_resume_native_no_contest + 8 & 0xFFFF(t1)
        bnezl t1, versus_results_return_alt_texture
        ori t0, r0, 0xe648
    versus_results_check_alt_texture:
        ori t1, r0, 0x4
        bne a0, t1, versus_results_return_alt_texture
        lui t1, (((K76VsMode.versus_results_resume_native_no_contest + 8) + 0x8000) >> 16)
        lw t1, K76VsMode.versus_results_resume_native_no_contest + 8 & 0xFFFF(t1)
        bnezl t1, versus_results_return_alt_texture
        ori t0, r0, 0xe9e0
    versus_results_return_alt_texture:
        jr ra
        addu t1, t9, t0
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x3
        bne t0, t1, versus_results_finish_time_rows
        lui t1, (((K76VsMode.versus_results_resume_native_no_contest + 8) + 0x8000) >> 16)
        lw t1, K76VsMode.versus_results_resume_native_no_contest + 8 & 0xFFFF(t1)
        beqz t1, versus_results_finish_time_rows
        ori t0, r0, 0x0
    versus_results_iterate_time_rows:
        sw t6, 0x30(sp)
        lw t6, -0x6430(t6)
        beqz t6, versus_results_advance_time_row
        sw t0, 0x34(sp)
        jal Global.native_entry.results.get_column_x
        lw a0, 0x34(sp)
        mov.s f20, f0
        lui t0, (KingOfTheHill.scores >> 16)
        ori t0, t0, (KingOfTheHill.scores & 0xFFFF)
        lw a0, 0x34(sp)
        sll t1, a0, 0x2
        addu t0, t0, t1
        lw t0, 0x0(t0)
        ori t1, r0, 0x3c
        divu t0, t1
        mflo s0
        jal Global.native_entry.results.get_number_color_index
        lw a0, 0x34(sp)
        sw v0, 0x10(sp)
        lui t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) >> 16)
        ori t0, t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) & 0xFFFF)
        ori t1, r0, 0x1
        sw t1, 0x0(t0)
        lw a0, 0x5c(sp)
        mfc1 a1, f20
        lw a2, 0x4c(sp)
        ori t1, r0, 0x3c
        divu s0, t1
        jal Global.native_entry.results.draw_number
        mfhi a3
        lui t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) >> 16)
        ori t0, t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) & 0xFFFF)
        sw r0, 0x0(t0)
        lw a0, 0x5c(sp)
        lui a1, 0x41a0
        mtc1 a1, f0
        sub.s f20, f20, f0
        mfc1 a1, f20
        lw a2, 0x4c(sp)
        ori t1, r0, 0x3c
        divu s0, t1
        jal Global.native_entry.results.draw_number
        mflo a3
        lui t9, 0x8014
        lw t9, -0x5fa4(t9)
        addiu a1, t9, 0x8d8
        jal Render.TEXTURE_INIT_
        lw a0, 0x5c(sp)
        lui a1, 0x41f8
        mtc1 a1, f0
        add.s f20, f20, f0
        mfc1 a1, f20
        sw a1, 0x58(v0)
        lw t0, 0x4c(sp)
        sw t0, 0x5c(v0)
        ori t0, r0, 0x201
        sh t0, 0x24(v0)
        or a0, v0, r0
        jal Global.native_entry.results.set_number_color
        lw a1, 0x10(sp)
    versus_results_advance_time_row:
        lw t6, 0x30(sp)
        lw t0, 0x34(sp)
        addiu t0, t0, 0x1
        sltiu at, t0, 0x4
        bnez at, versus_results_iterate_time_rows
        addiu t6, t6, 0x4
        j Global.native_entry.results.time_row_iteration_exit
        nop
    versus_results_finish_time_rows:
        jr ra
        lw t6, -0x6430(t6)
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        beq t0, t1, versus_results_check_mode_delay
        lw v1, -0x6480(v1)
        lui t0, ((SinglePlayerModes.mh_pending_elimination_port + 1) >> 16)
        ori t0, t0, ((SinglePlayerModes.mh_pending_elimination_port + 1) & 0xFFFF)
        lbu t0, 0x0(t0)
        beqz t0, versus_results_resume_native_routine
        nop
        addiu t0, t0, -0x1
        sll t0, t0, 0x2
        beq t6, t0, versus_results_resume_native_routine
        nop
        lui t1, 0x8013
        ori t1, t1, 0x9bd0
        ori t2, r0, 0x0
        ori t3, r0, 0x4
    versus_results_scan_active_slots:
        lw t4, 0x0(t1)
        beqz t4, versus_results_advance_active_slot
        nop
        addiu t2, t2, 0x1
    versus_results_advance_active_slot:
        addiu t1, t1, 0x4
        addiu t3, t3, -0x1
        bnez t3, versus_results_scan_active_slots
        nop
        ori t1, r0, 0x2
        bne t2, t1, versus_results_resume_native_routine
        nop
        lui v1, ((Global.vs.stocks + 0x8000) >> 16)
        lb v1, Global.vs.stocks & 0xFFFF(v1)
        addiu v1, v1, 0x1
        b versus_results_resume_native_routine
        nop
    versus_results_check_mode_delay:
        lui t1, (((K76VsMode.versus_results_resume_native_no_contest + 8) + 0x8000) >> 16)
        lw t1, K76VsMode.versus_results_resume_native_no_contest + 8 & 0xFFFF(t1)
        beqz t1, versus_results_resume_native_routine
        nop
        lui v1, (Smashketball.scores >> 16)
        ori v1, v1, (Smashketball.scores & 0xFFFF)
        addu v1, v1, t6
        lw v1, 0x0(v1)
    versus_results_resume_native_routine:
        j VsRemixMenu.add_row_to_results_._return_draw_goals
        slti at, v1, 0x3e8
    results_seconds_adapter_:
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x3
        bne t0, t1, versus_results_check_seconds_mode
        nop
        lui t0, (((K76VsMode.versus_results_resume_native_no_contest + 8) + 0x8000) >> 16)
        lw t0, K76VsMode.versus_results_resume_native_no_contest + 8 & 0xFFFF(t0)
        beqz t0, versus_results_check_seconds_mode
        nop
        jr ra
        nop
    versus_results_check_seconds_mode:
        beqz t3, versus_results_seconds_native_path
        lui at, 0x4180
        jr ra
        nop
    versus_results_seconds_native_path:
        j Global.native_entry.results.seconds_mode_native_resume
        nop
    results_teams_adapter_:
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t2, r0, 0x3
        beq t0, t2, versus_results_store_team_mode
        lw t2, -0x691c(t1)
        ori t2, r0, 0x4
        beq t0, t2, versus_results_store_team_mode
        lw t2, -0x691c(t1)
        b versus_results_teams_return
        nop
    versus_results_store_team_mode:
        sw t2, -0x6914(t1)
    versus_results_teams_return:
        jr ra
        addiu t1, t1, -0x691c
    results_no_contest_adapter_:
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x3
        beq t0, t1, versus_results_check_no_contest_mode
        ori at, r0, 0x64
        ori t1, r0, 0x4
        bne t0, t1, versus_results_resume_native_no_contest
        ori at, r0, 0x64
    versus_results_check_no_contest_mode:
        bne v0, at, versus_results_resume_native_no_contest
        nop
        lui t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) >> 16)
        ori t0, t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) & 0xFFFF)
        ori t1, r0, 0x1
        sw t1, 0x0(t0)
        jal Global.native_entry.results.create_ko_row
        ori a0, r0, 0x60
        lui t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) >> 16)
        ori t0, t0, ((K76VsMode.versus_results_resume_native_no_contest + 8) & 0xFFFF)
        sw r0, 0x0(t0)
    versus_results_resume_native_no_contest:
        j VsRemixMenu.add_row_to_results_._return_no_contest_new_row
        addiu at, r0, 0x1e
    if pc() - results_no_contest_adapter_ != 0x54 {
        error "results_layout_and_mode_rows_ recovered size changed"
    }
}

dw 0 // original inter-module zero word

} // __VS_REMIX_MENU__
