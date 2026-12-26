# \# PacketGuard — RTL-to-GDSII ASIC Design \& Physical Implementation

# 

# \\<p align="center">

# \&#x20; \\<img src="\[https://img.shields.io/badge/Project-Digital%20ASIC-blue?style=for-the-badge](https://img.shields.io/badge/Project-Digital%20ASIC-blue?style=for-the-badge)" alt="Digital ASIC">

# \&#x20; \\<img src="\[https://img.shields.io/badge/RTL-Verilog-orange?style=for-the-badge](https://img.shields.io/badge/RTL-Verilog-orange?style=for-the-badge)" alt="Verilog">

# \&#x20; \\<img src="\[https://img.shields.io/badge/Flow-RTL%20to%20GDSII-purple?style=for-the-badge](https://img.shields.io/badge/Flow-RTL%20to%20GDSII-purple?style=for-the-badge)" alt="RTL to GDSII">

# \&#x20; \\<img src="\[https://img.shields.io/badge/Physical%20Design-Place%20%26%20Route-success?style=for-the-badge](https://img.shields.io/badge/Physical%20Design-Place%20%26%20Route-success?style=for-the-badge)" alt="Place and Route">

# \\</p>

# 

# \\<p align="center">

# \&#x20; \\<strong>From Digital Architecture to Physical Silicon Layout\\</strong>

# \&#x20; \\<br>

# \&#x20; A complete digital ASIC design project covering RTL development, functional verification,

# \&#x20; synthesis, formal equivalence checking, and physical implementation.

# \\</p>

# 

# \---

# 

# \## Table of Contents

# 

# 1\. \[Project Overview](#-project-overview)

# 2\. \[Project Highlights](#-project-highlights)

# 3\. \[System Architecture](#-system-architecture)

# 4\. \[RTL Design](#-rtl-design)

# 5\. \[MATLAB Modeling](#-matlab-modeling)

# 6\. \[Verification Strategy](#-verification-strategy)

# 7\. \[Logic Synthesis](#-logic-synthesis)

# 8\. \[Formal Equivalence Checking](#-formal-equivalence-checking)

# 9\. \[Physical Design — Place and Route](#-physical-design--place-and-route)

# 10\. \[Timing, Area, and Power Analysis](#-timing-area-and-power-analysis)

# 11\. \[Final ASIC Deliverables](#-final-asic-deliverables)

# 12\. \[Technology and EDA Tools](#-technology-and-eda-tools)

# 13\. \[Repository Structure](#-repository-structure)

# 14\. \[Getting Started](#-getting-started)

# 15\. \[Future Improvements](#-future-improvements)

# 16\. \[Author](#-author)

# 

# \---

# 

# \# 🚀 Project Overview

# 

# \*\*PacketGuard\*\* is a digital ASIC design and implementation project that demonstrates the complete journey of a hardware design from RTL architecture to physical layout generation.

# 

# The project focuses on a communication-oriented transceiver architecture integrating transmitter (TX) and receiver (RX) subsystems with their associated control and datapath components.

# 

# The design is developed using Verilog RTL and supported by MATLAB-based modeling, verification infrastructure, and a structured ASIC implementation flow.

# 

# The project goes beyond RTL development by exploring the major stages required to transform a behavioral hardware description into a physical integrated-circuit layout.

# 

# The implementation flow covers:

# 

# \- Digital architecture and RTL development.

# \- Functional verification.

# \- MATLAB algorithmic modeling.

# \- Logic synthesis and technology mapping.

# \- Formal equivalence checking.

# \- Floorplanning and power planning.

# \- Standard-cell placement.

# \- Clock Tree Synthesis (CTS).

# \- Signal routing.

# \- Static Timing Analysis (STA).

# \- Physical verification workflows.

# \- Final GDSII generation.

# 

# The final repository contains RTL sources, implementation scripts, architecture diagrams, physical-design screenshots, reports, and generated implementation artifacts.

# 

# \## Design Flow

# 

# \\<p align="center">

# \&#x20; \\<img src="\[https://img.shields.io/badge/RTL%20Design-01-blue?style=flat-square](https://img.shields.io/badge/RTL%20Design-01-blue?style=flat-square)">

