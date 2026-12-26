<div align="center">

# 🛡️ PacketGuard: RTL to GDSII

**An error-detecting Hamming (15,11) packet transceiver, taken from a MATLAB golden model to a signed-off 45 nm layout.**

![Technology](https://img.shields.io/badge/Technology-45nm%20Nangate%20%2F%20FreePDK45-1f6feb)
![RTL](https://img.shields.io/badge/RTL-Verilog--2001-8957e5)
![Fmax](https://img.shields.io/badge/Clock-719%20MHz-2ea043)
![DRC](https://img.shields.io/badge/DRC-0%20violations*-2ea043)
![LVS](https://img.shields.io/badge/LVS-CORRECT*-2ea043)
![Formal](https://img.shields.io/badge/Formality-passed-2ea043)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

<sub>* Physical verification was run with TAP cells stripped from the GDS. See <a href="#-known-limitations">Known limitations</a>.</sub>

<img src="physical_design/docs/Final.png" alt="Final routed layout in IC Compiler" width="800">

</div>

---

## 📌 Contents

[Overview](#-overview) · [Protocol](#-protocol) · [Architecture](#-architecture) · [Flow](#-design-flow) · [Verification](#-verification) · [Results](#-results) · [Layout](#-physical-design) · [Getting started](#-getting-started) · [Structure](#-repository-structure) · [Limitations](#-known-limitations)

## 🔍 Overview

PacketGuard frames an 11-bit payload behind a synchronization header, protects each word with 4 Hamming parity bits, and checks them on reception. It **detects all 1-bit and 2-bit errors** in a word. It does not correct them.

Built for the *ASIC Design and Automation* course at Ain Shams University, Faculty of Engineering, ECE Department (Fall 2026). The full specification is in [`docs/ASIC_Project.pdf`](docs/ASIC_Project.pdf).

## 📦 Protocol

Each word on the 15-bit link is a systematic codeword:

```
 14                                 4   3              0
┌─────────────────────────────────────┬──────────────────┐
│             DATA[10:0]              │      P[3:0]      │
└─────────────────────────────────────┴──────────────────┘
```

| Parity bit | XOR of data bits |
|:--:|:--|
| `P3` | D0, D1, D2, D4, D6, D7, D10 |
| `P2` | D2, D3, D4, D5, D7, D9, D10 |
| `P1` | D1, D2, D3, D4, D6, D8, D9 |
| `P0` | D0, D1, D2, D3, D5, D7, D8 |

A packet is two consecutive words. The idle link carries `15'h0000`.

| Word | Field | Data | Parity |
|:--:|:--|:--|:--|
| 0 | Header | `11'h7EB` | `4'hE` (full word `15'h7EBE`) |
| 1 | Payload | `tx_data_i[10:0]` | computed |

The receiver forms a syndrome `S = P_recomputed ^ P_received`. Any non-zero value raises `rx_error`.

## 🏗️ Architecture

<div align="center">
<img src="docs/Architecture/Top/Transceiver%20Top%20Architecture%20Schematic.png" alt="Top-level architecture" width="750">
</div>

| Module | Role |
|:--|:--|
| [`transceiver_top`](rtl/top/transceiver_top.v) | Integrates TX and RX |
| [`tx_ctrl`](rtl/tx/tx_ctrl.v) | 3-state framing FSM with registered outputs |
| [`tx_parity_gen`](rtl/tx/tx_parity_gen.v) | Parity generator with input gating to reduce switching |
| [`rx_controller`](rtl/RX/RX_controller.v) | 2-state FSM, header match and syndrome check |
| [`parity_gen`](rtl/RX/parity_calc.v) | Recomputes parity on the received data |

### Interface

| Signal | Dir | Width | Description |
|:--|:--:|:--:|:--|
| `clk` | in | 1 | System clock |
| `rst_n` | in | 1 | Asynchronous reset, active low |
| `tx_start` | in | 1 | Starts a packet |
| `tx_data_i` | in | 11 | Payload to send |
| `tx_busy` | out | 1 | High while transmitting |
| `tx_link_out` | out | 15 | Outgoing link |
| `rx_link_in` | in | 15 | Incoming link |
| `rx_data` | out | 11 | Received payload |
| `rx_valid` | out | 1 | Pulses for a clean header and for a clean payload |
| `rx_error` | out | 1 | Pulses when a parity check fails |

### Transmitter

<div align="center">
<img src="docs/Architecture/Tx/TX%20Module%20Architecture%20Schematic.png" alt="TX module architecture" width="700">
</div>

**TX state machine** (supports back-to-back packets)

<div align="center">
<img src="docs/Architecture/Tx/tx_fsm.png" alt="TX state machine" width="590">
</div>

> In the RTL, `Header` always moves to `Payload`, even if `tx_start` is low. Only reset interrupts a frame.

### Receiver

<div align="center">
<img src="docs/Architecture/Rx/Screenshot%202026-12-10%20175659.png" alt="RX module architecture" width="700">
</div>

**RX state machine** (a payload equal to `11'h7EB` cannot re-trigger framing)

<div align="center">
<img src="docs/Architecture/Rx/Screenshot%202026-12-10%20183005.png" alt="RX state machine" width="650">
</div>

## 🔄 Design flow

```mermaid
flowchart LR
    A[MATLAB<br/>golden model] --> B[Verilog RTL]
    B --> C[RTL simulation<br/>QuestaSim]
    C --> D[Synthesis<br/>Design Compiler]
    D --> E[Formality and<br/>multi-corner STA]
    E --> F[Place and route<br/>IC Compiler]
    F --> G[DRC and LVS<br/>Calibre]
    G --> H[GDSII]
```

| Stage | Tool |
|:--|:--|
| Reference model | MATLAB |
| Simulation | QuestaSim / VCS |
| Logic synthesis | Synopsys Design Compiler |
| Equivalence checking | Synopsys Formality |
| Static timing analysis | Synopsys PrimeTime |
| Place and route | Synopsys IC Compiler |
| Physical verification | Siemens (Mentor) Calibre |
| Library | NangateOpenCellLibrary PDKv1.3 (45 nm) |

## ✅ Verification

### MATLAB golden model

| Check | Result |
|:--|:--|
| Built-in `encode()` vs. spec XOR equations | 0 mismatches over 2,048 codewords |
| 1-bit error sweep | 30,720 / 30,720 detected |
| 2-bit error sweep | 215,040 / 215,040 detected |
| Randomized stress test | 200 packets, 0 mismatches |

MATLAB's `encode` places parity first, so the model reorders the bits to `{DATA, P}` before comparing.

<div align="center">
<img src="matlab/results/waveform_scenarios.png" alt="Golden model scenarios" width="700">
</div>

### RTL testbenches

Self-checking testbenches cover TX, RX and the top level, and compare against MATLAB-generated vectors in [`matlab/vectors/`](matlab/vectors). Scenarios include clean packets, 1-bit and 2-bit errors in header and payload, a payload equal to the header, and back-to-back packets.

### Formal equivalence

RTL matches both the synthesized and the post-layout netlist, with **76 / 76 compare points passing**.

## 📊 Results

### Synthesis

| Metric | Max performance | Low power |
|:--|--:|--:|
| Clock period | 1.39 ns (719 MHz) | 20 ns (50 MHz) |
| Corner | SS, 0.95 V, 125 °C | TT, 1.1 V, 25 °C |
| Cell area | 415.23 µm² | 364.95 µm² |
| Total power | 269.1 µW | 26.5 µW |
| Gated registers | 0 of 47 | 26 of 49 (55%) |

The two builds differ in both frequency and corner, so their power figures are not a like-for-like comparison.

### Multi-corner STA, pre-layout (1.39 ns)

| Corner | Setup WNS (ns) | Hold WNS (ns) | Status |
|:--|--:|--:|:--:|
| SS 0.95 V, 125 °C | 0.0008 | 0.0731 | ✅ |
| SS 0.95 V, −40 °C | 0.5907 | 0.0400 | ✅ |
| TT 1.1 V, 25 °C | 0.5539 | 0.0511 | ✅ |
| FF 1.25 V, 0 °C | 0.6459 | 0.0186 | ✅ |
| FF 1.25 V, −40 °C | 0.6757 | 0.0076 | ✅ |

### Pre-layout vs. post-layout PPA

| Metric | Pre-layout | Post-layout |
|:--|--:|--:|
| Target clock | 719 MHz | 719 MHz |
| Cell area | 415.23 µm² | 430.12 µm² |
| Total power | 269.1 µW (SS) | 374.4 µW (TT) |
| Setup / hold violations, 5 corners | None | None |

Post-layout power is a low-effort, vectorless estimate.

## 🧩 Physical design

| Parameter | Value |
|:--|:--|
| Core utilization | 65.3% (65% target) |
| Cell count | 192 (47 sequential) |
| Power rings | VDD and VSS on metal7 / metal8 |
| Tap cell spacing | 10 µm |
| Parasitics | TLU+ extraction, max and min SPEF |

| Floorplan | Placement |
|:--:|:--:|
| ![Floorplan](physical_design/docs/Floorplan.png) | ![Placement](physical_design/docs/Placement.png) |
| **Clock tree synthesis** | **Routing** |
| ![CTS](physical_design/docs/CTS.png) | ![Routing](physical_design/docs/Routing.png) |

### Signoff

| Check | Result |
|:--|:--|
| Calibre DRC | 137 rule checks, 0 results* |
| Calibre LVS | CORRECT* |
| Post-layout Formality | Passed |
| Post-layout STA | No setup or hold violations |

<sub>* Run on the TAP-stripped GDS.</sub>

## 🚀 Getting started

```bash
git clone https://github.com/OmarEid66/PacketGuard-RTL2GDSII.git
cd PacketGuard-RTL2GDSII
```

**Golden model** (in MATLAB, from the `matlab/` folder)

```matlab
run_packetguard_sim
```

**RTL simulation**

```bash
vsim -c -do scripts/sim_all_matlab.do
```

**Synthesis, STA, Formality and gate-level simulation**

```bash
export NANGATE_ROOT=/path/to/NangateOpenCellLibrary_PDKv1_3_v2010_12
bash scripts/run_part3_flow.sh
```

**Place and route:** run the numbered scripts in [`physical_design/scripts/`](physical_design/scripts) in order.

> Several physical design and signoff scripts contain absolute paths from the original machine. Update them before running. The Synopsys, Calibre and simulator licenses are not included, and neither is the standard cell library. GDSII files are excluded by `.gitignore`.

## 📁 Repository structure

```
PacketGuard-RTL2GDSII/
├── rtl/               # Verilog source (top, tx, RX)
├── verification/      # Testbenches and formal scripts
├── matlab/            # Golden model, vectors, results
├── constraints/       # SDC timing constraints
├── scripts/           # Flow automation
├── synthesis/         # DC scripts, netlists, reports
├── physical_design/   # ICC scripts, reports, signoff
├── final_output/      # Final netlist, SDC, SPEF, reports
└── docs/              # Specification and diagrams
```

## ⚠️ Known limitations

- **Detection only.** Some 3-bit error patterns produce a zero syndrome and pass unnoticed (minimum distance 3).
- **TAP cells in DRC/LVS.** TAP cells are removed from the GDS before Calibre runs, so the results do not verify the layout with its well taps.
- **Clock tree.** CTS inserted no buffers: `clk` drives all 47 flip-flops directly, and PrimeTime reports a max fanout violation on it (limit 16).
- **Thin margin.** Pre-layout setup slack at the slow, hot corner is under 1 ps.


## 📄 License

Released under the [MIT License](LICENSE).
