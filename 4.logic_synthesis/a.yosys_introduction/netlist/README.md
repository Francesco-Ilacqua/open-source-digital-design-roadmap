# Exercise A – Yosys Introduction

## Overview

The goal of this exercise is to become familiar with Yosys, an open-source framework for RTL synthesis.

We use a simple Half Adder as our first example to understand how Yosys reads RTL source files, elaborates a design, performs synthesis and generates a netlist.

## 1. Yosys Installation and Verification

Check the installed Yosys version:

```bash
yosys -V
```

Start the interactive Yosys shell:

```bash
yosys
```

Useful commands inside the shell:

```text
help
help synth
exit
```

## 2. RTL Source

We use the Half Adder module developed in the previous stages:

`2.cocotb_simulation_verification/b.combinational_testing/half_adder.sv`

The module implements two Boolean functions:

- `sum = a ^ b` – XOR operation
- `carry = a & b` – AND operation

## 3. First Synthesis

Run Yosys from the repository root:

```bash
yosys -p "read_verilog -sv 2.cocotb_simulation_verification/b.combinational_testing/half_adder.sv; hierarchy -top half_adder; synth -top half_adder; stat"
```

### Command explanation

| Command | Description |
|---|---|
| `read_verilog -sv` | Reads the SystemVerilog source |
| `hierarchy -top half_adder` | Selects the top-level module |
| `synth -top half_adder` | Executes the synthesis flow |
| `stat` | Displays synthesis statistics |

The `-sv` option is necessary because the RTL source uses SystemVerilog constructs such as `logic`.

## 4. Synthesis Results

Yosys successfully synthesized the Half Adder.

The final statistics were:

| Resource | Count |
|---|---:|
| Wires | 4 |
| Wire bits | 4 |
| Ports | 4 |
| Port bits | 4 |
| Total cells | 2 |
| AND cells | 1 |
| XOR cells | 1 |

The design passed the Yosys consistency check with zero reported problems.

## 5. Netlist Generation

Create an output directory:

```bash
mkdir -p 4.logic_synthesis/a.yosys_introduction/netlist
```

Generate the synthesized Verilog netlist:

```bash
yosys -p "read_verilog -sv 2.cocotb_simulation_verification/b.combinational_testing/half_adder.sv; hierarchy -top half_adder; synth -top half_adder; write_verilog -noattr 4.logic_synthesis/a.yosys_introduction/netlist/half_adder_netlist.v"
```

Inspect the generated file:

```bash
cat 4.logic_synthesis/a.yosys_introduction/netlist/half_adder_netlist.v
```

The resulting netlist preserves the original logic:

```verilog
assign carry = a & b;
assign sum = a ^ b;
```

This is a generic synthesized netlist. It has not yet been mapped to a specific standard-cell technology library.

## 6. Key Concepts Learned

- Yosys is an open-source RTL synthesis tool.
- SystemVerilog files can be read using `read_verilog -sv`.
- The `synth` command executes a sequence of synthesis and optimization passes.
- The `stat` command reports the resulting design structure.
- The `write_verilog` command exports a synthesized design as Verilog.
- A generic synthesized netlist is not the same as a technology-mapped netlist.

## 7. Directory Structure

```text
a.yosys_introduction/
├── README.md
└── netlist/
    └── half_adder_netlist.v
```

## Conclusion

This exercise introduced the basic Yosys workflow, from reading an RTL source file to generating a synthesized Verilog netlist.

In the next exercise, we will explore the RTL synthesis flow in more detail and learn how to automate synthesis using Yosys scripts.