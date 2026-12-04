pushvar origin, base
// R25 native P6 HUD and P5/P6 parity routines.
// Redundant emissions proven unnecessary by disabling R25 were retired.
// Surviving instructions are ordered by address and adjacent source blocks joined.
// Published P6 owner-active tests are owned here; remaining gaps have other writers.
scope PrivateDamageHUD {

    // Sixth-player stock palette RGB entries; preserve existing 8-byte channel table stride.
    origin 0x000AA425
    base 0x8012EC25
    db 0xFF
    origin 0x000AA42D
    base 0x8012EC2D
    db 0xF0
    origin 0x000AA435
    base 0x8012EC35
    db 0xFF

// Existing implementation emitted in sequential recovered resident source.
}
pullvar base, origin
