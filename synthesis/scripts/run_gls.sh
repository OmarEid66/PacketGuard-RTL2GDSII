#!/usr/bin/env bash
#===============================================================================
# Script      : run_gls.sh
# Project     : PacketGuard-RTL2GDSII
# Description : Runs delay-annotated Gate-Level Simulation (GLS) on the
#               synthesized transceiver_top netlist using SDF delays and
#               the MATLAB golden system vectors (top_tb.v).
#
# Usage on VM (from repo root):
#   bash scripts/run_gls.sh            # auto-detects vsim or vcs
#   bash scripts/run_gls.sh vsim       # force ModelSim/QuestaSim
#   bash scripts/run_gls.sh vcs        # force Synopsys VCS
#===============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

# Locate Nangate Verilog simulation library
if [ -n "${NANGATE_ROOT:-}" ] && [ -d "$NANGATE_ROOT" ]; then
    NG_ROOT="$NANGATE_ROOT"
elif [ -d "$REPO_ROOT/../standard_cell_libraries/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12" ]; then
    NG_ROOT="$REPO_ROOT/../standard_cell_libraries/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
elif [ -d "$REPO_ROOT/../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12" ]; then
    NG_ROOT="$REPO_ROOT/../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
else
    echo "ERROR: Could not find NangateOpenCellLibrary_PDKv1_3_v2010_12. Set NANGATE_ROOT."
    exit 1
fi

STD_CELL_V="$NG_ROOT/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
NETLIST="$REPO_ROOT/synthesis/outputs/transceiver_top_syn.v"
SDF_FILE="$REPO_ROOT/synthesis/outputs/transceiver_top.sdf"
TB_FILE="$REPO_ROOT/verification/top/top_tb.v"
VEC_FILE="$REPO_ROOT/matlab/vectors/system_vectors.hex"
GLS_DIR="$REPO_ROOT/synthesis/gls_work"
GLS_LOG="$REPO_ROOT/synthesis/reports/gls_sim.log"

if [ ! -f "$NETLIST" ] || [ ! -f "$SDF_FILE" ]; then
    echo "ERROR: Missing $NETLIST or $SDF_FILE. Run Design Compiler synthesis first."
    exit 1
fi

mkdir -p "$GLS_DIR" "$REPO_ROOT/synthesis/reports"

SIM_TOOL="${1:-auto}"
if [ "$SIM_TOOL" = "auto" ]; then
    if command -v vsim >/dev/null 2>&1; then
        SIM_TOOL="vsim"
    elif command -v vcs >/dev/null 2>&1; then
        SIM_TOOL="vcs"
    else
        echo "ERROR: Neither vsim nor vcs found in PATH."
        exit 1
    fi
fi

echo "================================================================="
echo " PacketGuard-RTL2GDSII : SDF-Annotated Gate-Level Simulation ($SIM_TOOL)"
echo " Netlist : $NETLIST"
echo " SDF     : $SDF_FILE"
echo "================================================================="

cd "$GLS_DIR"

if [ "$SIM_TOOL" = "vsim" ]; then
    rm -rf work
    vlib work
    vlog "$STD_CELL_V" "$NETLIST" "$TB_FILE"
    vsim -c -voptargs="+acc" \
        -sdfmax /top_tb/dut="$SDF_FILE" \
        +sdf_verbose \
        +VEC_FILE="$VEC_FILE" \
        -l "$GLS_LOG" \
        -do "run -all; quit -f" work.top_tb
elif [ "$SIM_TOOL" = "vcs" ]; then
    vcs -full64 -sverilog +v2k -timescale=1ns/1ps \
        -sdf max:top_tb.dut:"$SDF_FILE" \
        +sdfverbose \
        "$STD_CELL_V" "$NETLIST" "$TB_FILE" \
        -o simv_gls
    ./simv_gls +VEC_FILE="$VEC_FILE" | tee "$GLS_LOG"
else
    echo "ERROR: Unsupported simulator '$SIM_TOOL'. Use 'vsim' or 'vcs'."
    exit 1
fi

if grep -q "STATUS : TEST PASSED" "$GLS_LOG"; then
    echo "GLS PASSED (log saved to $GLS_LOG)"
else
    echo "ERROR: GLS did not report 'STATUS : TEST PASSED'. Check $GLS_LOG"
    exit 1
fi
