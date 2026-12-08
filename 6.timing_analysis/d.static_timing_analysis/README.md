# D. Static Timing Analysis with OpenSTA

## Overview

This exercise introduces **Static Timing Analysis (STA)** using OpenSTA and a standard-cell library.

The goal is to analyze the timing behavior of a synthesized sequential circuit, understand clock constraints, inspect register-to-register paths, and identify timing violations.

The design uses the Nangate45 standard-cell library, also used in the previous logic synthesis exercises.

## Objectives

- Understand the role of Static Timing Analysis.
- Prepare a technology-mapped netlist using Yosys.
- Understand basic SDC timing constraints.
- Load a Liberty library, a synthesized netlist, and SDC constraints into OpenSTA.
- Analyze register-to-register timing paths.
- Understand data arrival time, data required time, and slack.
- Observe the difference between timing MET and VIOLATED conditions.

## Project Structure

```text
d.static_timing_analysis/
├── README.md
├── constraints/
│   ├── critical_path_sequential.sdc
│   └── critical_path_fast.sdc
├── netlist/
│   └── critical_path_sequential_mapped.v
├── reports/
│   ├── synthesis.log
│   ├── sta_run.log
│   └── sta_fast.log
├── rtl/
│   └── critical_path_sequential.sv
└── scripts/
    ├── run_sta.tcl
    └── run_sta_fast.tcl
```

## 1. RTL Design

The design is implemented in:

`rtl/critical_path_sequential.sv`

It contains:

- Nine input registers.
- Three output registers.
- Three combinational logic paths.

The three logic paths are:

| Path | Logic |
|---|---|
| A | AND → OR |
| B | XOR → AND |
| C | OR → OR → AND |

All registers use a synchronous active-high reset.

The combinational logic is placed between input and output registers, allowing OpenSTA to analyze register-to-register timing paths.

## 2. Technology Mapping with Yosys

The RTL design is synthesized and mapped to Nangate45 standard cells.

The main synthesis steps are:

1. Read the SystemVerilog source.
2. Select the top-level module.
3. Synthesize the design.
4. Map flip-flops using `dfflibmap`.
5. Map combinational logic using ABC.
6. Generate statistics.
7. Export the mapped Verilog netlist.

The mapped netlist is saved as:

`netlist/critical_path_sequential_mapped.v`

### Synthesis Results

The resulting design contains:

| Cell | Count |
|---|---:|
| AND2_X1 | 1 |
| AOI21_X1 | 1 |
| DFF_X1 | 12 |
| INV_X1 | 11 |
| NOR2_X1 | 11 |
| NOR3_X1 | 2 |
| NOR4_X1 | 1 |
| **Total** | **39** |

Total mapped cell area: **74.48**

Sequential cell area: **54.264**, approximately 72.86% of the total.

The mapped design contains 12 flip-flops: nine input registers and three output registers.

## 3. Timing Constraints (SDC)

Timing constraints are defined using Synopsys Design Constraints (SDC).

Two constraint files are used.

### Normal clock constraints

File: `constraints/critical_path_sequential.sdc`

The main clock constraint is:

```tcl
create_clock -name core_clk -period 10.0 [get_ports clk]
```

This represents a 10 ns clock period, corresponding to 100 MHz.

Additional constraints include:

- Clock uncertainty: 0.2 ns.
- Input delay: 1.0 ns.
- Output delay: 1.0 ns.
- Output load: 5.0 fF.

### Aggressive clock constraints

File: `constraints/critical_path_fast.sdc`

The clock period is reduced to:

```tcl
create_clock -name core_clk -period 0.10 [get_ports clk]
```

This represents a 0.10 ns clock period, corresponding to 10 GHz.

The clock uncertainty is reduced to 0.02 ns, while input and output delays are set to 0.01 ns.

This configuration is intentionally aggressive and is used to demonstrate timing violations.

## 4. Static Timing Analysis with OpenSTA

OpenSTA reads three main inputs:

