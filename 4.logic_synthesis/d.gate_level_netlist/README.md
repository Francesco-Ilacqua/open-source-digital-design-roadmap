# Exercise D – Gate-Level Netlist

## Overview

The goal of this exercise is to understand how Yosys represents a synthesized RTL design as a gate-level netlist.

A 2:1 multiplexer (MUX) is used as the reference circuit.

## Objectives

- Synthesize a simple RTL design using Yosys.
- Inspect the generic cells generated during synthesis.
- Export the synthesized design to Verilog.
- Understand the relationship between synthesis statistics and the exported netlist.
- Distinguish generic logic cells from technology-mapped standard cells.

## RTL Design

The design is a 2:1 multiplexer.

```systemverilog
module mux2to1 (
    input  logic a,
    input  logic b,
    input  logic sel,
    output logic y
);

    assign y = sel ? b : a;

endmodule
```

The output is selected according to the `sel` input:

- `sel = 0`: output `y` follows input `a`.
- `sel = 1`: output `y` follows input `b`.

## Project Structure

```text
d.gate_level_netlist/
├── README.md
├── rtl/
│   └── mux2to1.sv
├── scripts/
│   └── mux2to1.ys
├── netlist/
│   └── mux2to1_netlist.v
└── reports/
    ├── mux2to1_stat.txt
    └── mux2to1_synthesis.log
```

## Synthesis Flow

The synthesis script performs the following operations:

1. Reads the SystemVerilog source using `read_verilog -sv`.
2. Selects `mux2to1` as the top-level module.
3. Runs synthesis using `synth`.
4. Saves synthesis statistics using `tee`.
5. Exports the synthesized design using `write_verilog`.

Run the synthesis script from the repository root:

```bash
yosys -l 4.logic_synthesis/d.gate_level_netlist/reports/mux2to1_synthesis.log \
-s 4.logic_synthesis/d.gate_level_netlist/scripts/mux2to1.ys
```

## Synthesis Results

The synthesis report contains:

```text
=== mux2to1 ===

4 wires
4 wire bits
4 public wires
4 public wire bits
4 ports
4 port bits
1 cells
1 $_MUX_
```

Yosys identifies one generic MUX cell.

The exported Verilog netlist represents the same logic using:

```verilog
assign y = sel ? b : a;
```

This is an equivalent representation of the original multiplexer function.

## Generic Cells vs Technology Mapping

At this stage, the design has been synthesized into generic logic.

The `$_MUX_` cell is an internal generic Yosys cell. It is not a physical standard cell from a specific ASIC technology library.

Technology mapping is a subsequent step in which generic logic is mapped to cells available in a target technology library.

## Key Concepts Learned

- A synthesized netlist describes the logical structure of a circuit.
- Yosys can represent generic logic using internal cells.
- Synthesis statistics provide information about the cells used in a design.
- The exported Verilog netlist can express the same logic using continuous assignments.
- Generic synthesis and technology mapping are distinct stages of the synthesis flow.

## Conclusion

This exercise demonstrated how to synthesize a 2:1 multiplexer, inspect its generic cell representation, and export the resulting netlist to Verilog.

The next exercise introduces **technology mapping**, which connects generic logic synthesis to a specific target cell library.
