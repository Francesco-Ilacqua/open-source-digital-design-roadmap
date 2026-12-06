# Exercise E – Technology Mapping

## Overview

The goal of this exercise is to understand technology mapping and how generic logic cells are translated into standard cells from a specific technology library.

The experiment uses Yosys, ABC and the Nangate45 Open Cell Library.

A 2:1 multiplexer is used as the reference design.

## Objectives

- Understand the purpose of technology mapping.
- Introduce the Liberty standard-cell library format.
- Use ABC to map generic logic into technology-specific cells.
- Inspect the mapped Verilog netlist.
- Analyze standard-cell statistics and area information.
- Understand the difference between generic synthesis and technology mapping.

## Technology Library

This exercise uses the Nangate45 Open Cell Library.

The library is stored outside this repository:

```text
~/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib
```

The Liberty file describes the available standard cells, including their logical functions and physical and timing characteristics.

Yosys successfully imported 135 cell types from the library.

## RTL Design

The reference circuit is a 2:1 multiplexer.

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

## Project Structure

```text
e.technology_mapping/
├── README.md
├── rtl/
│   └── mux2to1.sv
├── scripts/
│   └── mux2to1_mapping.ys
├── lib/
├── netlist/
│   └── mux2to1_mapped.v
└── reports/
    └── mux2to1_mapping.log
```

The technology library is kept outside the repository to avoid duplicating external PDK files.

## Technology Mapping Flow

The synthesis script performs the following operations:

1. Reads the Nangate45 Liberty library.
2. Reads the SystemVerilog RTL source.
3. Selects `mux2to1` as the top-level module.
4. Runs generic synthesis with ABC disabled.
5. Invokes ABC explicitly using the Nangate45 library.
6. Cleans unused logic.
7. Prints technology-mapped statistics.
8. Exports the mapped Verilog netlist.

Run the script from the repository root:

```bash
yosys -l 4.logic_synthesis/e.technology_mapping/reports/mux2to1_mapping.log \
-s 4.logic_synthesis/e.technology_mapping/scripts/mux2to1_mapping.ys
```

## Technology Mapping Results

ABC successfully mapped the generic multiplexer into one Nangate45 standard cell.

The mapping result was:

```text
ABC RESULTS: MUX2_X1 cells: 1
```

The synthesis statistics reported:

```text
=== mux2to1 ===

4 wires
4 wire bits
4 public wires
4 public wire bits
4 ports
4 port bits
1 cells
1 MUX2_X1

Chip area for module 'mux2to1': 1.862000
```

The mapped cell area is 1.862 in the area units defined by the Liberty library.

## Mapped Netlist

The exported Verilog netlist contains:

```verilog
MUX2_X1 _0_ (
    .A(a),
    .B(b),
    .S(sel),
    .Z(y)
);
```

This represents an instance of the `MUX2_X1` standard cell.

The generic multiplexer has therefore been replaced by a technology-specific cell.

## Generic Synthesis vs Technology Mapping

| Generic synthesis             | Technology mapping           |
| ----------------------------- | ---------------------------- |
| Technology independent        | Technology dependent         |
| Generic `$_MUX_` cell         | Nangate45 `MUX2_X1` cell     |
| No target library area        | Library cell area available  |
| Abstract logic representation | Standard-cell representation |

## Important Concepts

- A Liberty file describes a standard-cell library.
- ABC performs logic optimization and technology mapping.
- Generic cells are not physical standard cells.
- Technology mapping selects cells available in the target library.
- The mapped netlist explicitly instantiates technology-specific cells.
- Cell area can be obtained from the library and reported by Yosys.

## Conclusion

This exercise demonstrated the technology mapping process using Yosys, ABC and the Nangate45 Open Cell Library.

The generic 2:1 multiplexer was successfully mapped to one `MUX2_X1` standard cell, with a reported area of 1.862 library area units.

This is an important step in the RTL-to-ASIC flow, connecting technology-independent synthesis to a specific standard-cell library.

The next exercise focuses on understanding and interpreting synthesis reports.
