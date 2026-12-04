# Half Adder Project

## Overview

This project implements and verifies a Half Adder circuit using SystemVerilog and Cocotb.

## Design

The Half Adder has two inputs:

- `a`
- `b`

And two outputs:

- `sum`: XOR of the inputs
- `carry`: AND of the inputs

## Verification

The Cocotb testbench performs exhaustive testing of all four possible input combinations.

## Simulation

The simulation is executed using Icarus Verilog and Cocotb through the Makefile.

Run the simulation from the `sim/` directory:

```bash
make
```

View the waveform:

```bash
make wave
```