#===============================================================================
# File        : transceiver_top.sdc
# Project     : PacketGuard-RTL2GDSII
# Description : Synopsys Design Constraints (SDC) for transceiver_top.
#               Supports parameterized CLK_PERIOD when sourced from DC/PT TCL
#               scripts, or defaults to 10.0 ns (100 MHz) when used standalone.
# Technology  : Nangate OpenCellLibrary 45nm (FreePDK45)
#===============================================================================

if {[info exists ::CLK_PERIOD]} {
    set CLK_PERIOD $::CLK_PERIOD
} elseif {![info exists CLK_PERIOD]} {
    set CLK_PERIOD 10.0
}

set CLK_NAME        "clk"
set CLK_UNCERTAINTY 0.15
set CLK_TRANSITION  0.08
set CLK_LATENCY     0.10

# Input / output external budget: 20% of clock period
set IN_DELAY_MAX    [expr {0.20 * $CLK_PERIOD}]
set IN_DELAY_MIN    [expr {0.05 * $CLK_PERIOD}]
set OUT_DELAY_MAX   [expr {0.20 * $CLK_PERIOD}]
set OUT_DELAY_MIN   [expr {0.05 * $CLK_PERIOD}]

#-------------------------------------------------------------------------------
# 1. Clock Definition
#-------------------------------------------------------------------------------
create_clock -name $CLK_NAME -period $CLK_PERIOD [get_ports clk]
set_clock_uncertainty -setup $CLK_UNCERTAINTY [get_clocks $CLK_NAME]
set_clock_uncertainty -hold  0.05             [get_clocks $CLK_NAME]
set_clock_transition         $CLK_TRANSITION  [get_clocks $CLK_NAME]
set_clock_latency            $CLK_LATENCY     [get_clocks $CLK_NAME]

# Do not buffer or touch clock network before CTS in P&R
set_dont_touch_network [get_clocks $CLK_NAME]
set_ideal_network      [get_ports clk]

#-------------------------------------------------------------------------------
# 2. Asynchronous Reset Constraint
#-------------------------------------------------------------------------------
set_false_path -from [get_ports rst_n]
set_ideal_network [get_ports rst_n]

#-------------------------------------------------------------------------------
# 3. I/O Timing Constraints
#-------------------------------------------------------------------------------
set sync_inputs [remove_from_collection [all_inputs] [get_ports {clk rst_n}]]

set_input_delay  -max $IN_DELAY_MAX  -clock $CLK_NAME $sync_inputs
set_input_delay  -min $IN_DELAY_MIN  -clock $CLK_NAME $sync_inputs

set_output_delay -max $OUT_DELAY_MAX -clock $CLK_NAME [all_outputs]
set_output_delay -min $OUT_DELAY_MIN -clock $CLK_NAME [all_outputs]

#-------------------------------------------------------------------------------
# 4. Environmental Constraints (Driving Cell, Transition, Output Load)
#-------------------------------------------------------------------------------
set_max_transition 0.25 [current_design]
set_max_fanout     16   [current_design]

# Unit-safe driving cell and output load (4x INV_X1 input pin capacitance)
if {[sizeof_collection [get_lib_cells */BUF_X4]] > 0} {
    set_driving_cell -lib_cell BUF_X4 -pin Z $sync_inputs
}
if {[sizeof_collection [get_lib_pins */INV_X1/A]] > 0} {
    set inv_cap [load_of [lindex [get_object_name [get_lib_pins */INV_X1/A]] 0]]
    set_load [expr {4.0 * $inv_cap}] [all_outputs]
}