# \&#x20; \\<img src="\[https://img.shields.io/badge/Verification-02-blue?style=flat-square](https://img.shields.io/badge/Verification-02-blue?style=flat-square)">

# \&#x20; \\<img src="\[https://img.shields.io/badge/Synthesis-03-purple?style=flat-square](https://img.shields.io/badge/Synthesis-03-purple?style=flat-square)">

# \&#x20; \\<img src="\[https://img.shields.io/badge/Formality-04-purple?style=flat-square](https://img.shields.io/badge/Formality-04-purple?style=flat-square)">

# \&#x20; \\<img src="\[https://img.shields.io/badge/Physical%20Design-05-orange?style=flat-square](https://img.shields.io/badge/Physical%20Design-05-orange?style=flat-square)">

# \&#x20; \\<img src="\[https://img.shields.io/badge/GDSII-06-success?style=flat-square](https://img.shields.io/badge/GDSII-06-success?style=flat-square)">

# \\</p>

# 

# ```text

# &#x20;      System Architecture

# &#x20;               |

# &#x20;               v

# &#x20;         RTL Design

# &#x20;               |

# &#x20;               v

# &#x20;      Functional Verification

# &#x20;               |

# &#x20;               v

# &#x20;         RTL Synthesis

# &#x20;               |

# &#x20;               v

# &#x20;     Formal Equivalence Check

# &#x20;               |

# &#x20;               v

# &#x20;          Floorplanning

# &#x20;               |

# &#x20;               v

# &#x20;           Placement

# &#x20;               |

# &#x20;               v

# &#x20;    Clock Tree Synthesis (CTS)

# &#x20;               |

# &#x20;               v

# &#x20;            Routing

# &#x20;               |

# &#x20;               v

# &#x20;      Timing / Physical Checks

# &#x20;               |

# &#x20;               v

# &#x20;         GDSII Generation

# ```

# 

# \---

# 

# \# ✨ Project Highlights

# 

# \- Modular transmitter and receiver architecture.

# \- Dedicated control and datapath organization.

# \- Transmitter parity generation and receiver parity checking.

# \- MATLAB-based Hamming(15,11) encoding and decoding models.

# \- RTL verification infrastructure.

# \- Technology-mapped synthesis implementation.

# \- Formal equivalence checking using Synopsys Formality.

# \- Post-place-and-route formal verification infrastructure.

# \- Complete physical implementation scripts.

# \- Floorplanning, placement, CTS, and routing.

# \- Multi-corner timing analysis infrastructure.

# \- Area and power reporting.

# \- Final GDSII and other physical implementation deliverables.

# \- Architecture and physical-design visualization.

# 

# \---

# 

# \# 🏗️ System Architecture

# 

# The PacketGuard design is organized around a top-level transceiver module that integrates transmitter and receiver functionality.

# 

# \## 1. Top-Level Transceiver Architecture

# 

# The `transceiver\_top` module integrates the TX and RX subsystems.

# 

# \\<p align="center">

# \&#x20; \\<img src="docs/Architecture/Top/Transceiver%20Top%20Architecture%20Schematic.png"

# \&#x20;      alt="Transceiver Top Architecture"

# \&#x20;      width="950">

# \\</p>

# 

# \*Figure 1 — PacketGuard top-level transceiver architecture.\*

# 

# \## 2. Transmitter Architecture

# 

# The transmitter subsystem is responsible for preparing and transmitting data through its associated datapath and control logic.

# 

# Its architecture includes:

# 

# \- Transmitter datapath.

# \- Transmitter control unit.

# \- Parity-generation logic.

# \- Data and control interfaces.

# 

# \\<p align="center">

# \&#x20; \\<img src="docs/Architecture/Tx/TX%20Module%20Architecture%20Schematic.png"

# \&#x20;      alt="Transmitter Module Architecture"

# \&#x20;      width="950">

# \\</p>

# 

# \*Figure 2 — Transmitter module architecture.\*

# 

# \### Transmitter Finite State Machine

# 

# The transmitter FSM controls the sequencing and operation of the transmitter.

# 

# \\<p align="center">

# \&#x20; \\<img src="docs/Architecture/Tx/TX%20Module%20FSM%20Schematic.png"

# \&#x20;      alt="Transmitter FSM"

# \&#x20;      width="850">

