// Cap the zero-based stock picker index to the six allocated queue slots.
            sltiu t2, a0, 6
            bnez t2, _store_clamped_stock
            nop
            ori a0, r0, 5
            _store_clamped_stock:
            sw a0, 0x38(sp)
