# Source Files

This directory contains the original RTL source files used throughout the Open-Source Digital Design & VLSI Roadmap.

These modules are the starting point for the practical exercises developed in the following stages, from RTL simulation and verification to synthesis and physical design.

## Purpose

The goal is to maintain a collection of reusable hardware designs that can be studied, simulated, verified, synthesized, and eventually implemented.

The same RTL modules will be reused across multiple stages to understand how a digital design evolves throughout the hardware development flow.

## Source Files

| File | Description |
|---|---|
| `counter.sv` | Configurable counter with reset, parallel load, and enable control |
| `register.sv` | Synchronous register with reset and enable |
| `shift_register.sv` | Shift register for serial data operations |
| `alu.sv` | Arithmetic Logic Unit supporting basic arithmetic and logical operations |
| `fsm.sv` | Finite State Machine example |

## Design Language

All hardware modules are written in **SystemVerilog (`.sv`)**.

The designs aim to be:

- Simple and easy to understand.
- Modular and reusable.
- Compatible with open-source simulation and synthesis tools.
- Suitable for practical verification exercises.

## How These Files Are Used

The source files are referenced by the following roadmap stages:

| Stage | Usage |
|---|---|
| `1.rtl_design_fundamentals` | Study RTL structure and digital logic |
| `2.cocotb_simulation_verification` | Create Python-based testbenches |
| `3.project_organization_automation` | Automate simulations and regressions |
| `4.logic_synthesis` | Generate gate-level netlists using Yosys |
| `5.formal_verification` | Verify design properties |
| `6.static_timing_analysis` | Analyze timing constraints |
| `7.physical_design` | Prepare designs for physical implementation |

## Development Guidelines

- Keep the original RTL source files in this directory.
- Avoid modifying the original modules directly during individual exercises.
- Copy or reference the source files from the relevant learning stage.
- Document design changes and implementation experiments.
- Keep module interfaces consistent whenever possible.

## Tools

The source files are intended to work with:

- Icarus Verilog
- Verilator
- Cocotb
- Yosys
- GTKWave
- OSS CAD Suite

## Status

<escape>🚧</escape> Work in progress.

Additional RTL modules and documentation will be added as the roadmap progresses.