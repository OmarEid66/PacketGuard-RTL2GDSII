
source /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/scripts/00_common_setup.tcl
puts "========== PACKETGUARD CLOCK TREE SYNTHESIS =========="
# Open Milkyway design library
open_mw_lib $MW_LIB
open_mw_cel $TOP
# Configure RC extraction models
set_tlu_plus_files     -max_tluplus $PDK/tech/rcxt/FreePDK45_10m_Cmax.tlup     -min_tluplus $PDK/tech/rcxt/FreePDK45_10m_Cmin.tlup     -tech2itf_map $PDK/tech/rcxt/FreePDK45_10m.map
check_tlu_plus_files
# Create CTS reports directory
file mkdir $REPORTS/cts
# Perform clock tree synthesis
clock_opt -only_cts
# Save CTS results
save_mw_cel -design $TOP
# Generate reports
redirect -file $REPORTS/cts/cts_timing.rpt {
    report_timing
}
redirect -file $REPORTS/cts/cts_clock.rpt {
    report_clock
}
redirect -file $REPORTS/cts/cts_clock_tree.rpt {
    report_clock_tree
}
redirect -file $REPORTS/cts/cts_design.rpt {
    report_design
}
puts "========== CLOCK TREE SYNTHESIS COMPLETE =========="