1. Nangate45 Liberty library.
2. Technology-mapped Verilog netlist.
3. SDC timing constraints.

The Tcl scripts are located in `scripts/`.

The normal analysis is executed with:

```bash
sta -exit 6.timing_analysis/d.static_timing_analysis/scripts/run_sta.tcl
```

The aggressive-clock analysis is executed with:

```bash
sta -exit 6.timing_analysis/d.static_timing_analysis/scripts/run_sta_fast.tcl
```

The register-to-register timing paths are selected using:

```tcl
report_checks \
    -from [all_registers -clock_pins] \
    -to [all_registers -data_pins] \
    -path_delay max \
    -format full_clock_expanded \
    -group_path_count 10
```

This command reports maximum-delay paths between register clock pins and register data pins.

## 5. Understanding the Timing Report

The most important timing parameters are:

| Parameter | Meaning |
|---|---|
| Data arrival time | Time required for data to reach the destination register |
| Data required time | Latest time at which data must arrive |
| Setup time | Minimum time data must be stable before the active clock edge |
| Clock uncertainty | Timing margin accounting for clock uncertainty |
| Slack | Difference between required time and arrival time |

The slack equation is:

\[
Slack = DataRequiredTime - DataArrivalTime
\]

Two possible outcomes exist:

- **MET:** Slack is positive or zero. The timing requirement is satisfied.
- **VIOLATED:** Slack is negative. The timing requirement is not satisfied.

## 6. Experimental Results

Three clock periods were analyzed.

| Clock period | Data arrival | Data required | Slack | Result |
|---:|---:|---:|---:|---|
| 10.0 ns | 0.13 ns | 9.76 ns | +9.63 ns | MET |
| 0.20 ns | 0.13 ns | 0.14 ns | +0.01 ns | MET |
| 0.10 ns | 0.13 ns | 0.04 ns | −0.09 ns | VIOLATED |

*Note: The 10 ns result shown here is representative of the analyzed path. The exact worst-path slack can vary depending on which path OpenSTA reports.*

### Normal clock: 10 ns

With a 10 ns clock period, the circuit has a large positive timing margin.

The analyzed register-to-register path meets the timing requirements.

### Aggressive clock: 0.10 ns

Reducing the clock period to 0.10 ns causes a timing violation.

The data arrives approximately 0.13 ns after the launching clock edge, while the destination register requires the data to arrive by 0.04 ns.

The resulting slack is:

\[
Slack = 0.04 - 0.13 = -0.09\ ns
\]

The path therefore violates the setup timing requirement by 90 ps.

### Intermediate clock: 0.20 ns

Increasing the clock period to 0.20 ns restores positive slack.

The resulting slack is only 0.01 ns, meaning the path meets timing with a very small margin.

## 7. Theoretical Minimum Clock Period

For the analyzed register-to-register path, the approximate minimum clock period is:

\[
T_{min} = T_{arrival} + T_{setup} + T_{uncertainty}
\]

Using the observed values:

\[
T_{min} = 0.13 + 0.04 + 0.02
\]

\[
T_{min} \approx 0.19\ ns
\]

The corresponding theoretical maximum frequency is:

\[
f_{max} = \frac{1}{T_{min}}
\]

\[
f_{max} \approx 5.26\ GHz
\]

This is an idealized estimate based on the analyzed timing path and current constraints. It does not represent a guaranteed operating frequency for a physically implemented circuit.

## 8. Conclusions

This exercise demonstrated how Static Timing Analysis evaluates whether a sequential circuit can operate within a specified clock period.

The main observations are:

- Yosys performs synthesis and technology mapping.
- OpenSTA analyzes timing using Liberty and SDC information.
- The clock period directly affects the available timing budget.
- Positive slack indicates that a timing path meets its requirement.
- Negative slack indicates a timing violation.
- A circuit that works correctly in RTL simulation may still fail timing requirements.

This exercise establishes the foundation for the next step: **timing optimization**, where the goal is to reduce critical-path delay and improve timing margins.