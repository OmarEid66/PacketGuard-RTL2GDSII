
source /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/scripts/00_common_setup.tcl
puts "========== PACKETGUARD ROUTING =========="
file mkdir $OUT/routing
file mkdir $REPORTS/routing
route_zrt_auto
save_mw_cel -design $TOP
redirect -file $REPORTS/routing/routing_timing.rpt {
    report_timing
}
redirect -file $REPORTS/routing/routing_design.rpt {
    report_design
}
redirect -file $REPORTS/routing/routing_drc.rpt {
    verify_zrt_route
}
puts "========== ROUTING COMPLETE =========="

