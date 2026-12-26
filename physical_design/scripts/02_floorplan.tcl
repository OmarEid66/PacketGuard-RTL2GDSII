source /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/scripts/00_common_setup.tcl

set LIB_DIR /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/outputs/libraries

# Open existing Milkyway design library
open_mw_lib $MW_LIB

# Reference the tap cell library
set_mw_lib_reference -mw_reference_library [list $LIB_DIR/NangateOpenCellLibrary_mw $LIB_DIR/Nangate_tap_mw] $LIB_DIR/PacketGuard_MW

# Open imported design
open_mw_cel $TOP

# Create floorplan at 65% target utilization
create_floorplan \
    -core_utilization 0.65 \
    -left_io2core 5 \
    -bottom_io2core 5 \
    -right_io2core 5 \
    -top_io2core 5

# Power and ground nets and ports
derive_pg_connection -power_net VDD -power_pin VDD -ground_net VSS -ground_pin VSS -create_ports top

# Inner ring: VDD
create_rectangular_rings -nets {VDD} \
    -left_segment_layer metal8 -left_segment_width 1.2 \
    -right_segment_layer metal8 -right_segment_width 1.2 \
    -bottom_segment_layer metal7 -bottom_segment_width 1.2 \
    -top_segment_layer metal7 -top_segment_width 1.2 \
    -left_offset 0.6 -right_offset 0.6 -bottom_offset 0.6 -top_offset 0.6

# Outer ring: VSS
create_rectangular_rings -nets {VSS} \
    -left_segment_layer metal8 -left_segment_width 1.2 \
    -right_segment_layer metal8 -right_segment_width 1.2 \
    -bottom_segment_layer metal7 -bottom_segment_width 1.2 \
    -top_segment_layer metal7 -top_segment_width 1.2 \
    -left_offset 2.7 -right_offset 2.7 -bottom_offset 2.7 -top_offset 2.7

# Tap cells (before placement)
add_tap_cell_array -master_cell_name TAP -distance 10 \
    -connect_power_name VDD -connect_ground_name VSS -respect_keepout

# Standard cell rails
preroute_standard_cells -nets {VDD VSS} -connect horizontal

derive_pg_connection -power_net VDD -power_pin VDD -ground_net VSS -ground_pin VSS

# VDD/VSS pins on the left ring segments
create_terminal -port VDD -layer metal8 -bbox {{3.6 15.0} {4.0 15.4}}
create_terminal -port VSS -layer metal8 -bbox {{1.5 15.0} {1.9 15.4}}

# Save floorplan
save_mw_cel -design $TOP

# Generate reports
file mkdir $REPORTS/floorplan

redirect -file $REPORTS/floorplan/floorplan_area.rpt {
    report_design
    report_timing
}

puts "========== FLOORPLAN COMPLETE =========="