# \\</p>

# 

# \*Figure 3 — Transmitter finite state machine.\*

# 

# \## 3. Receiver Architecture

# 

# The receiver subsystem handles incoming data and its associated control and parity-processing operations.

# 

# The following diagrams document the receiver architecture and its internal design organization.

# 

# \\<p align="center">

# \&#x20; \\<img src="docs/Architecture/Rx/Screenshot%202026-12-10%20175659.png"

# \&#x20;      alt="Receiver Architecture Diagram 1"

# \&#x20;      width="950">

# \\</p>

# 

# \*Figure 4 — Receiver architecture.\*

# 

# \\<p align="center">

# \&#x20; \\<img src="docs/Architecture/Rx/Screenshot%202026-12-10%20183005.png"

# \&#x20;      alt="Receiver Architecture Diagram 2"

# \&#x20;      width="950">

# \\</p>

# 

# \*Figure 5 — Receiver architecture details.\*

# 

# \---

# 

# \# 💻 RTL Design

# 

# The hardware architecture is implemented using Verilog RTL.

# 

# The design follows a modular organization to separate datapath functionality, control logic, and top-level integration.

# 

# The major design components include:

# 

# | Design Component    | Description                             |

# | ------------------- | --------------------------------------- |

# | `transceiver\_top`   | Integrates the transmitter and receiver |

# | Transmitter         | Handles the transmit datapath           |

# | TX Controller       | Controls transmitter operation          |

# | TX Parity Generator | Generates parity information            |

# | Receiver            | Handles the receive datapath            |

# | RX Controller       | Coordinates receiver operation          |

# | Parity Calculator   | Performs receiver parity calculations   |

# 

# The RTL source files are maintained under the `rtl/` directory.

# 

# \---

# 

# \# 🧮 MATLAB Modeling

# 

# MATLAB is used to develop algorithmic reference models supporting the communication and error-control aspects of the project.

# 

# The modeling work includes:

# 

# \- Hamming(15,11) encoding.

# \- Hamming(15,11) decoding.

# \- Error-injection modeling.

# \- Transmitter and receiver behavioral modeling.

# \- Test-vector generation.

# \- Reference-model development.

# 

# These models provide an algorithmic reference for studying the encoding, decoding, and error-handling functionality.

# 

# The MATLAB-related project files are maintained under the `matlab/` directory.

# 

# \---

# 

# \# 🧪 Verification Strategy

# 

# Verification is an essential part of the PacketGuard development flow.

# 

# The repository separates verification infrastructure from synthesizable RTL to maintain a clear distinction between design implementation and verification activities.

# 

# The project includes dedicated verification directories and scripts.

# 

# The verification environment addresses:

# 

# \- Transmitter functionality.

# \- Receiver functionality.

# \- Top-level integration.

# \- Simulation-based verification.

# \- Gate-level simulation infrastructure.

# \- Formal equivalence checking.

# 

# Verification scripts and supporting infrastructure are organized under:

# 

# ```text

# verification/

# ```

# 

# \---

# 

# \# ⚙️ Logic Synthesis

# 

# The synthesis stage transforms the RTL description into a technology-mapped gate-level implementation.

# 

# The project includes synthesis scripts, reports, and architecture visualization.

# 

# \### Synthesis Architecture

# 

# \\<p align="center">

# \&#x20; \\<img src="synthesis/docs/TOP\_Schema.png"

# \&#x20;      alt="Top-Level Synthesis Schema"

# \&#x20;      width="950">

# \\</p>

# 

# \*Figure 6 — Top-level synthesis architecture.\*

# 

# \### Flattened Synthesis Architecture

# 

# \\<p align="center">

# \&#x20; \\<img src="synthesis/docs/Top\_Flatten\_Schema.png"

# \&#x20;      alt="Flattened Synthesis Schema"

# \&#x20;      width="950">

# \\</p>

# 

# \*Figure 7 — Flattened synthesis architecture.\*

# 

# \### Synthesis Scripts

# 

# | Script                              | Description                  |

# | ----------------------------------- | ---------------------------- |

# | `synthesis/synth\_dc.tcl`            | Main synthesis script        |

# | `synthesis/fmax\_power\_sweep.tcl`    | Fmax and power sweep flow    |

