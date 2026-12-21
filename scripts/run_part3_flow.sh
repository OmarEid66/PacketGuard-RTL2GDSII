#!/usr/bin/env bash
#===============================================================================
# Script      : run_part3_flow.sh
# Project     : PacketGuard-RTL2GDSII
# Description : Master Part III synthesis & verification automation script:
#                 1. Clock-period sweep for Fmax & minimum-power build (dc_shell)
#                 2. Multi-corner STA across 5 PVT corners (pt_shell / dc_shell)
#                 3. Formal equivalence verification (fm_shell)
#                 4. Delay-annotated Gate-Level Simulation (vsim / vcs)
#
# Usage on VM (from repo root):
#   bash scripts/run_part3_flow.sh
#===============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

mkdir -p synthesis/outputs synthesis/reports synthesis/work

echo "================================================================="
echo " [1/4] Design Compiler: Fmax Sweep, Signoff & Min-Power Synthesis"
echo "================================================================="
dc_shell -f synthesis/fmax_power_sweep.tcl | tee synthesis/reports/fmax_sweep.log

echo "================================================================="
echo " [2/4] Multi-Corner Static Timing Analysis (5 PVT Corners)"
echo "================================================================="
if command -v pt_shell >/dev/null 2>&1; then
    pt_shell -f synthesis/run_multicorner_sta.tcl | tee synthesis/reports/sta_multicorner.log
else
    dc_shell -f synthesis/run_multicorner_sta.tcl | tee synthesis/reports/sta_multicorner.log
fi

echo "================================================================="
echo " [3/4] Formality: RTL vs. Synthesized Netlist Equivalence Check"
echo "================================================================="
fm_shell -f scripts/formal_fm.tcl | tee synthesis/reports/formality.log

echo "================================================================="
echo " [4/4] Gate-Level Simulation with Annotated SDF Delays"
echo "================================================================="
bash scripts/run_gls.sh

echo "================================================================="
echo " PART III SYNTHESIS FLOW COMPLETED SUCCESSFULLY"
echo " Key summaries:"
echo "   - synthesis/reports/fmax_power_summary.txt"
echo "   - synthesis/reports/multicorner_summary.txt"
echo "   - synthesis/reports/formality_status.rpt"
echo "   - synthesis/reports/gls_sim.log"
echo "================================================================="
