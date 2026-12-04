// @ Description
// These constants must be defined for a menu item.
define LABEL("Taunt Btn.")
constant VALUE_TYPE(CharacterSelectDebugMenu.value_type.STRING)
constant MIN_VALUE(0)
constant MAX_VALUE(8)
constant DEFAULT_VALUE(0)
// bitmask: [vs] [1p] [training] [bonus1] [bonus2] [allstar]
constant APPLIES_TO(0b111111)
// bitmask: [human] [cpu]
constant APPLIES_TO_HUMAN_CPU(0b10)
constant VALUE_ARRAY_POINTER(Joypad.taunt_mask_per_port)
constant ONCHANGE_HANDLER(0)
constant DISABLES_HIGH_SCORES(OS.FALSE)

// @ Description
// Holds pointers to value labels
string_table:
dw string_L
dw string_CU
dw string_CD
dw string_CL
dw string_CR
dw string_DU
dw string_DD
dw string_DL
dw string_DR

// @ Description
// Value labels
string_L:; String.insert("L")
string_CU:; String.insert("C-Up")
string_CD:; String.insert("C-Down")
string_CL:; String.insert("C-Left")
string_CR:; String.insert("C-Right")
string_DU:; String.insert("D-Up")
string_DD:; String.insert("D-Down")
string_DL:; String.insert("D-Left")
string_DR:; String.insert("D-Right")

// @ Description
// Runs before 1p modes to ensure settings aren't applied.
// @ Arguments
// a0 - port of human player
scope clear_settings_for_1p_: {
    addiu   sp, sp, -0x0010                 // allocate stack space
    sw      t0, 0x0004(sp)                  // ~
    sw      t1, 0x0008(sp)                  // ~

	li      t0, K76RecoveredState.taunt_mask // t0 = 1p address
	lli t1, 0
	_clear_next_port:
    beq t1, a0, _advance_port
	nop
	sw r0, 0x0000(t0)
	_advance_port:
    addiu t0, t0, 4
	addiu t1, t1, 1
	slti at, t1, 5
	bnez at, _clear_next_port
	nop
	lw t0, 0x0004(sp)
	lw t1, 0x0008(sp)

    addiu sp, sp, 0x0010
    jr ra
    nop
    nop
    nop
}
