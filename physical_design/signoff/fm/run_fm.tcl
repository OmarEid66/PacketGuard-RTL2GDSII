# =====================================================
# PacketGuard - Post-PnR Formal Equivalence Checking
# =====================================================

set P /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII

# Reference: Post-synthesis netlist
set REF $P/synthesis/outputs/fmax/transceiver_top_syn.v

# Implementation: Post-PnR netlist
set IMP $P/physical_design/signoff/fm/transceiver_top_pg_hold_fm.v

# Standard cell library
set DB $P/physical_design/outputs/libraries/NangateOpenCellLibrary_tt1p1v25c.db

# Working directory
set WORK $P/physical_design/signoff/fm

# =====================================================
# Read technology library
# =====================================================

read_db $DB

# =====================================================
# Read reference design
# =====================================================

read_verilog -r $REF
set_top r:/WORK/transceiver_top

# =====================================================
# Read implementation design
# =====================================================

read_verilog -i $IMP
set_top i:/WORK/transceiver_top

# =====================================================
# Match corresponding points
# =====================================================

match

redirect -file $WORK/unmatched.rpt {
    report_unmatched_points
}

# =====================================================
# Verify equivalence
# =====================================================

redirect -file $WORK/verification.rpt {
    verify
}

# =====================================================
# Generate failing points report
# =====================================================

redirect -file $WORK/failing.rpt {
    report_failing_points
}

# =====================================================
# Save session
# =====================================================

save_session -replace $WORK/packetguard_postpnr

puts "=========================================="
puts "PacketGuard Post-PnR Formality Completed"
puts "Check verification.rpt and failing.rpt"
puts "=========================================="
