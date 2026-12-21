#===============================================================================
# File        : synth_dc.tcl
# Project     : PacketGuard-RTL2GDSII
# Description : Synopsys Design Compiler synthesis script for transceiver_top.
#               Supports optional overrides before sourcing (or via -x):
#                 CLK_PERIOD  (default: 10.0 ns -> 100 MHz)
#                 SYNTH_MODE  ("balanced" | "fmax" | "low_power", default: "balanced")
#                 SYNTH_DB    (default: $DB_SLOW = ss0p95v125c.db)
#                 OUT_SUBDIR  (default: "" -> synthesis/outputs & synthesis/reports)
#
# Usage on VM (from repo root):
#   dc_shell -f synthesis/synth_dc.tcl | tee synthesis/reports/dc_synth.log
#   dc_shell -x "set CLK_PERIOD 2.0; set SYNTH_MODE fmax" -f synthesis/synth_dc.tcl
#   dc_shell -x "set CLK_PERIOD 10.0; set SYNTH_MODE low_power" -f synthesis/synth_dc.tcl
#===============================================================================

set SYNTH_SCRIPT_DIR [file dirname [file normalize [info script]]]
source [file join $SYNTH_SCRIPT_DIR ".." "scripts" "common_setup.tcl"]

if {![info exists CLK_PERIOD]} { set CLK_PERIOD 10.0 }
if {![info exists SYNTH_MODE]} { set SYNTH_MODE "balanced" }
if {![info exists SYNTH_DB]}   { set SYNTH_DB   $DB_SLOW }
if {![info exists OUT_SUBDIR]} { set OUT_SUBDIR "" }

if {$OUT_SUBDIR ne ""} {
    set OUT_DIR [file join $SYNTH_OUT $OUT_SUBDIR]
    set RPT_DIR [file join $SYNTH_RPT $OUT_SUBDIR]
} else {
    set OUT_DIR $SYNTH_OUT
    set RPT_DIR $SYNTH_RPT
}
file mkdir $OUT_DIR
file mkdir $RPT_DIR

#-------------------------------------------------------------------------------
# 1. Library & Tool Setup
#-------------------------------------------------------------------------------
set_app_var search_path    [list "." $LIB_NLDM_DIR $RTL_DIR]
set_app_var target_library [list $SYNTH_DB]
set_app_var link_library   [list "*" $SYNTH_DB]

# Enable SVF generation for Formality equivalence checking
set SVF_FILE [file join $OUT_DIR "${TOP_MODULE}.svf"]
set_svf $SVF_FILE

define_design_lib WORK -path [file join $SYNTH_WORK "dc_work"]

#-------------------------------------------------------------------------------
# 2. Read & Elaborate RTL
#-------------------------------------------------------------------------------
analyze -format verilog $RTL_FILES
elaborate $TOP_MODULE
current_design $TOP_MODULE

link
uniquify
set_fix_multiple_port_nets -all -buffer_constants

check_design > [file join $RPT_DIR "check_design.rpt"]

#-------------------------------------------------------------------------------
# 3. Apply Constraints (SDC) & Mode-Specific Optimization Directives
#-------------------------------------------------------------------------------
set ::CLK_PERIOD $CLK_PERIOD
source $CONSTR_FILE

if {$SYNTH_MODE eq "low_power"} {
    # Maximize power reduction: clock gating + dynamic/leakage minimization
    set_clock_gating_style \
        -sequential_cell latch \
        -positive_edge_logic {integrated} \
        -control_point before \
        -minimum_bitwidth 4
    set_max_dynamic_power 0
    set_max_leakage_power 0
    set_max_area 0
} elseif {$SYNTH_MODE eq "fmax"} {
    # Push maximum clock frequency without area constraint fighting speed
} else {
    # Balanced area/power/timing signoff
    set_max_area 0
}

#-------------------------------------------------------------------------------
# 4. Compile (Synthesis & Optimization)
#-------------------------------------------------------------------------------
if {$SYNTH_MODE eq "low_power"} {
    compile_ultra -gate_clock -no_autoungroup
} elseif {$SYNTH_MODE eq "fmax"} {
    compile_ultra
} else {
    compile_ultra -gate_clock -no_autoungroup
}

# Clean up net/instance names for Verilog netlist, SDF, and Formality
change_names -rules verilog -hierarchy

#-------------------------------------------------------------------------------
# 5. Export Reports & Synthesis Deliverables
#-------------------------------------------------------------------------------
report_timing -transition_time -nets -attributes -nosplit -max_paths 10 -delay_type max \
    > [file join $RPT_DIR "timing_setup.rpt"]
report_timing -transition_time -nets -attributes -nosplit -max_paths 10 -delay_type min \
    > [file join $RPT_DIR "timing_hold.rpt"]
report_area -hierarchy -nosplit \
    > [file join $RPT_DIR "area.rpt"]
report_power -hierarchy -analysis_effort high -nosplit \
    > [file join $RPT_DIR "power.rpt"]
report_qor \
    > [file join $RPT_DIR "qor.rpt"]
report_constraint -all_violators -nosplit \
    > [file join $RPT_DIR "constraints.rpt"]
report_reference -nosplit \
    > [file join $RPT_DIR "reference.rpt"]
report_clock_gating -nosplit \
    > [file join $RPT_DIR "clock_gating.rpt"]

write -format verilog -hierarchy -output [file join $OUT_DIR "${TOP_MODULE}_syn.v"]
write -format ddc     -hierarchy -output [file join $OUT_DIR "${TOP_MODULE}.ddc"]
write_sdf -version 2.1                   [file join $OUT_DIR "${TOP_MODULE}.sdf"]
write_sdc -nosplit                       [file join $OUT_DIR "${TOP_MODULE}_out.sdc"]

# Stop recording SVF
set_svf -off

puts "========================================================================="
puts " Synthesis Completed ($SYNTH_MODE | CLK_PERIOD = ${CLK_PERIOD} ns)"
puts " Outputs : $OUT_DIR"
puts " Reports : $RPT_DIR"
puts "========================================================================="

if {![info exists KEEP_DC_OPEN] || !$KEEP_DC_OPEN} {
    quit
}
