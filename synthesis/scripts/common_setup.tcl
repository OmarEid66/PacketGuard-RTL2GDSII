#===============================================================================
# File        : common_setup.tcl
# Project     : PacketGuard-RTL2GDSII
# Description : Shared path, RTL file list, and Nangate 45nm library setup
#               used by Design Compiler, Formality, and PrimeTime scripts.
#===============================================================================

# Resolve repository root regardless of working directory
set SCRIPT_DIR [file dirname [file normalize [info script]]]
set REPO_ROOT  [file normalize [file join $SCRIPT_DIR ".."]]

set TOP_MODULE "transceiver_top"

#-------------------------------------------------------------------------------
# Locate NangateOpenCellLibrary_PDKv1_3_v2010_12
#   Priority:
#     1) $env(NANGATE_ROOT)
#     2) <REPO_ROOT>/../standard_cell_libraries/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12
#     3) <REPO_ROOT>/../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12
#-------------------------------------------------------------------------------
if {[info exists ::env(NANGATE_ROOT)] && [file isdirectory $::env(NANGATE_ROOT)]} {
    set NANGATE_ROOT [file normalize $::env(NANGATE_ROOT)]
} else {
    set cand1 [file normalize [file join $REPO_ROOT ".." "standard_cell_libraries" "standard_cell_libraries" "NangateOpenCellLibrary_PDKv1_3_v2010_12"]]
    set cand2 [file normalize [file join $REPO_ROOT ".." "standard_cell_libraries" "NangateOpenCellLibrary_PDKv1_3_v2010_12"]]
    if {[file isdirectory $cand1]} {
        set NANGATE_ROOT $cand1
    } elseif {[file isdirectory $cand2]} {
        set NANGATE_ROOT $cand2
    } else {
        error "Could not locate NangateOpenCellLibrary_PDKv1_3_v2010_12. Set NANGATE_ROOT environment variable."
    }
}

set LIB_NLDM_DIR [file join $NANGATE_ROOT "lib" "Front_End" "Liberty" "NLDM"]
set SIM_VERILOG  [file join $NANGATE_ROOT "lib" "Front_End" "Verilog" "NangateOpenCellLibrary.v"]

# Nangate 45nm NLDM corner databases
set DB_TYP       [file join $LIB_NLDM_DIR "NangateOpenCellLibrary_tt1p1v25c.db"]
set DB_SLOW      [file join $LIB_NLDM_DIR "NangateOpenCellLibrary_ss0p95v125c.db"]
set DB_WORST_LOW [file join $LIB_NLDM_DIR "NangateOpenCellLibrary_ss0p95vn40c.db"]
set DB_FAST      [file join $LIB_NLDM_DIR "NangateOpenCellLibrary_ff1p25v0c.db"]
set DB_LOW_TEMP  [file join $LIB_NLDM_DIR "NangateOpenCellLibrary_ff1p25vn40c.db"]

foreach db_f [list $DB_TYP $DB_SLOW $DB_WORST_LOW $DB_FAST $DB_LOW_TEMP] {
    if {![file exists $db_f]} {
        error "Missing Nangate DB file: $db_f"
    }
}

#-------------------------------------------------------------------------------
# Project Directories & Bottom-Up Verilog-2001 RTL File List
#-------------------------------------------------------------------------------
set RTL_DIR      [file join $REPO_ROOT "rtl"]
set CONSTR_FILE  [file join $REPO_ROOT "constraints" "transceiver_top.sdc"]
set SYNTH_DIR    [file join $REPO_ROOT "synthesis"]
set SYNTH_OUT    [file join $SYNTH_DIR "outputs"]
set SYNTH_RPT    [file join $SYNTH_DIR "reports"]
set SYNTH_WORK   [file join $SYNTH_DIR "work"]

file mkdir $SYNTH_OUT
file mkdir $SYNTH_RPT
file mkdir $SYNTH_WORK

set RTL_FILES [list \
    [file join $RTL_DIR "tx"  "tx_parity_gen.v"] \
    [file join $RTL_DIR "tx"  "tx_ctrl.v"] \
    [file join $RTL_DIR "tx"  "tx.v"] \
    [file join $RTL_DIR "RX"  "parity_calc.v"] \
    [file join $RTL_DIR "RX"  "RX_controller.v"] \
    [file join $RTL_DIR "RX"  "RX.v"] \
    [file join $RTL_DIR "top" "transceiver_top.v"] \
]
