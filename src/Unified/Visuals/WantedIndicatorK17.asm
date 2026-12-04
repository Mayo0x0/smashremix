// K17G native native in-game player-tag reuse, K12 base.
// VISUAL ONLY: does not alter stock, KO, winner, AI, damage, items or blast zones.
// Uses original native player tag constructor at 8051BC28 and its exact
// mid-function continuation 8051BC54. No new render object is allocated;
// the existing text/arrow image is owned by the original renderer.
//
// WARNING: proposed static code range at 80526B50 was zero in K12 ROM and
// is part of the upstream code image. Not yet runtime-lifetime certified.
// Preserve K12 baseline separately until native 4P Project64 passes.
// Historical K16 placement caveat; this module is preserved from the tested K40 build.

pushvar origin,base
origin 0x0008D49C
base 0x80111C9C
    jal WantedIndicatorK17.tag_image_
    addu t4,s7,t3                  // original delay slot
pullvar base,origin

pushvar origin,base
origin 0x0008D51C
base 0x80111D1C
    jal WantedIndicatorK17.tag_text_
    sb t5,0x0062(v0)               // original delay slot
pullvar base,origin

pushvar origin,base
origin 0x0008D28C
base 0x80111A8C
    jal WantedIndicatorK17.tag_always_
    lw t5,0x0174(v1)               // original delay slot
pullvar base,origin

pushvar origin,base
origin 0x0008D3CC
base 0x80111BCC
    j WantedIndicatorK17.tag_color_
    swc1 f16,0x005C(v0)            // original delay slot
pullvar base,origin