# | `synthesis/run\_multicorner\_sta.tcl` | Multi-corner timing analysis |

# 

# \### Synthesis Reports

# 

# The repository contains synthesis reports for:

# 

# \- Area.

# \- Timing.

# \- Power.

# \- Design checks.

# \- Clock gating.

# \- Constraints.

# \- Quality of Results (QoR).

# \- Multi-corner analysis.

# 

# Explore:

# 

# ```text

# synthesis/reports/

# ```

# 

# \---

# 

# \# 🔍 Formal Equivalence Checking

# 

# Formal equivalence checking is incorporated into the project to compare reference and implementation designs.

# 

# The project includes Formality infrastructure at both synthesis and post-physical-design stages.

# 

# The purpose of this stage is to investigate whether the implementation preserves the logical behavior of the reference design.

# 

# \## 1. Post-Synthesis Formality

# 

# The synthesis Formality environment contains scripts and reports for equivalence analysis.

# 

# \\<p align="center">

# \&#x20; \\<img src="synthesis/reports/formality/docs/Screenshot.png"

# \&#x20;      alt="Post-Synthesis Formality Screenshot"

# \&#x20;      width="950">

# \\</p>

# 

# \*Figure 8 — Post-synthesis Formality environment.\*

# 

# Available reports include:

# 

# ```text

# synthesis/reports/formality/

# ├── formality\_aborted.rpt

# ├── formality\_failing.rpt

# ├── formality\_matched.rpt

# ├── formality\_passing.rpt

# ├── formality\_status.rpt

# └── formality\_unmatched.rpt

# ```

# 

# \## 2. Post-PnR Formality

# 

# Formal equivalence checking is also included after physical implementation.

# 

# \\<p align="center">

# \&#x20; \\<img src="physical\_design/signoff/fm/docs/post\_PnR\_Formality.png"

# \&#x20;      alt="Post-PnR Formality Screenshot"

# \&#x20;      width="950">

# \\</p>

# 

# \*Figure 9 — Post-place-and-route Formality environment.\*

# 

# The post-PnR Formality infrastructure includes:

# 

# | File               | Description                 |

# | ------------------ | --------------------------- |

# | `run\_fm.tcl`       | Formality execution script  |

# | `verification.rpt` | Verification summary        |

# | `failing.rpt`      | Failing-point information   |

# | `unmatched.rpt`    | Unmatched-point information |

# 

# Location:

# 

# ```text

# physical\_design/signoff/fm/

# ```

# 

# The individual Formality reports should be consulted for the status of each equivalence run.

# 

# \---

# 

# \# 🏭 Physical Design — Place and Route

# 

# The physical-design stage transforms the synthesized netlist into a physical implementation.

# 

# The project includes scripts and visual documentation covering the major physical implementation stages.

# 

# The implementation flow includes:

# 

# 1\. Design import.

# 2\. Floorplanning.

# 3\. Power planning.

# 4\. Standard-cell placement.

# 5\. Clock Tree Synthesis.

# 6\. Routing.

# 7\. Physical-design checks.

# 8\. GDSII export.

# 

# \## 1. Floorplanning

# 

# Floorplanning establishes the physical design area and initial organization of the implementation.

# 

# \\<p align="center">

# \&#x20; \\<img src="physical\_design/docs/Floorplan.png"

# \&#x20;      alt="ASIC Floorplanning"

# \&#x20;      width="1000">

# \\</p>

# 

# \*Figure 10 — Floorplanning stage.\*

# 

# \## 2. Standard-Cell Placement

# 

# The placement stage organizes standard cells within the floorplan while considering physical and timing constraints.

# 

# \\<p align="center">

# \&#x20; \\<img src="physical\_design/docs/Placement.png"

# \&#x20;      alt="Standard Cell Placement"

# \&#x20;      width="1000">

# \\</p>

# 

# \*Figure 11 — Standard-cell placement.\*

# 

# \## 3. Clock Tree Synthesis (CTS)

# 

# Clock Tree Synthesis builds the clock distribution network and addresses clock-related implementation requirements.

# 

# \\<p align="center">

# \&#x20; \\<img src="physical\_design/docs/CTS.png"

# \&#x20;      alt="Clock Tree Synthesis"

