# C. Yosys Timing Preparation

## Overview

This exercise focuses on preparing a digital design for Static Timing Analysis (STA) using Yosys.

Yosys is primarily a synthesis tool, not a complete Static Timing Analysis engine. However, it can synthesize RTL designs, map logic to standard cells, and generate technology-mapped netlists that can subsequently be analyzed by STA tools such as OpenSTA.

The goal is to understand how to prepare a design for timing analysis and how synthesis and technology mapping influence the resulting circuit structure.

## Objectives

- Understand the relationship between synthesis and Static Timing Analysis.
- Prepare RTL designs for timing analysis.
- Perform technology mapping using a Liberty standard-cell library.
- Understand the role of `dfflibmap` and ABC.
- Generate a technology-mapped Verilog netlist.
- Inspect synthesis statistics and cell area.
- Understand why a mapped netlist is required by OpenSTA.

## Project Structure

```text
c.yosys_timing_preparation/
├── README.md
├── rtl/
├── netlist/
├── reports/
└── scripts/
```

## 1. Why Prepare a Design for STA?

Static Timing Analysis evaluates whether signal paths satisfy timing requirements.

To perform meaningful STA on a synthesized design, the timing analysis tool needs:

- A technology-mapped netlist.
- A standard-cell timing library.
- Clock and timing constraints.
- Optionally, parasitic information from physical implementation.

Yosys prepares the logical implementation of the circuit, while OpenSTA analyzes its timing behavior.

The general flow is:

```text
SystemVerilog RTL
       |
       v
     Yosys
       |
       v
RTL Synthesis
       |
       v
Technology Mapping
       |
       v
Mapped Verilog Netlist
       |
       v
     OpenSTA
       |
       v
Static Timing Analysis
```

## 2. Technology Mapping

Technology mapping translates generic logic cells into actual standard cells available in a target library.

For this exercise, the Nangate45 library is used:

`NangateOpenCellLibrary_typical.lib`

The library contains standard cells such as:

- AND gates.
- OR gates.
- Inverters.
- Multiplexers.
- Flip-flops.
- Complex gates such as AOI and OAI cells.

Technology mapping allows the synthesized circuit to use real cell timing and area information from the target library.

## 3. Yosys Synthesis Flow

A typical Yosys flow for preparing a design for STA includes:

### Read RTL

```tcl
read_verilog -sv design.sv
```

Loads the SystemVerilog source.

### Select the top-level module

```tcl
hierarchy -top design
```

Identifies the design top module.

### Synthesize the design

```tcl
synth -top design -noabc
```

Performs synthesis while postponing ABC mapping.

### Map flip-flops

```tcl
dfflibmap -liberty NangateOpenCellLibrary_typical.lib
```

Maps internal flip-flop representations to available standard-cell flip-flops.

### Map combinational logic

```tcl
abc -liberty NangateOpenCellLibrary_typical.lib
```

Uses ABC to map combinational logic to standard cells described in the Liberty library.

### Generate statistics

```tcl
stat -liberty NangateOpenCellLibrary_typical.lib
```

Reports cell counts and area information.

### Export the mapped netlist

```tcl
write_verilog -noattr mapped_design.v
```

Generates a Verilog netlist suitable for subsequent analysis.

## 4. Sequential and Combinational Mapping

A sequential circuit contains both combinational logic and storage elements.

The two main mapping operations are:

| Command | Purpose |
|---|---|
| `dfflibmap` | Maps sequential flip-flop cells |
| `abc` | Maps combinational logic |

Both are necessary when preparing a complete sequential design for STA.

The resulting netlist contains standard-cell instances rather than only generic internal Yosys cells.

## 5. Synthesis Reports

Yosys can generate useful statistics about the mapped design.

The most relevant information includes:

- Total number of cells.
- Number of each standard-cell type.
- Total cell area.
- Sequential cell area.
- Number of flip-flops.

These reports help understand the physical cost of the synthesized logic.

However, cell area and cell count alone do not determine the critical path or the final timing performance.

Actual timing analysis requires the cell timing models and appropriate timing constraints.

## 6. Liberty and Netlist Compatibility

The mapped netlist must use cells that are defined in the Liberty library loaded by OpenSTA.

For example, if the netlist contains:

```verilog
DFF_X1
```

the loaded Liberty library must contain a corresponding `DFF_X1` cell definition.

The same applies to combinational cells such as:

```verilog
AND2_X1
NOR2_X1
AOI21_X1
```

A mismatch between the mapped netlist and the Liberty library can prevent successful linking or produce incomplete timing analysis.

## 7. Yosys vs. OpenSTA

The two tools have different responsibilities.

| Tool | Main responsibility |
|---|---|
| Yosys | RTL synthesis and technology mapping |
| ABC | Combinational logic optimization and mapping |
| OpenSTA | Static Timing Analysis |
| Liberty | Standard-cell timing and area characterization |
| SDC | Clock and timing constraints |

Yosys can report synthesis statistics and perform certain timing-related calculations, but it does not replace a dedicated STA engine such as OpenSTA.

## 8. Important Observations

This exercise establishes several important concepts:

- RTL synthesis transforms behavioral descriptions into logic networks.
- Technology mapping selects standard cells from a target library.
- Sequential and combinational cells require appropriate mapping.
- The mapped netlist is the logical implementation analyzed by OpenSTA.
- Liberty files provide the timing models used by STA.
- SDC files describe the timing requirements of the design.
- Synthesis statistics do not replace timing reports.

## 9. Conclusions

Yosys is an important part of the timing analysis flow because it prepares the design for implementation using a target standard-cell library.

The technology-mapped netlist provides the logical structure that OpenSTA needs to calculate timing paths.

This exercise establishes the connection between RTL synthesis and Static Timing Analysis.

The next exercise, **Static Timing Analysis with OpenSTA**, uses the mapped netlist, Liberty library, and SDC constraints together to analyze real register-to-register timing paths and identify timing violations.