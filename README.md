# Open-Source Digital Design & VLSI Roadmap

![CI Basics](https://github.com/Francesco-Ilacqua/open-source-digital-design-roadmap/actions/workflows/ci-basics.yml/badge.svg)
![RTL Simulation CI](https://github.com/Francesco-Ilacqua/open-source-digital-design-roadmap/actions/workflows/rtl-simulation.yml/badge.svg)
![RTL Regression CI](https://github.com/Francesco-Ilacqua/open-source-digital-design-roadmap/actions/workflows/rtl-regression.yml/badge.svg)

A practical, step-by-step learning path to explore digital hardware design, simulation, verification, synthesis, and physical implementation using open-source tools.

The repository is organized into numbered stages, starting with basic RTL design and progressively moving towards ASIC and FPGA implementation.

## Objectives

The main goals of this repository are to:

- Learn Verilog and SystemVerilog.
- Simulate and verify digital designs using Cocotb.
- Understand RTL synthesis and logic optimization.
- Explore formal verification techniques.
- Learn static timing analysis.
- Understand the ASIC physical design flow.
- Generate and inspect GDSII layouts.
- Explore FPGA design and implementation.
- Build practical projects using open-source EDA tools.

## Repository Structure

```text
open-source-digital-design-roadmap/
│
├── 0.source_files/
│
├── 1.rtl_design_fundamentals/
│
├── 2.cocotb_simulation_verification/
│
├── 3.project_organization_automation/
│
├── 4.logic_synthesis/
│
├── 5.formal_verification/
│
├── 6.static_timing_analysis/
│
├── 7.physical_design/
│
├── 8.layout_physical_verification/
│
├── 9.fpga_design_implementation/
│
├── 10.advanced_digital_design_verification/
│
├── README.md
└── LICENSE
```

## Learning Roadmap

| Step | Topic | Main Tools |
|---|---|---|
| 0 | Source files and shared resources | Verilog, SystemVerilog |
| 1 | RTL Design Fundamentals | Icarus Verilog, GTKWave |
| 2 | Simulation and Verification | Cocotb, Icarus Verilog, GTKWave |
| 3 | Project Organization and Automation | GNU Make, Git, GitHub |
| 4 | Logic Synthesis | Yosys, ABC |
| 5 | Formal Verification | SymbiYosys, Z3, Boolector |
| 6 | Static Timing Analysis | OpenSTA |
| 7 | Physical Design | OpenROAD, OpenLane, LibreLane |
| 8 | Layout and Physical Verification | KLayout, Magic, Netgen |
| 9 | FPGA Design and Implementation | Yosys, nextpnr, openFPGALoader |
| 10 | Advanced Digital Design and Verification | SystemVerilog, Cocotb, Verilator |

## Main Development Flow

The roadmap follows the typical digital hardware development process:

```text
       RTL DESIGN
           |
           v
       SIMULATION
           |
           v
       VERIFICATION
           |
           v
        SYNTHESIS
           |
           v
   FORMAL VERIFICATION
           |
           v
    TIMING ANALYSIS
           |
           v
    PHYSICAL DESIGN
           |
           v
    LAYOUT GENERATION
           |
           v
         GDSII
```

Some stages can be performed iteratively or in parallel. For example, formal verification can be used before or after synthesis, while FPGA implementation follows a related but different physical implementation flow.

## Main Open-Source Tools

| Tool | Purpose |
|---|---|
| Icarus Verilog | RTL simulation |
| Verilator | Fast simulation and linting |
| Cocotb | Python-based hardware verification |
| GTKWave | Waveform visualization |
| Surfer | Waveform visualization |
| Yosys | RTL synthesis |
| ABC | Logic optimization and technology mapping |
| SymbiYosys | Formal verification |
| OpenSTA | Static timing analysis |
| OpenROAD | ASIC physical design |
| OpenLane / LibreLane | RTL-to-GDSII automation flows |
| KLayout | Layout inspection |
| Magic | Layout editing and physical verification |
| Netgen | LVS comparison |
| nextpnr | FPGA place and route |
| openFPGALoader | FPGA programming |
| OSS CAD Suite | Distribution of open-source digital design tools |

## How to Use This Repository

Each numbered directory represents a learning stage.

The recommended workflow is:

1. Start with the source files in `0.source_files`.
2. Follow the stages in numerical order.
3. Read the documentation and inspect the examples in each directory.
4. Run the provided simulations and scripts.
5. Modify the designs and experiment with different implementations.
6. Compare results and document what you learn.

Each stage may contain:

- RTL source files
- Python testbenches
- Makefiles and scripts
- Configuration files
- Simulation results
- Waveforms and screenshots
- Documentation and notes

## Learning by Doing

The repository is intended to evolve through practical exercises.

Initial projects will include:

- Counter
- Registers
- Shift registers
- Finite State Machines
- ALU
- FIFO
- UART
- SPI controller
- Simple processor

The same designs can be reused across multiple stages to understand how a hardware module evolves from RTL code into a synthesized netlist and, eventually, a physical implementation.

## Project Status

This repository is a work in progress.

Each stage will be developed incrementally, with practical examples and documented results.

## License

See the [LICENSE](LICENSE) file for licensing information.