# \&#x20;      width="1000">

# \\</p>

# 

# \*Figure 12 — Clock Tree Synthesis.\*

# 

# \## 4. Routing

# 

# The routing stage creates the physical interconnections between standard cells and design components.

# 

# \\<p align="center">

# \&#x20; \\<img src="physical\_design/docs/Routing.png"

# \&#x20;      alt="ASIC Routing"

# \&#x20;      width="1000">

# \\</p>

# 

# \*Figure 13 — Routing stage.\*

# 

# \## 5. Final Physical Layout

# 

# The final physical-design visualization represents the completed layout stage captured in the project documentation.

# 

# \\<p align="center">

# \&#x20; \\<img src="physical\_design/docs/Final.png"

# \&#x20;      alt="Final Physical Layout"

# \&#x20;      width="1000">

# \\</p>

# 

# \*Figure 14 — Final physical layout.\*

# 

# \---

# 

# \# 📊 Timing, Area, and Power Analysis

# 

# Timing, area, and power are important implementation metrics throughout the ASIC design flow.

# 

# The repository contains reports generated at different implementation stages.

# 

# \## Timing Analysis

# 

# Timing reports are organized across synthesis and physical-design stages.

# 

# The project includes multi-corner analysis infrastructure covering:

# 

# \- Fast process corner.

# \- Slow process corner.

# \- Typical process corner.

# \- Different voltage and temperature conditions.

# \- Setup timing analysis.

# \- Hold timing analysis.

# 

# Relevant directories:

# 

# ```text

# synthesis/reports/multicorner/

# physical\_design/reports/

# physical\_design/signoff/sta\_hold/

# clock\_reports/

# timingReports/

# ```

# 

# \## Area Analysis

# 

# Area reports are available for different implementation stages.

# 

# ```text

# synthesis/reports/

# physical\_design/reports/floorplan/

# physical\_design/reports/placement/

# physical\_design/reports/final/

# ```

# 

# \## Power Analysis

# 

# Power reports are maintained in the synthesis and physical-design report directories.

# 

# ```text

# synthesis/reports/Fmax/power.rpt

# synthesis/reports/low\_power/power.rpt

# physical\_design/reports/final/post\_pnr\_power.rpt

# ```

# 

# The numerical results should be taken directly from the corresponding reports and interpreted according to their associated implementation stage and constraints.

# 

# \---

# 

# \# 📦 Final ASIC Deliverables

# 

# The project contains generated implementation artifacts under:

# 

# ```text

# physical\_design/outputs/final/

# ```

# 

# The final implementation directory includes physical-design deliverables such as:

# 

# | Format         | Description                     |

# | -------------- | ------------------------------- |

# | GDSII (`.gds`) | Physical layout database        |

# | DEF (`.def`)   | Design Exchange Format          |

# | Verilog (`.v`) | Implementation netlist          |

# | SPEF (`.spef`) | Extracted parasitic information |

# | SDF (`.sdf`)   | Standard Delay Format           |

# | SDC (`.sdc`)   | Timing constraints              |

# 

# Additional reports and signoff-related artifacts are organized under:

# 

# ```text

# physical\_design/reports/

# physical\_design/signoff/

# ```

# 

# The repository also contains supporting implementation scripts, logs, and archived project artifacts.

# 

# \*\*Note:\*\* Generated layout files and verification infrastructure are project deliverables. Their presence does not independently establish foundry-ready signoff. Consult the corresponding DRC, LVS, timing, and Formality reports for the status of each run.

# 

# \---

# 

# \# 🛠️ Technology and EDA Tools

# 

# \## Technology

# 

# | Parameter             | Description                        |

# | --------------------- | ---------------------------------- |

# | Design Type           | Digital ASIC                       |

# | RTL Language          | Verilog                            |

# | Standard-Cell Library | Nangate Open Cell Library          |

# | Physical Design       | Standard-cell-based implementation |

# | Layout Format         | GDSII                              |

# | Design Flow           | RTL-to-GDSII                       |

# 

# \## EDA Tools and Environments

# 

# The project uses an ASIC-oriented EDA environment, including:

# 

# | Tool / Environment       | Application                                |

# | ------------------------ | ------------------------------------------ |

# | Synopsys Design Compiler | RTL synthesis                              |

