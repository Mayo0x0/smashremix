scope CommandCollisionState {
    port_5_record:
    fill STRIDE, 0
    port_record_table:
    dw PORT_1, PORT_1 + STRIDE, PORT_1 + STRIDE * 2, PORT_1 + STRIDE * 3, port_5_record
}
