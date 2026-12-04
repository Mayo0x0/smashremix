// TugOfWar.asm
if !{defined __TUG_OF_WAR__} {
define __TUG_OF_WAR__()
print "included TugOfWar.asm\n"

// @ Description
// This file implements Tug of War mode in VS

scope TugOfWar {

    // @ Description
    // The stocks setting as set on CSS
    stocks:
    dw 3

    // @ Description
    // The teams setting as set on CSS
    teams:
    dw OS.FALSE

    // @ Description
    // The stockmode_table for Tug of War
    stockmode_table:
    dw 0, 0, 0, 0

    // @ Description
    // The stock_count_table values for Tug of War
    stock_count_table:
    db -1, -1, -1, -1

    // @ Description
    // The previous_stock_count_table values for Tug of War
    previous_stock_count_table:
    db -1, -1, -1, -1

    // @ Description
    // The last port_id to hit the given port on current stock, in order, or -1 if not hit
    // p1, p2, p3, p4
    last_hit_by_port:
    db -1, -1, -1, -1

    // @ Description
    // The player's team per port
    // p1, p2, p3, p4
    team_by_port:
    db -1, -1, -1, -1

    // @ Description
    // Boolean indicating if this is a 1v1
    is_1v1:
    dw OS.FALSE

    // @ Description
    // Runs when entering the CSS
    scope before_css_setup_: {
        addiu   sp, sp, -0x0010             // allocate stack space
        sw      ra, 0x0004(sp)              // save registers

        li      at, Global.vs.game_mode     // at = game_mode address
        lli     t0, 0x0003                  // t0 = TIMED STOCK
        sb      t0, 0x0000(at)              // set game mode to TIMED STOCK
        li      at, 0x8013BDAC              // at = game_mode address
        sw      t0, 0x0000(at)              // set game mode to TIMED STOCK

        li      at, Global.vs.stocks        // at = stocks address
        OS.read_word(stocks, t0)            // t0 = Tug of War stocks
        sb      t0, 0x0000(at)              // set stocks
        li      at, 0x8013BD80              // at = stocks address
        sw      t0, 0x0000(at)              // set stocks

        li      at, Global.vs.teams         // at = teams address
        OS.read_word(teams, t0)             // t0 = Tug of War teams
        sb      t0, 0x0000(at)              // set teams
        li      at, 0x8013BDA8              // at = teams address
        sw      t0, 0x0000(at)              // set teams

        li      at, 0x8013B7C8              // at = title offsets (first is ffa, second is teams)
        lli     t9, 0x30F0                  // t9 = offset to "Tug of War" image
        sw      t9, 0x0000(at)              // set ffa offset
        sw      t9, 0x0004(at)              // set teams offset

        li      at, StockMode.stockmode_table // at = stockmode_table address
        li      t1, stockmode_table         // t1 = Tug of War stockmode_table address
        lw      t0, 0x0000(t1)              // t0 = Tug of War stockmode_table p1
        sw      t0, 0x0000(at)              // set stockmode_table p1
        lw      t0, 0x0004(t1)              // t0 = Tug of War stockmode_table p2
        sw      t0, 0x0004(at)              // set stockmode_table p2
        lw      t0, 0x0008(t1)              // t0 = Tug of War stockmode_table p3
        sw      t0, 0x0008(at)              // set stockmode_table p3
        lw      t0, 0x000C(t1)              // t0 = Tug of War stockmode_table p4
        sw      t0, 0x000C(at)              // set stockmode_table p4

        li      at, StockMode.stock_count_table // at = stock_count_table address
        OS.read_word(stock_count_table, t0) // t0 = Tug of War stock_count_table
        sw      t0, 0x0000(at)              // set stock_count_table

        // only reset previous_stock_count_table if coming from menu
        OS.read_byte(Global.previous_screen, at) // at = current screen
        lli     t0, Global.screen.VS_GAME_MODE_MENU
        bne     at, t0, _end                // if not coming from menu, skip
        nop

        li      at, StockMode.previous_stock_count_table // at = previous_stock_count_table address
        OS.read_word(previous_stock_count_table, t0) // t0 = Tug of War previous_stock_count_table
        sw      t0, 0x0000(at)              // set previous_stock_count_table

        _end:
        lw      ra, 0x0004(sp)              // restore registers
        jr      ra
        addiu   sp, sp, 0x0010              // deallocate stack space
    }

    // @ Description
    // Runs before leaving the CSS and going back to VS Mode menu
    scope leave_css_setup_: {
        addiu   sp, sp, -0x0010             // allocate stack space
        sw      ra, 0x0004(sp)              // save registers

        li      at, 0x8013BD80              // at = stocks address
        lw      t0, 0x0000(at)              // t0 = stocks in css stocks picker
        li      t1, stocks
        sw      t0, 0x0000(t1)              // save Tug of War stocks

        li      at, 0x8013BDA8              // at = teams address
        lw      t0, 0x0000(at)              // t0 = teams in css
        li      t1, teams
        sw      t0, 0x0000(t1)              // save Tug of War teams

        li      at, StockMode.stockmode_table // at = stockmode_table address
        li      t1, stockmode_table         // t1 = Tug of War stockmode_table address
        lw      t0, 0x0000(at)              // t0 = Tug of War stockmode_table p1
        sw      t0, 0x0000(t1)              // save stockmode_table p1
        lw      t0, 0x0004(at)              // t0 = Tug of War stockmode_table p2
        sw      t0, 0x0004(t1)              // save stockmode_table p2
        lw      t0, 0x0008(at)              // t0 = Tug of War stockmode_table p3
        sw      t0, 0x0008(t1)              // save stockmode_table p3
        lw      t0, 0x000C(at)              // t0 = Tug of War stockmode_table p4
        sw      t0, 0x000C(t1)              // save stockmode_table p4

        OS.read_word(StockMode.stock_count_table, t0) // t0 = stock_count_table
        li      t1, stock_count_table
        sw      t0, 0x0000(t1)              // save Tug of War stock_count_table

        OS.read_word(StockMode.previous_stock_count_table, t0) // t0 = previous_stock_count_table
        li      t1, previous_stock_count_table
        sw      t0, 0x0000(t1)              // save Tug of War previous_stock_count_table

        // Restore globals
        li      at, 0x8013BD80              // at = stocks address
        OS.read_word(VsRemixMenu.global_stocks, t0) // t0 = saved stocks
        sw      t0, 0x0000(at)              // restore stocks

        li      at, StockMode.stockmode_table // at = stockmode_table address
        li      t1, VsRemixMenu.global_stockmode_table // t1 = global stockmode_table address
        lw      t0, 0x0000(t1)              // t0 = global stockmode_table p1
        sw      t0, 0x0000(at)              // set stockmode_table p1
        lw      t0, 0x0004(t1)              // t0 = global stockmode_table p2
        sw      t0, 0x0004(at)              // set stockmode_table p2
        lw      t0, 0x0008(t1)              // t0 = global stockmode_table p3
        sw      t0, 0x0008(at)              // set stockmode_table p3
        lw      t0, 0x000C(t1)              // t0 = global stockmode_table p4
        sw      t0, 0x000C(at)              // set stockmode_table p4

        li      at, StockMode.stock_count_table // at = stock_count_table
        OS.read_word(VsRemixMenu.global_stock_count_table, t0) // t0 = saved global_stock_count_table
        sw      t0, 0x0000(at)              // restore global_stock_count_table

        li      at, StockMode.previous_stock_count_table // at = previous_stock_count_table
        OS.read_word(VsRemixMenu.global_previous_stock_count_table, t0) // t0 = saved global_previous_stock_count_table
        sw      t0, 0x0000(at)              // restore global_previous_stock_count_table

        lw      ra, 0x0004(sp)              // restore registers
        jr      ra
        addiu   sp, sp, 0x0010              // deallocate stack space
    }

    // @ Description
    // Runs before leaving the CSS to start a match
    scope start_match_setup_: {
        addiu   sp, sp, -0x0010             // allocate stack space
        sw      ra, 0x0004(sp)              // save registers

        li      at, 0x8013BD80              // at = stocks address
        li      t0, stocks
        lw      t1, 0x0000(at)              // t1 = stocks in css stocks picker
        sw      t1, 0x0000(t0)              // save stocks

        li      at, 0x8013BDA8              // at = teams address
        li      t0, teams
        lw      t1, 0x0000(at)              // t1 = teams in css
        sw      t1, 0x0000(t0)              // save teams

        li      at, 0x8013BDAC              // at = game_mode address
        lli     t0, 0x0003                  // t0 = TIMED STOCK
        sw      t0, 0x0000(at)              // set game mode to TIMED STOCK

        li      at, StockMode.stockmode_table // at = stockmode_table address
        li      t1, stockmode_table         // t1 = Tug of War stockmode_table address
        lw      t0, 0x0000(at)              // t0 = Tug of War stockmode_table p1
        sw      t0, 0x0000(t1)              // save stockmode_table p1
        lw      t0, 0x0004(at)              // t0 = Tug of War stockmode_table p2
        sw      t0, 0x0004(t1)              // save stockmode_table p2
        lw      t0, 0x0008(at)              // t0 = Tug of War stockmode_table p3
        sw      t0, 0x0008(t1)              // save stockmode_table p3
        lw      t0, 0x000C(at)              // t0 = Tug of War stockmode_table p4
        sw      t0, 0x000C(t1)              // save stockmode_table p4

        OS.read_word(StockMode.stock_count_table, t0) // t0 = stock_count_table
        li      t1, stock_count_table
        sw      t0, 0x0000(t1)              // save Tug of War stock_count_table

        OS.read_word(StockMode.previous_stock_count_table, t0) // t0 = previous_stock_count_table
        li      t1, previous_stock_count_table
        sw      t0, 0x0000(t1)              // save Tug of War previous_stock_count_table

        lw      ra, 0x0004(sp)              // restore registers
        jr      ra
        addiu   sp, sp, 0x0010              // deallocate stack space
    }

    // @ Description
    // Runs when a game starts and sets up Tug of War. Called from Render.asm.
    // Native hooks and compatibility entries for the authoritative K76 setup and stock-credit code.
    constant setup_(K76TugMode.setup_match_)
    scope setup_ {
        constant _loop(K76TugMode.tug_setup_initialize_team_tracking + 0x1C)
    }
    scope setup_ {
        constant _next(K76TugMode.tug_setup_record_fighter_team + 0x14)
    }
    scope setup_ {
        constant _end(K76TugMode.tug_setup_next_fighter_and_check_1v1 + 0x2C)
    }
    constant credit_stock_to_koer_(K76TugMode.tug_setup_next_fighter_and_check_1v1 + 0x38)
    scope credit_stock_to_koer_ {
        constant _credit(K76TugMode.credit_stock_to_koer_ + 0x34)
    }
    scope credit_stock_to_koer_ {
        constant _check_1v1(K76TugMode.tug_credit_check_opposing_team + 0xBC)
    }
    scope credit_stock_to_koer_ {
        constant _end(K76TugMode.tug_credit_check_opposing_team + 0xE0)
    }
    scope credit_stock_to_koer_ {
        constant _not_hit(K76TugMode.tug_credit_check_opposing_team + 0xE8)
    }
    scope credit_stock_to_koer_ {
        OS.patch_start(0xB6884, 0x8013BE44)
        jal     K76TugMode.credit_stock_from_death_ // K76 recovered call target
        lli     t1, VsRemixMenu.mode.TUG_OF_WAR
        OS.patch_end()
    }
}
// Exact K76 instruction-level source recovery. Temporary layout anchors.
// Named entry points and documented state references are recovered from actual K76 callers.
// Branch labels describe the observed control flow; native field meanings may still need review.
// Fixed expansion-memory owners and duplicated native emissions still need reconciliation.
scope K76TugMode {
    constant K76_LAST_HIT_BY(TugOfWar.last_hit_by_port)
    constant NATIVE_MATCH_PORTS(0x800A4D28)
    constant NATIVE_HUD_RECORD(0x80131748)

    // Initialize original Tug of War and Tag Tug per-port match records.
    setup_match_:
        addiu sp, sp, -0x30
        sw ra, 0x4(sp)
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x5
        beq t0, t1, tug_setup_initialize_team_tracking
        nop
        lui t0, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.tag_tug_flag & 0xFFFF(t0)
        beqz t0, tug_setup_return
        nop
    tug_setup_initialize_team_tracking:
        addiu t5, r0, -0x1
        lui t1, (K76_LAST_HIT_BY >> 16)
        ori t1, t1, (K76_LAST_HIT_BY & 0xFFFF)
        sw t5, 0x0(t1)
        lui t1, (TugOfWar.team_by_port >> 16)
        ori t1, t1, (TugOfWar.team_by_port & 0xFFFF)
        sw t5, 0x0(t1)
        lui t0, 0x8004
        lw t0, 0x66fc(t0)
        ori at, r0, 0x0
        addiu t7, r0, -0x1
        addiu t8, r0, -0x1
    tug_setup_record_fighter_team:
        lw t2, 0x84(t0)
        sw t5, 0x7d4(t2)
        lbu t3, 0xd(t2)
        lbu t2, 0xc(t2)
        addu t4, t1, t3
        sb t2, 0x0(t4)
        bltzl t7, tug_setup_next_fighter_and_check_1v1
        or t7, t3, r0
        bltzl t8, tug_setup_next_fighter_and_check_1v1
        or t8, t3, r0
    tug_setup_next_fighter_and_check_1v1:
        lw t0, 0x4(t0)
        bnez t0, tug_setup_record_fighter_team
        addiu at, at, 0x1
        lui t2, (TugOfWar.is_1v1 >> 16)
        ori t2, t2, (TugOfWar.is_1v1 & 0xFFFF)
        ori t0, r0, 0x2
        bne t0, at, tug_setup_return
        sw r0, 0x0(t2)
        lui t0, (K76_LAST_HIT_BY >> 16)
        ori t0, t0, (K76_LAST_HIT_BY & 0xFFFF)
        addu t1, t0, t7
        sb t8, 0x0(t1)
        addu t1, t0, t8
        sb t7, 0x0(t1)
        ori t0, r0, 0x1
        sw t0, 0x0(t2)
    tug_setup_return:
        lw ra, 0x4(sp)
        jr ra
        addiu sp, sp, 0x30
    if pc() - setup_match_ != 0xD0 {
        error "setup_match_ recovered size changed"
    }

    // Existing KO stock credit and mode-specific reserve handling.
    include "SinglePlayer/MasterHandTugCredit.asm"

    // Existing attributed death and stock credit path with original boss and long roster handling.
    nop // original zero word
    nop // original zero word
    credit_stock_from_death_:
        lui t2, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.vs_mode_flag & 0xFFFF(t2)
        lw a2, 0x0(a3)
        beq t2, t1, tug_death_clear_hit_and_read_team
        nop
        lui t2, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.tag_tug_flag & 0xFFFF(t2)
        beqz t2, tug_death_resume_native
        nop
    tug_death_clear_hit_and_read_team:
        addiu t9, r0, -0x1
        sw t9, 0x7d4(s0)
        lui t9, (TugOfWar.team_by_port >> 16)
        ori t9, t9, (TugOfWar.team_by_port & 0xFFFF)
        addu t9, t9, t8
        lbu t9, 0x0(t9)
        lbu t2, 0xc(s0)
        bne t2, t9, tug_death_compute_recipient_offset
        lui t9, (K76_LAST_HIT_BY >> 16)
        ori t9, t9, (K76_LAST_HIT_BY & 0xFFFF)
        addu t9, t9, t2
        lb t8, 0x0(t9)
        bltz t8, tug_death_no_last_hit
        nop
    tug_death_compute_recipient_offset:
        multu t8, t0
        mflo t9
        j K76TagReplacement.tag_replacement_check_last_hit_port
        nop
        nop
        tug_increment_recipient_stock_check:
        lb t9, 0x14(t1)
        slti t8, t9, 0xff
        bnezl t8, tug_death_increment_recipient_stock
        addiu t9, t9, 0x1
    tug_death_increment_recipient_stock:
        sb t9, 0x14(t1)
        lb t9, 0x2b(t2)
        addiu t9, t9, 0x1
        sb t9, 0x2b(t2)
        lw t8, 0x8(t1)
        ori t4, r0, 0xc
        bne t8, t4, tug_death_update_previous_stock
        nop
        lbu t8, 0xd(t1)
        lui t4, ((K76MasterHandState.vs_reserves) >> 16)
        ori t4, t4, ((K76MasterHandState.vs_reserves) & 0xFFFF)
        addu t4, t4, t8
        sb t9, 0x0(t4)
    tug_death_update_previous_stock:
        lui t2, (StockMode.previous_stock_count_table >> 16)
        ori t2, t2, (StockMode.previous_stock_count_table & 0xFFFF)
        lbu t8, 0xd(t1)
        addu t2, t2, t8
        sb t9, 0x0(t2)
        lui t4, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t4, VsRemixMenu.tag_tug_flag & 0xFFFF(t4)
        beqz t4, tug_death_check_final_stock
        nop
        addiu sp, sp, -0x70
        sw at, 0x4(sp)
        sw v0, 0x8(sp)
        sw v1, 0xc(sp)
        sw a0, 0x10(sp)
        sw a1, 0x14(sp)
        sw a2, 0x18(sp)
        sw a3, 0x1c(sp)
        sw t0, 0x20(sp)
        sw t1, 0x24(sp)
        sw t2, 0x28(sp)
        sw t3, 0x2c(sp)
        sw t4, 0x30(sp)
        sw t5, 0x34(sp)
        sw t6, 0x38(sp)
        sw t7, 0x3c(sp)
        sw t8, 0x40(sp)
        sw t9, 0x44(sp)
        sw s0, 0x48(sp)
        sw s1, 0x4c(sp)
        sw s2, 0x50(sp)
        sw s3, 0x54(sp)
        sw s4, 0x58(sp)
        sw s5, 0x5c(sp)
        sw s6, 0x60(sp)
        sw s7, 0x64(sp)
        sw s8, 0x68(sp)
        sw ra, 0x6c(sp)
        jal K76TagTeamSwap.advance_long_roster_on_ko_
        or a0, t1, r0
        lw at, 0x4(sp)
        lw v0, 0x8(sp)
        lw v1, 0xc(sp)
        lw a0, 0x10(sp)
        lw a1, 0x14(sp)
        lw a2, 0x18(sp)
        lw a3, 0x1c(sp)
        lw t0, 0x20(sp)
        lw t1, 0x24(sp)
        lw t2, 0x28(sp)
        lw t3, 0x2c(sp)
        lw t4, 0x30(sp)
        lw t5, 0x34(sp)
        lw t6, 0x38(sp)
        lw t7, 0x3c(sp)
        lw t8, 0x40(sp)
        lw t9, 0x44(sp)
        lw s0, 0x48(sp)
        lw s1, 0x4c(sp)
        lw s2, 0x50(sp)
        lw s3, 0x54(sp)
        lw s4, 0x58(sp)
        lw s5, 0x5c(sp)
        lw s6, 0x60(sp)
        lw s7, 0x64(sp)
        lw s8, 0x68(sp)
        lw ra, 0x6c(sp)
        addiu sp, sp, 0x70
    tug_death_check_final_stock:
        bnez t9, tug_death_clear_last_hit
        nop
        addiu sp, sp, -0x70
        sw at, 0x4(sp)
        sw v0, 0x8(sp)
        sw v1, 0xc(sp)
        sw a0, 0x10(sp)
        sw a1, 0x14(sp)
        sw a2, 0x18(sp)
        sw a3, 0x1c(sp)
        sw t0, 0x20(sp)
        sw t1, 0x24(sp)
        sw t2, 0x28(sp)
        sw t3, 0x2c(sp)
        sw t4, 0x30(sp)
        sw t5, 0x34(sp)
        sw t6, 0x38(sp)
        sw t7, 0x3c(sp)
        sw t8, 0x40(sp)
        sw t9, 0x44(sp)
        sw s0, 0x48(sp)
        sw s1, 0x4c(sp)
        sw s2, 0x50(sp)
        sw s3, 0x54(sp)
        sw s4, 0x58(sp)
        sw s5, 0x5c(sp)
        sw s6, 0x60(sp)
        sw s7, 0x64(sp)
        sw s8, 0x68(sp)
        sw ra, 0x6c(sp)
        jal Global.native_entry.fighter.rebirth_down_set_status
        lw a0, 0x4(t1)
        jal update_battle_place_
        lw a0, 0x24(sp)
        lw at, 0x4(sp)
        lw v0, 0x8(sp)
        lw v1, 0xc(sp)
        lw a0, 0x10(sp)
        lw a1, 0x14(sp)
        lw a2, 0x18(sp)
        lw a3, 0x1c(sp)
        lw t0, 0x20(sp)
        lw t1, 0x24(sp)
        lw t2, 0x28(sp)
        lw t3, 0x2c(sp)
        lw t4, 0x30(sp)
        lw t5, 0x34(sp)
        lw t6, 0x38(sp)
        lw t7, 0x3c(sp)
        lw t8, 0x40(sp)
        lw t9, 0x44(sp)
        lw s0, 0x48(sp)
        lw s1, 0x4c(sp)
        lw s2, 0x50(sp)
        lw s3, 0x54(sp)
        lw s4, 0x58(sp)
        lw s5, 0x5c(sp)
        lw s6, 0x60(sp)
        lw s7, 0x64(sp)
        lw s8, 0x68(sp)
        lw ra, 0x6c(sp)
        addiu sp, sp, 0x70
    tug_death_clear_last_hit:
        lui t1, ((TugOfWar.is_1v1 + 0x8000) >> 16)
        lw t1, TugOfWar.is_1v1 & 0xFFFF(t1)
        bnez t1, tug_death_resume_native
        lbu t2, 0xd(s0)
        lui t8, (K76_LAST_HIT_BY >> 16)
        ori t8, t8, (K76_LAST_HIT_BY & 0xFFFF)
        addu t8, t8, t2
        addiu t9, r0, -0x1
        sb t9, 0x0(t8)
    tug_death_resume_native:
        jr ra
        lb t8, 0x1d(a2)
    tug_death_no_last_hit:
        b tug_death_resume_native
        nop
    if pc() - credit_stock_from_death_ != 0x2EC {
        error "credit_stock_from_death_ recovered size changed"
    }

    // Original hit and shield-hit ownership updates.
// Existing implementation emitted in sequential recovered resident source.
}
scope TugOfWar {
    // Existing K76 Tag Tug selection and roster owners, not newly allocated state.
    constant K76_TAG_TUG_ROSTER_HELPER(K76TagTeamSwap.advance_long_roster_on_ko_)

    // Credit path for unattributed KOs, including the original Tag Tug and boss stock handling.
    scope credit_stock_when_no_koer_: {
        OS.patch_start(0xB68C4, 0x8013BE84)
        jal credit_stock_when_no_koer_
        lli t1, VsRemixMenu.mode.TUG_OF_WAR
        OS.patch_end()

        // Preserve the original mode tests, including the separate Tag Tug flag.
        lui t2, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.vs_mode_flag & 0xFFFF(t2)
        beq t2, t1, _mode_enabled
        nop
        lui t2, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t2, VsRemixMenu.tag_tug_flag & 0xFFFF(t2)
        beqz t2, _end
        nop
        _mode_enabled:
        // Read the last attacker by KOed fighter port and reset the shield player.
        lbu t3, 0xd(s0)
        OS.read_word(is_1v1, t1)
        addiu t9, r0, -0x1
        sw t9, 0x7d4(s0)
        li t4, last_hit_by_port
        addu t2, t4, t3
        lb t4, 0x0(t2)
        beqzl t1, _check_unattributed
        sb t9, 0x0(t2)
        _check_unattributed:
        // The accepted K76 branch goes directly to the no-credit path; retain it exactly.
        b _not_hit
        nop
        _credit:
        // Retain the existing stock-credit body, including the Master Hand reserve byte.
        ori t0, r0, 0x74
        multu t4, t0
        mflo t9
        addu t2, a2, t9
        lw t1, 0x78(t2)
        lw t1, 0x84(t1)
        lb t9, 0x14(t1)
        slti t4, t9, 0xff
        bnezl t4, _store_stock
        addiu t9, t9, 0x1
        _store_stock:
        sb t9, 0x14(t1)
        lb t9, 0x2b(t2)
        addiu t9, t9, 0x1
        sb t9, 0x2b(t2)
        lw t4, 0x8(t1)
        ori t8, r0, 0xc
        bne t4, t8, _previous_stock
        nop
        lbu t4, 0xd(t1)
        li t8, SinglePlayerModes.K76_MH_VS_RESERVES
        addu t8, t8, t4
        sb t9, 0x0(t8)
        _previous_stock:
        // Update the original previous-stock table.
        li t2, StockMode.previous_stock_count_table
        lbu t4, 0xd(t1)
        addu t2, t2, t4
        sb t9, 0x0(t2)
        lui t4, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t4, VsRemixMenu.tag_tug_flag & 0xFFFF(t4)
        beqz t4, _check_respawn
        nop
        // Call the existing Tag Tug roster helper with the original saved registers.
        OS.save_registers()
        jal K76_TAG_TUG_ROSTER_HELPER
        or a0, t1, r0
        OS.restore_registers()
        _check_respawn:
        // Rebirth only if the resulting stock count is zero.
        bnez t9, _end
        nop
        OS.save_registers()
        jal Global.native_entry.fighter.rebirth_down_set_status
        lw a0, 0x4(t1)
        jal K76TugMode.update_battle_place_
        lw a0, 0x24(sp)
        OS.restore_registers()
        _end:
        jr ra
        sll t4, t3, 0x3
        _not_hit:
        b _end
        nop
    }
    if pc() - credit_stock_when_no_koer_ != 0x2C4 {
        error "K76 credit_stock_when_no_koer_ size mismatch"
    }

    // @ Description
    // Updates last_hit_by_port when a attacker causes damage or breaks shield
    // Native hooks and compatibility entries for the authoritative K76 damage/placement code.
    constant update_last_hit_by_(K76TugMode.update_last_hit_by_)
    scope update_last_hit_by_ {
        constant _damage(K76TugMode.update_last_hit_by_)
    }
    scope update_last_hit_by_ {
        constant _end_damage(K76TugMode.tug_damage_credit_check_teams + 0x24)
    }
    scope update_last_hit_by_ {
        constant _end(K76TugMode.tug_damage_credit_check_teams + 0x28)
    }
    scope update_last_hit_by_ {
        constant _shield(K76TugMode.tug_damage_credit_check_teams + 0x30)
    }
    constant update_sIFCommonBattlePlace_(K76TugMode.update_battle_place_)
    scope update_sIFCommonBattlePlace_ {
        constant _loop(K76TugMode.tug_place_count_teammates_loop)
    }
    scope update_sIFCommonBattlePlace_ {
        constant _next(K76TugMode.tug_place_next_teammate)
    }
    scope update_sIFCommonBattlePlace_ {
        constant _fix_place(K76TugMode.tug_place_increment_battle_place)
    }
    scope update_sIFCommonBattlePlace_ {
        constant _end(K76TugMode.tug_place_return)
    }
    scope update_last_hit_by_ {
        OS.patch_start(0xBBF74, 0x80141534)
        jal     update_last_hit_by_._damage
        lw      v1, 0x0084(v0)              // original line 1 - v1 = attacker player struct
        OS.patch_end()
    }
    scope update_last_hit_by_ {
        OS.patch_start(0xC3FC4, 0x80149584)
        jal     update_last_hit_by_._shield
        sw      r0, 0x0014(sp)              // original line 1
        OS.patch_end()
    }
}
// Native Tug damage and place routines, followed by the existing movement table.
scope K76TugMode {
    update_last_hit_by_:
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        ori t1, r0, 0x5
        beq t0, t1, tug_damage_credit_check_teams
        nop
        lui t0, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.tag_tug_flag & 0xFFFF(t0)
        beqz t0, tug_damage_resume_native_load
        nop
    tug_damage_credit_check_teams:
        lbu t0, 0xc(v1)
        lui t1, ((TugOfWar.is_1v1 + 0x8000) >> 16)
        lw t1, TugOfWar.is_1v1 & 0xFFFF(t1)
        bnez t1, tug_damage_resume_native_load
        lbu t1, 0xc(s0)
        beq t0, t1, tug_damage_resume_native_load
        lbu t0, 0xd(s0)
        lui t1, (K76_LAST_HIT_BY >> 16)
        ori t1, t1, (K76_LAST_HIT_BY & 0xFFFF)
        addu t0, t1, t0
        lbu t1, 0xd(v1)
        slti t2, t1, 0x4
        bnezl t2, tug_damage_resume_native_load
        sb t1, 0x0(t0)
    tug_damage_resume_native_load:
        lhu t0, 0x7b8(v1)
    tug_hit_credit_return:
        jr ra
        nop
    shield_hit_credit_adapter_:
        bltz a1, tug_hit_credit_return
        sw r0, 0x10(sp)
        slti t1, a1, 0x4
        beqz t1, tug_hit_credit_return
        ori t1, r0, 0x5
        lui t0, ((VsRemixMenu.vs_mode_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.vs_mode_flag & 0xFFFF(t0)
        beq t0, t1, tug_shield_credit_check_teams
        nop
        lui t0, ((VsRemixMenu.tag_tug_flag + 0x8000) >> 16)
        lw t0, VsRemixMenu.tag_tug_flag & 0xFFFF(t0)
        beqz t0, tug_hit_credit_return
        nop
    tug_shield_credit_check_teams:
        lbu t1, 0xc(s0)
        lui t0, ((TugOfWar.is_1v1 + 0x8000) >> 16)
        lw t0, TugOfWar.is_1v1 & 0xFFFF(t0)
        bnez t0, tug_hit_credit_return
        lui t0, (TugOfWar.team_by_port >> 16)
        ori t0, t0, (TugOfWar.team_by_port & 0xFFFF)
        addu t2, t0, a1
        lbu t0, 0x0(t2)
        lui t1, (K76_LAST_HIT_BY >> 16)
        ori t1, t1, (K76_LAST_HIT_BY & 0xFFFF)
        beq t0, t1, tug_hit_credit_return
        lbu t0, 0xd(s0)
        addu t0, t1, t0
        b tug_hit_credit_return
        sb a1, 0x0(t0)
    if pc() - shield_hit_credit_adapter_ != 0x70 {
        error "update_last_hit_by_ recovered size changed"
    }

    // Existing team/individual place calculation and native continuation.
    update_battle_place_:
        lui t1, ((Global.vs.teams + 0x8000) >> 16)
        lb t1, Global.vs.teams & 0xFFFF(t1)
        beqz t1, tug_place_increment_battle_place
        lbu t1, 0xc(a0)
        lui t0, 0x8004
        lw t0, 0x66fc(t0)
        ori at, r0, 0x0
    tug_place_count_teammates_loop:
        lw t2, 0x84(t0)
        beq t2, a0, tug_place_next_teammate
        lbu t3, 0xc(t2)
        bne t3, t1, tug_place_next_teammate
        lb t9, 0x14(t2)
        bgezl t9, tug_place_next_teammate
        addiu at, at, 0x1
    tug_place_next_teammate:
        lw t0, 0x4(t0)
        bnez t0, tug_place_count_teammates_loop
        nop
        bgtz at, tug_place_return
        nop
    tug_place_increment_battle_place:
        lui t0, 0x8013
        ori t0, t0, 0x17f4
        lw t1, 0x0(t0)
        addiu t1, t1, 0x1
        sw t1, 0x0(t0)
    tug_place_return:
        jr ra
        nop
    if pc() - update_battle_place_ != 0x68 {
        error "update_battle_place_ recovered size changed"
    }
}

include "Unified/Gameplay/Original12/Multipliers.asm"

// Existing adjacent fifth-port color cleanup.
scope Item {
    scope CloakingDevice {
scope clear_extra_override_: {
    lw      t5, 0x0010(t1)
    beqzl   t5, _end
    sw      r0, 0x0010(t0)
    lli     t6, CharEnvColor.state.NONE
    beql    t5, t6, _end
    sw      t2, 0x0010(t0)
    lli     t6, CharEnvColor.state.DARK
    beql    t5, t6, _end
    sw      t3, 0x0010(t0)
    sw      t4, 0x0010(t0)
    _end:
    jr      ra
    nop
}
    }
}


// Existing K76 native engine hook: K76TugMode.shield_hit_credit_adapter_.
OS.patch_start(0x000C3FC4, 0x80149584)
    jal K76TugMode.shield_hit_credit_adapter_
OS.patch_end()


} // __TUG_OF_WAR__
