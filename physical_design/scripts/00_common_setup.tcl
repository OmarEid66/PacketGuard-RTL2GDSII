set PROJECT_ROOT /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII
set PDK /home/ahesham/PacketGuard-RTL2GDSII/standard_cell_libraries/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12

set TOP transceiver_top

set MW_LIB $PROJECT_ROOT/physical_design/outputs/libraries/PacketGuard_MW
set REF_LIB $PROJECT_ROOT/physical_design/outputs/libraries/NangateOpenCellLibrary_mw

set NETLIST $PROJECT_ROOT/synthesis/outputs/fmax/transceiver_top_syn.v
set SDC $PROJECT_ROOT/synthesis/outputs/fmax/transceiver_top_out.sdc
set DB $PROJECT_ROOT/physical_design/outputs/libraries/NangateOpenCellLibrary_tt1p1v25c.db

set OUT $PROJECT_ROOT/physical_design/outputs
set REPORTS $PROJECT_ROOT/physical_design/reports

file mkdir $OUT/import
file mkdir $OUT/floorplan
file mkdir $OUT/placement
file mkdir $OUT/cts
file mkdir $OUT/routing
file mkdir $OUT/final
file mkdir $REPORTS

set_app_var search_path [list $PDK/lib/Front_End/Liberty/NLDM $PROJECT_ROOT]
set_app_var target_library [list $DB]
set_app_var link_library [list * $DB]

puts "========== PACKETGUARD PNR SETUP =========="
puts "TOP: $TOP"
puts "NETLIST: $NETLIST"
puts "MW_LIB: $MW_LIB"
puts "========== SETUP COMPLETE =========="
EOF
