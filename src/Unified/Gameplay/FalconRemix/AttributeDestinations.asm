scope K76FalconAttributeDestinations {
    constant PORT_1(K76FalconAttributeStorage.port_1)
    constant STRIDE(0x350)
    constant PORT_2(PORT_1 + STRIDE)
    constant PORT_3(PORT_2 + STRIDE)
    constant PORT_4(PORT_3 + STRIDE)
    constant PORT_5(DraftKingCSSHeaderFix.before_native_toggle_)
    native_port_destinations:
    dw PORT_1, PORT_2, PORT_3, PORT_4
}
