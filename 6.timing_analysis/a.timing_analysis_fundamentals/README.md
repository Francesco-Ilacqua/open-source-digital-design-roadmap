# A. Timing Analysis Fundamentals

## Overview

This exercise introduces the fundamental concepts of digital timing analysis.

The goal is to understand how propagation delays affect digital circuits, how standard-cell libraries describe timing information, and why timing analysis is essential for reliable digital design.

The exercise uses the Nangate45 standard-cell library and Python scripts to inspect timing information stored in Liberty format.

## Objectives

- Understand propagation delay in digital circuits.
- Understand the difference between combinational and sequential timing paths.
- Introduce setup time and clock-to-Q delay.
- Understand the role of standard-cell libraries.
- Inspect timing information in Liberty files.
- Extract cell timing tables using Python.
- Compare the delay characteristics of different standard cells.
- Understand the concept of a critical path.

## Project Structure

```text
a.timing_analysis_fundamentals/
├── README.md
├── netlist/
│   └── critical_path_demo_mapped.v
├── reports/
│   └── synthesis.log
├── rtl/
│   └── critical_path_demo.sv
└── scripts/
    └── extract_timing.py
```

## 1. What Is Timing Analysis?

Timing analysis evaluates how long signals take to propagate through a digital circuit.

A digital design may be functionally correct but still fail to operate at the required clock frequency if its signals arrive too late.

Timing analysis helps determine whether the circuit can satisfy its timing requirements.

The main quantities include:

- Propagation delay.
- Clock-to-Q delay.
- Setup time.
- Hold time.
- Signal transition time (slew).
- Clock period.
- Slack.

## 2. Propagation Delay

Propagation delay is the time required for a signal to propagate through a logic cell.

For example, consider:

```systemverilog
assign y = (a & b) | c;
```

The output depends on an AND operation followed by an OR operation.

The total propagation delay depends on the delays of the cells implementing the logic, their input transition times, and their output loads.

For a simple combinational path:

\[
T_{path} = T_{gate1} + T_{gate2} + \cdots + T_{gateN}
\]

A path containing more logic stages generally has greater delay, although the actual delay also depends on the type and electrical characteristics of each cell.

## 3. Sequential Timing Concepts

Sequential circuits use registers or flip-flops to store data.

Two important timing parameters are:

### Clock-to-Q delay

The time between the active clock edge and the corresponding change at the flip-flop output.

### Setup time

The minimum time that input data must remain stable before the active clock edge.

For a simplified register-to-register path:

\[
T_{clock} \geq T_{clk\rightarrow Q} + T_{comb} + T_{setup}
\]

This equation assumes an ideal clock with no skew or uncertainty.

In a real timing analysis, additional clock and interconnect effects must also be considered.

## 4. Liberty Standard-Cell Library

Standard-cell libraries describe the electrical and timing characteristics of logic cells.

The Nangate45 library used in this exercise is:

`NangateOpenCellLibrary_typical.lib`

Location:

```text
/home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib
```

A Liberty file contains information about:

- Cell names.
- Input and output pins.
- Boolean functions.
- Cell area.
- Timing arcs.
- Propagation delays.
- Transition times.
- Input capacitances.
- Timing constraints for sequential cells.

### Library Units

The Nangate45 library specifies:

```liberty
time_unit : "1ns";
capacitive_load_unit (1,ff);
```

Therefore:

- Timing values are expressed in nanoseconds.
- Capacitance values are expressed in femtofarads.

## 5. Timing Tables

Standard-cell timing is characterized using lookup tables.

These tables describe how cell delay changes depending on:

- Input transition time.
- Output load capacitance.

For example, the timing information of `AND2_X1` includes tables such as:

- `cell_rise`
- `cell_fall`

The table axes are commonly described by:

| Index | Meaning |
|---|---|
| `index_1` | Input transition time |
| `index_2` | Output load capacitance |
| `values` | Characterized cell delay |

The delay is therefore not a single constant value.

It depends on the electrical conditions of the cell.

## 6. Python Timing Extraction

A Python script is used to inspect Liberty timing information:

`scripts/extract_timing.py`

The script uses Python's standard library to extract timing tables from the Nangate45 Liberty file.

It analyzes the timing information of selected standard cells, including:

- `AND2_X1`
- `OR2_X1`

The extracted information is used to compare cell delays under different input transition and output load conditions.

The script also analyzes minimum, maximum, and average delay values for the extracted timing tables.

### Example Comparison

For the first input-transition row of the `cell_fall` tables, the following values were obtained:

| Output load (fF) | AND2_X1 (ps) | OR2_X1 (ps) |
|---:|---:|---:|
| 0.3656 | 21.78 | 38.32 |
| 1.8930 | 25.32 | 42.76 |
| 3.7861 | 28.82 | 47.19 |

In these operating conditions, `AND2_X1` has a lower falling propagation delay than `OR2_X1`.

This comparison illustrates why the actual cell timing data matters when evaluating a logic path.

## 7. Critical Path Concept

The critical path is the timing path with the smallest timing margin or, in a simplified combinational analysis, the greatest propagation delay.

The longest-delay path often determines the maximum operating frequency of a synchronous circuit.

A design with several logic paths may have different delays depending on:

- Number of logic stages.
- Selected standard cells.
- Input transition times.
- Output capacitances.
- Interconnect parasitics.

A critical path must be identified through timing analysis rather than simply counting logic gates.

## 8. RTL Critical Path Demonstration

The RTL demonstration is implemented in:

`rtl/critical_path_demo.sv`

It contains three combinational paths:

| Path | Logic |
|---|---|
| A | AND → OR |
| B | XOR → AND |
| C | OR → OR → AND |

The design is synthesized and mapped to Nangate45 standard cells using Yosys.

The mapped netlist is saved in:

`netlist/critical_path_demo_mapped.v`

The synthesis report is saved in:

`reports/synthesis.log`

### Synthesis Results

The mapped design contains seven standard cells:

| Cell | Count |
|---|---:|
| AOI21_X1 | 2 |
| INV_X1 | 2 |
| NOR2_X1 | 1 |
| NOR3_X1 | 1 |
| OAI21_X1 | 1 |
| **Total** | **7** |

Total mapped cell area: **6.118**

Yosys and ABC optimize the original Boolean expressions and map them to available standard cells.

As a result, the mapped implementation does not necessarily preserve the original RTL gate structure.

For example, an XOR expression may be implemented using more complex compound gates rather than a dedicated XOR cell.

## 9. Important Observations

This exercise demonstrates several important principles:

- Cell delays depend on input transition and output load.
- Different standard cells have different timing characteristics.
- Liberty files contain detailed timing information used by synthesis and STA tools.
- RTL logic depth alone does not determine the actual circuit delay.
- Synthesis optimization can transform the original Boolean structure.
- The critical path is determined by timing analysis, not merely by visual inspection of RTL.

## 10. Conclusions

Timing analysis is essential for evaluating the performance of digital circuits.

This exercise introduced the fundamental timing concepts, explored the Nangate45 Liberty library, extracted cell timing information using Python, and examined how Yosys maps RTL logic into standard cells.

The next exercise introduces **Timing Constraints**, where clock definitions, input delays, output delays, clock uncertainty, input transitions, and output loads are described using SDC.