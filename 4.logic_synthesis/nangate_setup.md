# Nangate45 Open Cell Library – Setup Guide

## Overview

This guide explains how to download and configure the Nangate45 Open Cell Library for technology mapping with Yosys and ABC.

Nangate45 is an open standard-cell library based on the FreePDK45 research process. It provides technology-specific standard cells that can be used to explore ASIC synthesis and implementation flows.

In this project, Nangate45 is used to map generic logic cells into technology-specific standard cells.

## 1. Prerequisites

Before downloading the library, make sure Git is installed.

Check:

```bash
git --version
```

The setup assumes a Linux environment with a home directory accessible through `$HOME`.

## 2. Download Nangate45

We use the following public GitHub repository:

- Repository: [ABKGroup/NanGate45-Synopsys-Enablement](https://github.com/ABKGroup/NanGate45-Synopsys-Enablement)

Create a directory for external PDKs:

```bash
mkdir -p ~/pdk
```

Move into it:

```bash
cd ~/pdk
```

Clone the repository:

```bash
git clone --depth 1 \
https://github.com/ABKGroup/NanGate45-Synopsys-Enablement.git
```

The `--depth 1` option downloads only the latest repository snapshot, reducing download size.

## 3. Locate the Liberty File

After cloning, the Nangate45 library files are available under:

```text
~/pdk/NanGate45-Synopsys-Enablement/NanGate45/
```

The Liberty files are stored in the `lib` directory.

The typical process-corner library used in this project is:

```text
NangateOpenCellLibrary_typical.lib
```

Its expected full path is:

```text
~/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib
```

## 4. Verify the Installation

Check that the Liberty file exists:

```bash
ls -lh ~/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib
```

You can also locate it automatically:

```bash
find ~/pdk/NanGate45-Synopsys-Enablement \
-name "NangateOpenCellLibrary_typical.lib"
```

## 5. Inspect Available Standard Cells

The Liberty file describes the standard cells available in the library.

To list some of them:

```bash
LIB="$HOME/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib"

grep -E '^[[:space:]]*cell[[:space:]]*\(' "$LIB" | head -30
```

To search for common logic cells:

```bash
grep -E 'cell[[:space:]]*\((MUX2|AND2|OR2|INV|NAND2|NOR2)' "$LIB"
```

Examples of cells include:

- `AND2_X1`: two-input AND gate.
- `OR2_X1`: two-input OR gate.
- `INV_X1`: inverter.
- `NAND2_X1`: two-input NAND gate.
- `NOR2_X1`: two-input NOR gate.
- `MUX2_X1`: two-input multiplexer.

The `_X1`, `_X2` and `_X4` suffixes identify different cell drive-strength variants where available.

## 6. Verify Compatibility with Yosys

Yosys can read Liberty files using the `read_liberty` command.

First, define the library path:

```bash
LIB="$HOME/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib"
```

Then execute:

```bash
yosys -p "read_liberty -lib $LIB; stat"
```

A successful import should display a message similar to:

```text
Imported 135 cell types from liberty file.
```

The exact number may depend on the library version.

The `-lib` option tells Yosys to import the cells as library definitions rather than treating their implementations as RTL to synthesize.

## 7. Use Nangate45 in a Yosys Script

The Liberty file can be used by ABC during technology mapping.

Example:

```tcl
# Read standard-cell library
read_liberty -lib /home/USER/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

# Read RTL
read_verilog -sv design.sv

# Select top module
hierarchy -top design

# Run generic synthesis without ABC
synth -top design -noabc

# Perform technology mapping
abc -liberty /home/USER/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

# Display mapped statistics
stat -liberty /home/USER/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

# Export mapped netlist
write_verilog -noattr mapped_netlist.v
```

Replace `/home/USER` with the actual home directory, or adapt the script to use a configurable library path.

## 8. Keep the PDK Outside the Git Repository

The Nangate45 library is an external dependency.

It is intentionally stored outside the project repository:

```text
~/pdk/
└── NanGate45-Synopsys-Enablement/
    └── NanGate45/
        └── lib/
            └── NangateOpenCellLibrary_typical.lib
```

This avoids copying a large external technology library into the learning repository.

Anyone cloning this project must download and configure Nangate45 separately before running the technology-mapping exercise.

## 9. Troubleshooting

### Library file not found

Check the path:

```bash
find ~/pdk -name "NangateOpenCellLibrary_typical.lib"
```

### Yosys cannot read the Liberty file

Verify that the file exists and is readable:

```bash
ls -lh "$HOME/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib"
```

Then retry:

```bash
yosys -p "read_liberty -lib $HOME/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib"
```

### ABC cannot find the library

Make sure the path supplied to `abc -liberty` points to the actual `.lib` file.

Also make sure the script is executed from the expected working directory when using relative paths for RTL and output files.

## 10. References

- [Nangate45 Synopsys Enablement – GitHub](https://github.com/ABKGroup/NanGate45-Synopsys-Enablement)
- [Nangate45 Library README](https://github.com/ABKGroup/NanGate45-Synopsys-Enablement/blob/main/NanGate45/README.md)
- [Yosys Documentation](https://yosyshq.readthedocs.io/)

## Conclusion

Nangate45 provides a standard-cell library that allows Yosys and ABC to perform technology mapping.

After completing this setup, the environment is ready to map generic RTL logic into Nangate45 standard cells and inspect the resulting technology-specific netlists and synthesis statistics.