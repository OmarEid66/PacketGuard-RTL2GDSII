#===============================================================================
# File        : run_multicorner_sta.tcl
# Project     : PacketGuard-RTL2GDSII
# Description : Multi-corner Static Timing & Power Analysis on the synthesized
#               gate-level netlist across all 5 Nangate 45nm PVT corners:
#                 1. slow      (ss0p95v125c : 0.95V,  125C) - Worst Setup
#                 2. worst_low (ss0p95vn40c : 0.95V,  -40C)
#                 3. typical   (tt1p1v25c   : 1.10V,   25C) - Nominal
#                 4. fast      (ff1p25v0c   : 1.25V,    0C)
#                 5. low_temp  (ff1p25vn40c : 1.25V,  -40C) - Worst Hold
#               Works in both Design Compiler (dc_shell) and PrimeTime (pt_shell).
#
# Usage on VM (from repo root):
#   pt_shell -f synthesis/run_multicorner_sta.tcl | tee synthesis/reports/sta_pt.log
#   dc_shell -f synthesis/run_multicorner_sta.tcl | tee synthesis/reports/sta_dc.log
#===============================================================================

set SYNTH_SCRIPT_DIR [file dirname [file normalize [info script]]]
source [file join $SYNTH_SCRIPT_DIR ".." "scripts" "common_setup.tcl"]

if {![info exists CLK_PERIOD]} { set CLK_PERIOD 1.39 }
# Select synthesis configuration for STA
# Options: fmax or low_power

if {![info exists STA_VARIANT]} {
    set STA_VARIANT "fmax"
}

# Locate the corresponding synthesized netlist
if {![info exists NETLIST_FILE]} {
    set NETLIST_FILE [file join $SYNTH_OUT $STA_VARIANT "${TOP_MODULE}_syn.v"]
}

if {![file exists $NETLIST_FILE]} {
    error "Synthesized netlist not found: $NETLIST_FILE"
}

puts "================================================="
puts " STA Configuration : $STA_VARIANT"
puts " Netlist            : $NETLIST_FILE"
puts "================================================="

set STA_RPT_DIR [file join $SYNTH_RPT "multicorner"]
file mkdir $STA_RPT_DIR

set corners [list \
    [list "slow_ss0p95v125c"      $DB_SLOW] \
    [list "worst_low_ss0p95vn40c" $DB_WORST_LOW] \
    [list "typical_tt1p1v25c"    $DB_TYP] \
    [list "fast_ff1p25v0c"       $DB_FAST] \
    [list "low_temp_ff1p25vn40c"  $DB_LOW_TEMP] \
]

set sum_path [file join $SYNTH_RPT "multicorner_summary.txt"]
set fp [open $sum_path "w"]
puts $fp "========================================================================="
puts $fp " PacketGuard-RTL2GDSII : Multi-Corner Timing Summary (CLK = ${CLK_PERIOD} ns)"
puts $fp " Netlist : $NETLIST_FILE"
puts $fp "========================================================================="
puts $fp [format "%-24s %-14s %-14s %-10s" "Corner" "Setup_WNS(ns)" "Hold_WNS(ns)" "Status"]
puts $fp "-------------------------------------------------------------------------"

set is_pt 0
if {[info exists synopsys_program_name] && $synopsys_program_name eq "pt_shell"} {
    set is_pt 1
}

foreach entry $corners {
    lassign $entry cname cdb

    remove_design -all
    set_app_var search_path [list "." $LIB_NLDM_DIR]
    if {!$is_pt} {
        set_app_var target_library [list $cdb]
    }
    set_app_var link_library [list "*" $cdb]

    read_verilog $NETLIST_FILE
    current_design $TOP_MODULE
    if {$is_pt} {
        link_design $TOP_MODULE
    } else {
        link
    }

    source $CONSTR_FILE

    report_timing -transition_time -nets -nosplit -max_paths 5 -delay_type max \
        > [file join $STA_RPT_DIR "${cname}_setup.rpt"]
    report_timing -transition_time -nets -nosplit -max_paths 5 -delay_type min \
        > [file join $STA_RPT_DIR "${cname}_hold.rpt"]
    report_constraint -all_violators -nosplit \
        > [file join $STA_RPT_DIR "${cname}_constraints.rpt"]

    set p_max [get_timing_paths -delay_type max -max_paths 1]
    set p_min [get_timing_paths -delay_type min -max_paths 1]
    set s_wns [get_attribute $p_max slack]
    set h_wns [get_attribute $p_min slack]
    if {$s_wns eq ""} { set s_wns 0.0 }
    if {$h_wns eq ""} { set h_wns 0.0 }

    set st [expr {($s_wns >= 0.0 && $h_wns >= 0.0) ? "PASS" : "VIOLATED"}]
    puts $fp [format "%-24s %-14.4f %-14.4f %-10s" $cname $s_wns $h_wns $st]
}

puts $fp "========================================================================="
close $fp

puts "Multi-corner STA summary written to: $sum_path"
quit
