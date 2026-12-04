// Exact K76 instruction-level source recovery. Temporary layout anchors.
// Named entry points and documented state references are recovered from actual K76 callers.
// Branch labels describe the observed control flow; native field meanings may still need review.
// Fixed expansion-memory owners and duplicated native emissions still need reconciliation.
pushvar origin, base
scope K76NativeMatchHistory {
    constant BR_MODE_FLAG(VersusModeState.br_mode_flag)
    constant RANDOM_PICKER_PORT(CharacterSelect._recent_randoms_lookup.placeholder_port)
    constant NATIVE_MATCH_PORTS(0x800A4D28)
    constant NATIVE_HUD_RECORD(0x80131748)
    constant VS_MODE_FLAG(VsRemixMenu.tag_tug_flag)
    if !{defined BR_NATIVE_ONLY} {
        include "../Gameplay/TagTeam/NativeHistoryAliases.asm"
    }

    // Clear the selected one of five existing indexed word records.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
    // CSS title wrapper and results routines are emitted together in DraftKingNativeTitles.asm.
    // Clear existing P5 active/fighter/stockhead handles then continue original reset path.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
// Existing implementation emitted in sequential recovered resident source.
}
pullvar base, origin

// Existing K76 native engine hook: K76NativeMatchHistory.private_hud_record_dispatch_a_.
OS.patch_start(0x0008A108, 0x8010E908)
    j K76NativeMatchHistory.private_hud_record_dispatch_a_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76NativeMatchHistory.private_hud_record_dispatch_b_.
OS.patch_start(0x0008A624, 0x8010EE24)
    j K76NativeMatchHistory.private_hud_record_dispatch_b_
    nop
OS.patch_end()

// Existing K76 native engine hook: K76NativeMatchHistory.private_hud_record_dispatch_c_.
OS.patch_start(0x0008A78C, 0x8010EF8C)
    j K76NativeMatchHistory.private_hud_record_dispatch_c_
    nop
OS.patch_end()

if !{defined BR_NATIVE_ONLY} {
    include "../../SinglePlayer/MasterHandConstructorHooks.asm"
}

// Existing K76 native engine hook: K76NativeMatchHistory.private_hud_update_a_.
OS.patch_start(0x00116D28, 0x80190508)
    jal K76NativeMatchHistory.private_hud_update_a_
OS.patch_end()

// Existing K76 native engine hook: K76NativeMatchHistory.private_hud_update_b_.
OS.patch_start(0x00116D30, 0x80190510)
    jal K76NativeMatchHistory.private_hud_update_b_
OS.patch_end()

// Existing K76 native engine hook: K76NativeMatchHistory.private_hud_update_c_.
OS.patch_start(0x00116D38, 0x80190518)
    jal K76NativeMatchHistory.private_hud_update_c_
OS.patch_end()

// Existing K76 native engine hook: K76RemixMenuDispatch.menu_button_setup_adapter_.
OS.patch_start(0x0012456C, 0x80133BBC)
    jal K76RemixMenuDispatch.menu_button_setup_adapter_
OS.patch_end()


// Existing five-port HUD horizontal coordinates, used in the private HUD setup.
// Exact K76 placement retained pending native allocation reconciliation.
// Existing implementation emitted in sequential recovered resident source.

// Existing four native HUD horizontal adjustments.
// Exact K76 placement retained pending native allocation reconciliation.
// Existing implementation emitted in sequential recovered resident source.

// Existing five-port results/HUD position sequence.
// Exact K76 placement retained pending native allocation reconciliation.
// Existing implementation emitted in sequential recovered resident source.
