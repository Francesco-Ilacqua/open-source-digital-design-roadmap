# 2. Cocotb Simulation & Verification

## Overview

This stage introduces **Cocotb**, a Python-based framework for verifying digital hardware designs written in Verilog or SystemVerilog.

Unlike traditional verification environments, where testbenches are written in HDL, Cocotb allows us to write verification code directly in Python.

The goal is to learn how to interact with RTL modules, drive input signals, monitor outputs, and automatically verify hardware behavior through simulation.

## Learning Objectives

By completing this stage, you will learn how to:

- Understand the Cocotb verification environment.
- Write Python-based testbenches for RTL modules.
- Access and manipulate DUT signals.
- Apply input stimulus and monitor output responses.
- Use assertions to automatically detect design errors.
- Manage simulation time using Cocotb triggers.
- Generate and analyze waveform files.
- Verify combinational and sequential circuits.
- Implement reusable and randomized testbenches.

## Folder Structure

```text
2.cocotb_simulation_verification/
├── README.md
├── a.cocotb_basics/
├── b.combinational_testing/
├── c.sequential_testing/
├── d.clock_and_reset/
├── e.advanced_testbenches/
└── f.randomized_testing/
```

## Learning Path

### a. Cocotb Basics

Introduction to the Cocotb framework and its interaction with RTL simulators.

Topics:
- Cocotb architecture
- Device Under Test (DUT)
- Python testbench structure
- `@cocotb.test()`
- Accessing RTL signals
- Assigning and reading signal values
- Basic assertions
- Simulation time with `Timer`

First exercise:
- AND gate verification using Python.

### b. Combinational Testing

Verification of combinational circuits developed in the previous RTL fundamentals stage.

Topics:
- Exhaustive testing
- Input stimulus generation
- Expected-value calculation
- Automated output checking
- Parameterized RTL verification

Exercises:
- Logic gates
- 2:1 multiplexer
- Half adder
- Full adder
- Decoder
- Comparator
- Barrel shifter
- ALU

### c. Sequential Testing

Verification of circuits containing registers and internal state.

Topics:
- Sequential logic verification
- State transitions
- Register behavior
- Counter verification
- Data storage and update operations

Exercises:
- Register
- Shift register
- Counter

### d. Clock and Reset

Learning how to handle clock signals and reset conditions in Cocotb.

Topics:
- Clock generation
- `Clock`
- `RisingEdge`
- `FallingEdge`
- `start_soon`
- Synchronous and asynchronous reset
- Timing-aware verification

Exercises:
- Clocked register
- Resettable counter
- Enable-controlled register

### e. Advanced Testbenches

Development of more structured and reusable verification environments.

Topics:
- Multiple test functions
- Helper functions
- Reusable verification components
- Cocotb triggers
- `ReadOnly`
- `ReadWrite`
- Test organization and debugging

### f. Randomized Testing

Introduction to randomized stimulus generation and broader functional verification.

Topics:
- Random input generation
- Python `random` module
- Reproducible tests with random seeds
- Reference models
- Scoreboards
- Functional coverage concepts

Exercises:
- Randomized ALU verification
- Randomized counter verification
- Randomized register verification

## Tools and Requirements

The following tools are used throughout this stage:

| Tool | Purpose |
|---|---|
| Python 3 | Testbench programming |
| Cocotb | Python-based hardware verification |
| Icarus Verilog | RTL simulation |
| GTKWave | Waveform visualization |
| Make | Simulation build and execution |

## Typical Verification Flow

The general workflow is:

1. Write the RTL module in Verilog or SystemVerilog.
2. Create a Python testbench using Cocotb.
3. Configure the simulator through a `Makefile`.
4. Compile the RTL design.
5. Execute the simulation.
6. Check the results using Python assertions.
7. Inspect waveforms when debugging is necessary.

## Basic Cocotb Example

A simple testbench for an AND gate:

```python
import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_and_gate(dut):

    dut.a.value = 1
    dut.b.value = 1

    await Timer(10, unit="ns")

    assert dut.y.value == 1
```

This example demonstrates how Python can drive RTL inputs and verify the corresponding output.

## Simulation

For projects using the standard Cocotb Makefile integration, run:

```bash
make
```

The simulator compiles the RTL module and executes the Python testbench.

The test results indicate whether the verification passed or failed.

## Expected Results

At the end of this stage, you should be able to:

- Build complete Cocotb testbenches.
- Verify combinational and sequential RTL modules.
- Understand the interaction between Python and HDL simulators.
- Debug hardware behavior using simulation waveforms.
- Create reusable verification environments.
- Apply randomized testing techniques.

## Development Strategy

Each exercise should follow a gradual approach:

1. Understand the RTL module.
2. Identify inputs, outputs, and expected behavior.
3. Write the Cocotb testbench.
4. Run the simulation.
5. Verify all expected results.
6. Inspect waveforms if necessary.
7. Document the results.

The main objective is to develop a solid foundation in Python-based RTL verification before moving on to more advanced verification methodologies and formal verification tools.