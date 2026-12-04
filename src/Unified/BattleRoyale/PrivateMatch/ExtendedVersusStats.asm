scope K76RecoveredState {
    stats_p1:
    fill 32, 0

    stats_p2:
    fill 32, 0

    stats_p3:
    fill 32, 0

    stats_p4:
    fill 32, 0

    OS.align(64) // preserve verified original alignment
    stats_z_cancel_success:
    fill 20, 0

    stats_z_cancel_miss:
    fill 20, 0

    stats_z_cancel_percent:
    fill 20, 0

    stats_tech_success:
    fill 20, 0

    stats_tech_miss:
    fill 20, 0

    stats_tech_percent:
    fill 20, 0

    stats_ledge_grab:
    fill 20, 0

    stats_up_special:
    fill 20, 0

    stats_neutral_special:
    fill 20, 0

    stats_down_special:
    fill 20, 0

    OS.align(16) // preserve verified original alignment
    stamina_percent:
    fill 20, 0

}
