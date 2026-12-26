
source /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/scripts/00_common_setup.tcl
puts "========== PACKETGUARD PLACEMENT =========="
# Open the existing floorplanned design
open_mw_lib $MW_LIB
open_mw_cel $TOP
# Check design before placement
check_physical_design -stage pre_place
# Timing-driven placement
set_app_var place_congestion_effort medium
create_placement -effort high
# Legalize and optimize placement
legalize_placement
# Timing optimization
psynopt
# Save placed design
save_mw_cel -design $TOP
# Generate reports
file mkdir $REPORTS/placement
redirect -file $REPORTS/placement/placement_timing.rpt {
    report_timing
}
redirect -file $REPORTS/placement/placement_design.rpt {
    report_design
}
redirect -file $REPORTS/placement/placement_constraints.rpt {
    report_constraint -all
}
puts "========== PLACEMENT COMPLETE =========="