# | Synopsys IC Compiler     | Physical implementation                    |

# | Synopsys Formality       | Formal equivalence checking                |

# | Synopsys VCS             | Simulation and gate-level verification     |

# | Siemens Calibre          | Physical verification workflows            |

# | MATLAB                   | Algorithmic modeling and reference vectors |

# 

# Actual tool availability, licenses, technology libraries, and environment configuration are required to reproduce the complete flow.

# 

# \---

# 

# \# 📁 Repository Structure

# 

# The repository is organized into separate directories for design, verification, modeling, synthesis, and physical implementation.

# 

# ```text

# PacketGuard-RTL2GDSII/

# │

# ├── rtl/

# │   ├── TX/

# │   ├── RX/

# │   └── ...

# │

# ├── verification/

# │   └── scripts/

# │

# ├── matlab/

# │

# ├── constraints/

# │

# ├── synthesis/

# │   ├── scripts/

# │   ├── docs/

# │   ├── outputs/

# │   └── reports/

# │       ├── Fmax/

# │       ├── low\_power/

# │       ├── multicorner/

# │       ├── formality/

# │       └── Single Synthesis Run/

# │

# ├── physical\_design/

# │   ├── archive/

# │   ├── docs/

# │   ├── inputs/

# │   ├── logs/

# │   ├── outputs/

# │   │   └── final/

# │   ├── reports/

# │   │   ├── cts/

# │   │   ├── final/

# │   │   ├── floorplan/

# │   │   ├── placement/

# │   │   └── routing/

# │   ├── scripts/

# │   ├── signoff/

# │   │   ├── fm/

# │   │   └── sta\_hold/

# │   └── submission\_hold/

# │

# ├── docs/

# │   ├── ASIC\_Project.pdf

# │   └── Architecture/

# │       ├── Top/

# │       ├── Tx/

# │       └── Rx/

# │

# ├── scripts/

# │

# ├── archive/

# │

# ├── clock\_reports/

# │

# ├── timingReports/

# │

# └── README.md

# ```

# 

# \*This is a high-level overview. Some individual source files, generated artifacts, and supporting directories are omitted for readability.\*

# 

# \---

# 

# \# 🚀 Getting Started

# 

# \## 1. Clone the Repository

# 

# ```bash

# git clone -b final-rtl-to-gdsii https://github.com/OmarEid66/PacketGuard-RTL2GDSII.git

# ```

# 

# \## 2. Navigate to the Project

# 

# ```bash

# cd PacketGuard-RTL2GDSII

# ```

# 

# \## 3. Explore the Project

# 

# ```bash

# ls rtl/

# ls verification/

# ls matlab/

# ls synthesis/

# ls physical\_design/

# ```

# 

# \## 4. Explore the Implementation Scripts

# 

# Synthesis scripts:

# 

# ```text

# synthesis/

# ```

# 

# Physical-design scripts:

# 

# ```text

# physical\_design/scripts/

# ```

# 

# The physical-design flow is organized into Tcl scripts for the different implementation stages.

# 

# Reproducing the complete ASIC flow requires the appropriate EDA software, valid licenses, technology libraries, and configured tool environments.

# 

# \---

# 

# \# 🔭 Future Improvements

# 

# Potential future extensions include:

# 

# \- Further optimization of post-route timing.

# \- Area and power optimization.

# \- Expanded automated RTL regression testing.

# \- More comprehensive gate-level simulation.

# \- Automated PPA summary generation.

# \- Improved reproducibility through unified flow scripts.

# \- Additional physical verification and signoff automation.

# \- Enhanced documentation of implementation results.

# 

# \---

# 

# \# 👨‍💻 Author

# 

# \*\*Omar Eid\*\*

# 

# Computer and Systems Engineering

# Faculty of Engineering — Ain Shams University

# 

# Areas of interest:

# 

# \- Digital IC Design.

# \- RTL Design and Verification.

# \- ASIC Synthesis.

# \- Formal Verification.

# \- Physical Design and Implementation.

# 

# \---

# 

# \\<p align="center">   \\<strong>PacketGuard — From RTL to GDSII.\\</strong>   \\<br>   \\<em>Design. Verify. Synthesize. Implement.\\</em> \\</p>



