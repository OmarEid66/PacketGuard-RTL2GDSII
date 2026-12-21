#===============================================================================
# File        : fmax_power_sweep.tcl
# Project     : PacketGuard-RTL2GDSII
# Description : Sweeps clock periods in Design Compiler (at worst-case slow
#               corner ss0p95v125c) to find the maximum operating frequency
#               (Fmax) and compares against a clock-gated minimum-power build.
#               Produces:
#                 - synthesis/reports/fmax_power_summary.txt
#                 - synthesis/outputs/fmax/  & synthesis/reports/fmax/
#                 - synthesis/outputs/low_power/ & synthesis/reports/low_power/
#                 - synthesis/outputs/ (populated with the signoff Fmax netlist,
#                   DDC, SDF, SDC, and SVF for GLS, Formality, and STA)
#
# Usage on VM (from repo root):
#   dc_shell -f synthesis/fmax_power_sweep.tcl | tee synthesis/reports/fmax_sweep.log
#===============================================================================

set SYNTH_SCRIPT_DIR [file dirname [file normalize [info script]]]
source [file join $SYNTH_SCRIPT_DIR ".." "scripts" "common_setup.tcl"]

# Helper: extract setup WNS, total area, and total power from current design
proc get_design_metrics {} {
    set max_paths [get_timing_paths -delay_type max -max_paths 1]
    set wns [get_attribute $max_paths slack]
    if {$wns eq ""} { set wns 0.0 }

    # Sum area and power cleanly via report_qor / report_power parsing
    redirect -variable area_txt { report_area -nosplit }
    set area "NA"
    if {[regexp {Total cell area:\s+([0-9\.eE\+\-]+)} $area_txt -> m_area]} {
        set area $m_area
    }

    redirect -variable pwr_txt { report_power -nosplit }
    set dyn_pwr "NA"
    set leak_pwr "NA"
    set tot_pwr "NA"
    if {[regexp {Total Dynamic Power\s*=\s*([0-9\.eE\+\-]+\s*\S+)} $pwr_txt -> m_dyn]} {
        set dyn_pwr [string trim $m_dyn]
    }
    if {[regexp {Cell Leakage Power\s*=\s*([0-9\.eE\+\-]+\s*\S+)} $pwr_txt -> m_leak]} {
        set leak_pwr [string trim $m_leak]
    }
    if {[regexp {Total\s+[0-9\.eE\+\-]+\s+[0-9\.eE\+\-]+\s+[0-9\.eE\+\-]+\s+([0-9\.eE\+\-]+)} $pwr_txt -> m_tot]} {
        set tot_pwr $m_tot
    }

    return [list $wns $area $dyn_pwr $leak_pwr $tot_pwr]
}

# Helper: run one compile trial at a given clock period and mode
proc run_trial {period mode corner_db} {
    global RTL_FILES TOP_MODULE CONSTR_FILE LIB_NLDM_DIR RTL_DIR SYNTH_WORK

    remove_design -all
    set_app_var search_path    [list "." $LIB_NLDM_DIR $RTL_DIR]
    set_app_var target_library [list $corner_db]
    set_app_var link_library   [list "*" $corner_db]

    define_design_lib WORK -path [file join $SYNTH_WORK "sweep_work"]
    analyze -format verilog $RTL_FILES
    elaborate $TOP_MODULE
    current_design $TOP_MODULE
    link
    uniquify
    set_fix_multiple_port_nets -all -buffer_constants

    set ::CLK_PERIOD $period
    source $CONSTR_FILE

    if {$mode eq "low_power"} {
        set_clock_gating_style \
            -sequential_cell latch \
            -positive_edge_logic {integrated} \
            -control_point before \
            -minimum_bitwidth 4
        set_max_dynamic_power 0
        set_max_leakage_power 0
        set_max_area 0
        compile_ultra -gate_clock -no_autoungroup
    } else {
        set_max_area 0
        compile_ultra
    }

    return [get_design_metrics]
}

#-------------------------------------------------------------------------------
# 1. Coarse Clock-Period Sweep at Worst-Case Corner (ss0p95v125c)
#-------------------------------------------------------------------------------
set sweep_periods {10.0 5.0 2.5 2.0 1.5 1.2 1.0 0.85 0.70 0.60 0.50 0.40}
set summary_file [file join $SYNTH_RPT "fmax_power_summary.txt"]
set fp [open $summary_file "w"]

