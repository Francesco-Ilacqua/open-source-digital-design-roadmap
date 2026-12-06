# Exercise B – RTL Synthesis

## Overview

The goal of this exercise is to understand how to automate an RTL synthesis flow using Yosys scripts.

Starting from the Half Adder RTL design, we create a reusable `.ys` script that reads the SystemVerilog source, elaborates the design, performs synthesis, generates statistics and exports a Verilog netlist.

We also learn how to save synthesis reports and execution logs.

## 1. Directory Structure

```text
b.rtl_synthesis/
├── README.md
├── scripts/
│   └── half_adder.ys
├── netlist/
│   └── half_adder_netlist.v
└── reports/
    ├── half_adder_stat.txt
    └── half_adder_synthesis.log
```

## 2. Yosys Synthesis Script

The synthesis flow is defined in:

`scripts/half_adder.ys`

```text
# Half Adder - RTL Synthesis Script

# Read SystemVerilog source
read_verilog -sv 2.cocotb_simulation_verification/b.combinational_testing/half_adder.sv

# Select top-level module
hierarchy -top half_adder

# Run synthesis
synth -top half_adder

# Save synthesis statistics to a report
tee -o 4.logic_synthesis/b.rtl_synthesis/reports/half_adder_stat.txt stat

# Export synthesized netlist
write_verilog -noattr 4.logic_synthesis/b.rtl_synthesis/netlist/half_adder_netlist.v
```

### Command explanation

| Command | Description |
|---|---|
| `read_verilog -sv` | Reads the SystemVerilog source |
| `hierarchy -top` | Selects the top-level module |
| `synth -top` | Executes the synthesis flow |
| `tee -o ... stat` | Saves synthesis statistics to a report |
| `write_verilog -noattr` | Exports the synthesized netlist |

## 3. Execute the Synthesis Script

From the repository root:

```bash
yosys -s 4.logic_synthesis/b.rtl_synthesis/scripts/half_adder.ys
```

The `-s` option instructs Yosys to execute the commands contained in the specified script.

This makes the synthesis flow repeatable without manually entering every command.

## 4. Synthesis Results

The generated statistics report is:

`reports/half_adder_stat.txt`

The observed results are:

| Resource | Count |
|---|---:|
| Wires | 4 |
| Wire bits | 4 |
| Ports | 4 |
| Port bits | 4 |
| Total cells | 2 |
| AND cells | 1 |
| XOR cells | 1 |

The design passed the consistency check with zero reported problems.

## 5. Netlist Generation

The script exports the synthesized design to:

`netlist/half_adder_netlist.v`

The generated netlist preserves the original Half Adder functionality:

```verilog
assign carry = a & b;
assign sum = a ^ b;
```

The result is a generic synthesized netlist, not a netlist mapped to a specific standard-cell technology library.

## 6. Saving the Complete Yosys Log

Yosys can also save the complete execution log using the `-l` option:

```bash
yosys -l 4.logic_synthesis/b.rtl_synthesis/reports/half_adder_synthesis.log \
-s 4.logic_synthesis/b.rtl_synthesis/scripts/half_adder.ys
```

This produces a detailed record of the synthesis process, including the execution of synthesis passes and diagnostic messages.

The statistics report and the complete log serve different purposes:

- `half_adder_stat.txt`: concise synthesis statistics.
- `half_adder_synthesis.log`: detailed execution history.

## 7. Key Concepts Learned

- Yosys scripts use the `.ys` extension.
- The `yosys -s` option executes a synthesis script.
- A synthesis flow can be automated and repeated.
- The `tee -o` command saves the output of a Yosys command.
- The `-l` option saves the complete Yosys execution log.
- Netlists, reports and scripts should be kept separate.

## Conclusion

This exercise introduced scripted RTL synthesis with Yosys.

We now have a repeatable flow that generates both a synthesized Verilog netlist and synthesis statistics.

In the next exercise, we will investigate logic optimization and understand how synthesis tools simplify digital logic.