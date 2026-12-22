#===============================================================================
# File        : formal_fm.tcl
# Project     : PacketGuard-RTL2GDSII
# Description : Synopsys Formality RTL-vs-Gate-Level equivalence verification
#               for transceiver_top.
#
# Usage on VM (from repo root):
#   fm_shell -f scripts/formal_fm.tcl | tee synthesis/reports/formality.log
#===============================================================================

set FM_SCRIPT_DIR [file dirname [file normalize [info script]]]
source [file join $FM_SCRIPT_DIR "common_setup.tcl"]

# Select FMAX synthesis implementation
set FORMAL_VARIANT "fmax"

if {![info exists NETLIST_FILE]} {
    set NETLIST_FILE [file join $SYNTH_OUT $FORMAL_VARIANT "${TOP_MODULE}_syn.v"]
}

if {![info exists SVF_FILE]} {
    set SVF_FILE [file join $SYNTH_OUT $FORMAL_VARIANT "${TOP_MODULE}.svf"]
}

puts "=========================================="
puts " Formality Configuration: FMAX"
puts " Netlist: $NETLIST_FILE"
puts " SVF:     $SVF_FILE"
puts "=========================================="

if {![file exists $NETLIST_FILE]} {
    error "Synthesized netlist not found: $NETLIST_FILE"
}

# Handle integrated clock gating cells cleanly during equivalence checking
set_app_var verification_clock_gate_hold_mode any

# Load Formality SVF guidance if present
if {[file exists $SVF_FILE]} {
    set_svf $SVF_FILE
}

#-------------------------------------------------------------------------------
# 1. Reference Design (RTL)
#-------------------------------------------------------------------------------
read_db $DB_SLOW
read_verilog -r $RTL_FILES -work_library WORK
set_top r:/WORK/$TOP_MODULE

#-------------------------------------------------------------------------------
# 2. Implementation Design (Synthesized Netlist)
#-------------------------------------------------------------------------------
read_verilog -i $NETLIST_FILE -work_library WORK
set_top i:/WORK/$TOP_MODULE

#-------------------------------------------------------------------------------
# 3. Match & Verify
#-------------------------------------------------------------------------------
match
report_matched_points   > [file join $SYNTH_RPT "formality_matched.rpt"]
report_unmatched_points > [file join $SYNTH_RPT "formality_unmatched.rpt"]

set status [verify]

report_failing_points   > [file join $SYNTH_RPT "formality_failing.rpt"]
report_passing_points   > [file join $SYNTH_RPT "formality_passing.rpt"]
report_aborted_points   > [file join $SYNTH_RPT "formality_aborted.rpt"]

set rpt_fp [open [file join $SYNTH_RPT "formality_status.rpt"] "w"]
if {$status} {
    puts $rpt_fp "FORMALITY VERIFICATION: SUCCEEDED (RTL == Gate-Level Netlist)"
    puts "FORMALITY VERIFICATION: SUCCEEDED"
} else {
    puts $rpt_fp "FORMALITY VERIFICATION: FAILED (see formality_failing.rpt)"
    puts "FORMALITY VERIFICATION: FAILED"
}
close $rpt_fp

if {!$status} {
    exit 1
}
#quit