puts $fp "========================================================================="
puts $fp " PacketGuard-RTL2GDSII : Fmax & Minimum Power Synthesis Sweep"
puts $fp " Corner : ss0p95v125c (0.95V, 125C, Slow)"
puts $fp "========================================================================="
puts $fp [format "%-10s %-10s %-10s %-12s %-12s %-16s %-16s" \
    "Period(ns)" "Freq(MHz)" "WNS(ns)" "Status" "Area(um^2)" "DynamicPower" "LeakagePower"]
puts $fp "-------------------------------------------------------------------------"

set last_pass_period 10.0
set first_fail_period ""

foreach p $sweep_periods {
    set m [run_trial $p "fmax" $DB_SLOW]
    lassign $m wns area dyn leak tot
    set freq_mhz [expr {1000.0 / $p}]
    set status [expr {$wns >= 0.0 ? "MET" : "VIOLATED"}]

    puts $fp [format "%-10.3f %-10.2f %-10.4f %-12s %-12s %-16s %-16s" \
        $p $freq_mhz $wns $status $area $dyn $leak]

    if {$wns >= 0.0} {
        set last_pass_period $p
    } else {
        set first_fail_period $p
        break
    }
}

#-------------------------------------------------------------------------------
# 2. Binary Search Refinement to Pinpoint Fmax (0.01 ns resolution)
#-------------------------------------------------------------------------------
set best_period $last_pass_period
if {$first_fail_period ne ""} {
    set lo $first_fail_period
    set hi $last_pass_period
    puts $fp ""
    puts $fp "--- Binary Refinement between ${lo} ns and ${hi} ns ---"
    for {set iter 0} {$iter < 5} {incr iter} {
        set mid [expr {round((($lo + $hi) / 2.0) * 100.0) / 100.0}]
        if {$mid <= $lo || $mid >= $hi} { break }
        set m [run_trial $mid "fmax" $DB_SLOW]
        lassign $m wns area dyn leak tot
        set freq_mhz [expr {1000.0 / $mid}]
        set status [expr {$wns >= 0.0 ? "MET" : "VIOLATED"}]
        puts $fp [format "%-10.3f %-10.2f %-10.4f %-12s %-12s %-16s %-16s" \
            $mid $freq_mhz $wns $status $area $dyn $leak]
        if {$wns >= 0.0} {
            set best_period $mid
            set hi $mid
        } else {
            set lo $mid
        }
    }
}

set best_fmax_mhz [expr {1000.0 / $best_period}]
puts $fp ""
puts $fp [format "Achieved Fmax (ss0p95v125c): %.2f MHz (T_clk = %.3f ns)" $best_fmax_mhz $best_period]

#-------------------------------------------------------------------------------
# 3. Generate Final Fmax Deliverables (synthesis/outputs/fmax & default signoff)
#-------------------------------------------------------------------------------
set KEEP_DC_OPEN 1

# Export Fmax build into synthesis/outputs/fmax & synthesis/reports/fmax
remove_design -all
set CLK_PERIOD $best_period
set SYNTH_MODE "fmax"
set SYNTH_DB   $DB_SLOW
set OUT_SUBDIR "fmax"
source [file join $SYNTH_SCRIPT_DIR "synth_dc.tcl"]

# Also export default signoff build at 100 MHz (10.0 ns) into synthesis/outputs/
# so GLS and Formality run against the nominal 100 MHz spec clock cleanly
remove_design -all
set CLK_PERIOD 10.0
set SYNTH_MODE "balanced"
set SYNTH_DB   $DB_SLOW
set OUT_SUBDIR ""
source [file join $SYNTH_SCRIPT_DIR "synth_dc.tcl"]

#-------------------------------------------------------------------------------
# 4. Generate Minimum-Power Build (Clock-Gated at 50 MHz / 20.0 ns)
#-------------------------------------------------------------------------------
remove_design -all
set CLK_PERIOD 20.0
set SYNTH_MODE "low_power"
set SYNTH_DB   $DB_TYP
set OUT_SUBDIR "low_power"
source [file join $SYNTH_SCRIPT_DIR "synth_dc.tcl"]
set m_lp [get_design_metrics]
lassign $m_lp lp_wns lp_area lp_dyn lp_leak lp_tot

puts $fp "-------------------------------------------------------------------------"
puts $fp [format "Min-Power Build (tt1p1v25c, 50 MHz, Clock-Gated): WNS=%.4f ns | Area=%s | Dyn=%s | Leak=%s" \
    $lp_wns $lp_area $lp_dyn $lp_leak]
puts $fp "========================================================================="
close $fp

puts "Fmax & Min-Power sweep summary written to: $summary_file"
quit
