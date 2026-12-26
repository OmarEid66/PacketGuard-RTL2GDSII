source /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/scripts/00_common_setup.tcl

if {![file exists $NETLIST]} {
    error "Fmax netlist not found: $NETLIST"
}

if {![file exists $SDC]} {
    error "Fmax SDC not found: $SDC"
}

if {![file exists $DB]} {
    error "Nangate DB not found: $DB"
}

if {![file isdirectory $REF_LIB]} {
    error "Milkyway reference library not found: $REF_LIB"
}

create_mw_lib \
    -technology $PDK/tech/techfile/milkyway/FreePDK45_10m.tf \
    -mw_reference_library [list $REF_LIB] \
    -open $MW_LIB

read_verilog $NETLIST
current_design $TOP
link

read_sdc $SDC

check_design
check_timing

save_mw_cel -design $TOP

redirect -file $OUT/import/import_check.rpt {
    report_design
    report_timing
}

puts "========== DESIGN IMPORT COMPLETE =========="
EOF
