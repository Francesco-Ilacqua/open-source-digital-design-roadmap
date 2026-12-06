# Exercise C – Logic Optimization

## Overview

This exercise explores the logic optimization capabilities of **Yosys**, an open-source RTL synthesis tool.

The objective is to understand how synthesis tools identify and remove redundant logic, reducing the number of logic cells while preserving the original circuit functionality.

A deliberately redundant combinational circuit is used to compare its internal representation before and after optimization.

## Objectives

- Understand the purpose of logic optimization.
- Identify redundant Boolean expressions.
- Explore the Yosys `opt` command.
- Analyze synthesis statistics before and after optimization.
- Generate and compare reports using Bash and `diff`.
- Observe the optimized Verilog netlist.

## Project Structure

```text
c.logic_optimization/
├── README.md
├── rtl/
│   └── logic_optimization_demo.sv
├── scripts/
│   └── compare_optimization.sh
├── netlist/
│   └── logic_optimization_netlist.v
└── reports/
    ├── before_optimization.log
    ├── after_optimization.log
    ├── before_optimization_stat.txt
    ├── after_optimization_stat.txt
    └── optimization_diff.txt
```

## 1. RTL Design

The input circuit intentionally contains redundant logic:

```systemverilog
module logic_optimization_demo (
    input  logic a,
    input  logic b,
    output logic y
);

    // Intentionally redundant logic
    assign y = (a & b) | (a & b);

endmodule
```

The two AND expressions are identical.

According to the Boolean idempotent law:

\[
X \lor X = X
\]

The expression can therefore be simplified to:

\[
y = a \land b
\]

## 2. Yosys Optimization

The main Yosys commands used in this exercise are:

```tcl
read_verilog -sv logic_optimization_demo.sv
hierarchy -top logic_optimization_demo
stat
opt
stat
write_verilog -noattr logic_optimization_netlist.v
```

### Command explanation

| Command | Description |
|---|---|
| `read_verilog -sv` | Reads the SystemVerilog source |
| `hierarchy` | Selects the top-level module |
| `stat` | Displays logic statistics |
| `opt` | Runs a collection of optimization passes |
| `write_verilog` | Exports the optimized netlist |

The `opt` command includes several optimization passes, such as:

- `OPT_EXPR`: constant and expression simplification.
- `OPT_MERGE`: identifies and merges identical cells.
- `OPT_MUXTREE`: optimizes multiplexer trees.
- `OPT_REDUCE`: simplifies certain cell structures.
- `OPT_CLEAN`: removes unused cells and wires.

## 3. Automated Comparison with Bash

A Bash script automates the complete comparison process:

```bash
bash scripts/compare_optimization.sh
```

The script performs the following operations:

1. Reads the original RTL.
2. Generates statistics