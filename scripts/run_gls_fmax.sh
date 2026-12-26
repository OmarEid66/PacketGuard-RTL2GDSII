#!/usr/bin/env bash

#===============================================================================
# Script      : run_gls_fmax.sh
# Project     : PacketGuard-RTL2GDSII
# Description : FMAX SDF-Annotated Gate-Level Simulation
#===============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$REPO_ROOT"

#===============================================================================
# 1. Nangate Standard Cell Library
#===============================================================================

if [ -n "${NANGATE_ROOT:-}" ] && [ -d "$NANGATE_ROOT" ]; then
    NG_ROOT="$NANGATE_ROOT"
elif [ -d "$REPO_ROOT/../standard_cell_libraries/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12" ]; then
    NG_ROOT="$REPO_ROOT/../standard_cell_libraries/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
elif [ -d "$REPO_ROOT/../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12" ]; then
    NG_ROOT="$REPO_ROOT/../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
else
    echo "ERROR: Nangate library not found."
    exit 1
fi

STD_CELL_V="$NG_ROOT/lib/Front_End/Verilog/NangateOpenCellLibrary.v"

#===============================================================================
# 2. FMAX Synthesis Files
#===============================================================================

NETLIST="$REPO_ROOT/synthesis/outputs/fmax/transceiver_top_syn.v"
SDF_FILE="$REPO_ROOT/synthesis/outputs/fmax/transceiver_top.sdf"

TB_FILE="$REPO_ROOT/verification/top/top_tb.v"
VEC_FILE="$REPO_ROOT/matlab/vectors/system_vectors.hex"

#===============================================================================
# 3. Dedicated FMAX GLS Directory
#===============================================================================

GLS_DIR="$REPO_ROOT/synthesis/gls/fmax"
GLS_LOG="$GLS_DIR/logs/gls_fmax.log"

mkdir -p "$GLS_DIR/work" "$GLS_DIR/logs"

#===============================================================================
# 4. Verify Required Files
#===============================================================================

for FILE in "$STD_CELL_V" "$NETLIST" "$SDF_FILE" "$TB_FILE" "$VEC_FILE"; do
    if [ ! -f "$FILE" ]; then
        echo "ERROR: Missing required file: $FILE"
        exit 1
    fi
done

#===============================================================================
# 5. Simulator Selection
#===============================================================================

SIM_TOOL="${1:-auto}"

if [ "$SIM_TOOL" = "auto" ]; then
    if command -v vsim >/dev/null 2>&1; then
        SIM_TOOL="vsim"
    elif command -v vcs >/dev/null 2>&1; then
        SIM_TOOL="vcs"
    else
        echo "ERROR: Neither QuestaSim nor VCS found."
        exit 1
    fi
fi

#===============================================================================
# 6. Display Configuration
#===============================================================================

echo "============================================================"
echo " PACKETGUARD - FMAX GATE-LEVEL SIMULATION"
echo "============================================================"
echo "Netlist   : $NETLIST"
echo "SDF       : $SDF_FILE"
echo "Testbench : $TB_FILE"
echo "Vectors   : $VEC_FILE"
echo "Simulator : $SIM_TOOL"
echo "GLS Dir   : $GLS_DIR"
echo "============================================================"

#===============================================================================
# 7. Run Simulation
#===============================================================================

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

    set +e
    ./simv_gls +VEC_FILE="$VEC_FILE" 2>&1 | tee "$GLS_LOG"
    SIM_STATUS=${PIPESTATUS[0]}
    set -e

    if [ "$SIM_STATUS" -ne 0 ]; then
        echo "ERROR: VCS simulation failed."
        exit 1
    fi

else
    echo "ERROR: Unsupported simulator '$SIM_TOOL'."
    exit 1
fi

#===============================================================================
# 8. Check Simulation Result
#===============================================================================

if grep -q "STATUS : TEST PASSED" "$GLS_LOG"; then
    echo "============================================================"
    echo " FMAX GLS PASSED"
    echo "============================================================"
else
    echo "ERROR: FMAX GLS did not report TEST PASSED."
    echo "Check: $GLS_LOG"
    exit 1
fi

