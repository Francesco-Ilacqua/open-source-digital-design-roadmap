# Stage 6 – Timing Analysis

## Overview

This stage introduces timing analysis in digital hardware design, from understanding cell delays in a Liberty library to performing Static Timing Analysis (STA) on a synthesized gate-level netlist.

The goal is to understand how logic depth, cell characteristics, clock constraints, and architectural choices affect circuit timing.

The exercises use the Nangate45 standard-cell library and the following open-source tools:

- **Yosys** – RTL synthesis and technology mapping.
- **OpenSTA** – Static Timing Analysis.
- **OSS CAD Suite** – Provides the formal and synthesis tools used throughout the roadmap.
- **GTKWave** – Waveform inspection when needed.

## Technology and library

The experiments use the Nangate45 typical Liberty library:

`/home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib`

The library is installed outside the repository. Its installation and tool configuration are documented separately.

Important library units:

- Time unit: `1ns`
- Capacitive load unit: `1fF`

## Exercises

### A. Timing Analysis Fundamentals

Study the basic concepts of digital timing analysis:

- Propagation delay.
- Input transition and output load.
- Cell delay tables in Liberty files.
- Combinational logic depth.
- Critical paths.

A Python script was developed to extract timing information from Liberty cell definitions and compare timing tables for standard cells such as `AND2_X1` and `OR2_X1`.

A combinational RTL example was also synthesized and mapped to Nangate45 cells to observe how Boolean expressions are implemented using real standard cells.

### B. Timing Constraints

Introduction to timing constraints using Synopsys Design Constraints (SDC).

Topics covered:

- `create_clock`
- `set_clock_uncertainty`
- `set_input_delay`
- `set_output_delay`
- `set_load`

The exercise demonstrates how timing requirements are communicated to an STA tool.

### C. Yosys Timing Preparation

Preparation of RTL designs for timing analysis.

The workflow includes:

1. Reading SystemVerilog RTL.
2. Checking hierarchy and design consistency.
3. Performing logic synthesis.
4. Mapping sequential and combinational logic to Nangate45 cells.
5. Exporting a gate-level Verilog netlist.

The resulting netlist is used as input to OpenSTA.

### D. Static Timing Analysis with OpenSTA

First complete STA experiment using a sequential design.

The workflow combines:

- A synthesized Nangate45 gate-level netlist.
- The Nangate45 Liberty library.
- An SDC timing constraint file.
- OpenSTA timing reports.

Two clock-period configurations were tested:

- A baseline clock period of `10ns`.
- A faster clock period of `0.10ns`, followed by `0.20ns`.

The experiment demonstrated how a design can pass timing at a relaxed clock period and fail when the clock period becomes too aggressive.

The theoretical minimum period estimated from the reported data arrival, setup time, and clock uncertainty was approximately `0.19ns`, corresponding to an idealized frequency of approximately `5.26GHz`.

This is an estimate based on the analyzed paths and constraints, not a physical implementation frequency guarantee.

### E. Timing Optimization

Investigation of different RTL and synthesis-level optimization strategies.

Experiments include:

- Boolean simplification.
- Standard-cell drive-strength selection.
- ABC mapping constraints.
- Pipeline insertion.
- Area and timing comparison.

The reference design and the pipelined design were synthesized and analyzed with the same Nangate45 library and timing constraints.

The experiments showed that reducing Boolean complexity or increasing cell drive strength does not automatically improve the final timing result.

Pipeline insertion reduced the logic depth of the selected path, but increased area and latency without improving the overall worst slack.

Detailed results are documented in `e.timing_optimization/README.md`.

### F. Physical Design Introduction

Planned next step.

This exercise will introduce the physical implementation flow using OpenROAD, including:

- Floorplanning.
- Placement.
- Clock-tree synthesis.
- Routing.
- Parasitic extraction.
- Post-route timing analysis.

The objective is to understand how physical effects influence timing beyond idealized synthesis and pre-layout STA.

## Main learning outcomes

After completing this stage, the project demonstrates practical experience with:

- Reading and interpreting Liberty timing information.
- Understanding clock and I/O constraints.
- Synthesizing RTL into a technology-mapped netlist.
- Running Static Timing Analysis with OpenSTA.
- Identifying register-to-register critical paths.
- Interpreting setup time, arrival time, required time, and slack.
- Comparing area and timing trade-offs.
- Evaluating the effects of RTL transformations and pipeline insertion.

## Important note

The timing values obtained in this stage are based on the Nangate45 typical library and the specified ideal-clock constraints.

They are useful for learning and comparing experiments under consistent conditions. They should not be interpreted as sign-off timing results from a physically implemented chip.
