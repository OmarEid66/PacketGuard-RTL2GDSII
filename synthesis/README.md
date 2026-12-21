# Part III: Logic Synthesis, Formal Verification, Multi-Corner STA & GLS

Target library: **Nangate 45nm OpenCellLibrary (`NangateOpenCellLibrary_PDKv1_3_v2010_12`)**

## Quick Run on Linux VM (Full Automated Flow)

From the repository root (`/home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII`):

```bash
bash scripts/run_part3_flow.sh
```

If `standard_cell_libraries` is located elsewhere, override `NANGATE_ROOT`:

```bash
export NANGATE_ROOT=/path/to/NangateOpenCellLibrary_PDKv1_3_v2010_12
bash scripts/run_part3_flow.sh
```

## Individual Steps

1. **Single Synthesis Run (`dc_shell`)**:
   ```bash
   dc_shell -f synthesis/synth_dc.tcl | tee synthesis/reports/dc_synth.log
   ```
   Optional overrides:
   ```bash
   dc_shell -x "set CLK_PERIOD 2.0; set SYNTH_MODE fmax" -f synthesis/synth_dc.tcl
   dc_shell -x "set CLK_PERIOD 20.0; set SYNTH_MODE low_power" -f synthesis/synth_dc.tcl
   ```

2. **Fmax & Minimum-Power Sweep (`dc_shell`)**:
   ```bash
   dc_shell -f synthesis/fmax_power_sweep.tcl | tee synthesis/reports/fmax_sweep.log
   ```
   Writes `synthesis/reports/fmax_power_summary.txt`, `synthesis/outputs/fmax/`, `synthesis/outputs/low_power/`, and the nominal `100 MHz` signoff netlist/SDF/DDC/SVF in `synthesis/outputs/`.

3. **Multi-Corner Timing Analysis (`pt_shell` or `dc_shell`)**:
   ```bash
   pt_shell -f synthesis/run_multicorner_sta.tcl | tee synthesis/reports/sta_multicorner.log
   ```
   Checks `ss0p95v125c`, `ss0p95vn40c`, `tt1p1v25c`, `ff1p25v0c`, and `ff1p25vn40c`, writing `synthesis/reports/multicorner_summary.txt`.

4. **Formal Verification (`fm_shell`)**:
   ```bash
   fm_shell -f scripts/formal_fm.tcl | tee synthesis/reports/formality.log
   ```

5. **Delay-Annotated Gate-Level Simulation (`vsim` or `vcs`)**:
   ```bash
   bash scripts/run_gls.sh
   ```

6. **Synthesized Schematic Screenshot (for Report)**:
   ```bash
   design_vision -f -x "read_ddc synthesis/outputs/transceiver_top.ddc"
   ```
