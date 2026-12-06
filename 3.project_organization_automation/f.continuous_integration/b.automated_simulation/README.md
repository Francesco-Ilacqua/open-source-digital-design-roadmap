# Exercise b – Automated RTL Simulation

## Overview

This exercise introduces automated RTL simulation using GitHub Actions and Cocotb.

The goal is to execute an existing RTL verification testbench automatically whenever changes are pushed to the repository or a pull request is opened.

## Objectives

- Understand how to integrate Cocotb simulations into GitHub Actions.
- Install simulation dependencies in a CI environment.
- Execute RTL simulations automatically.
- Detect simulation failures through workflow results.
- Manage simulation build artifacts.

## Workflow

The workflow is defined in:

`.github/workflows/rtl-simulation.yml`

It performs the following operations:

1. Checks out the repository.
2. Sets up Python 3.12.
3. Installs Icarus Verilog.
4. Checks the simulator versions.
5. Installs Cocotb 2.1.0.
6. Cleans previous simulation artifacts.
7. Runs the Half Adder simulation.

## Simulation target

The workflow executes:

```bash
make CIRCUIT=half_adder
```

from:

`2.cocotb_simulation_verification/b.combinational_testing/`

## Triggers

The workflow runs on:

- Push events to `main`.
- Pull requests targeting `main`.
- Manual execution through `workflow_dispatch`.

## Build artifact management

Simulation outputs and temporary files should not be committed to the repository.

A `.gitignore` file is used to exclude generated files such as:

- Simulation build directories.
- Cocotb results.
- Waveform files.
- Python cache files.

The workflow also cleans previous simulation artifacts before starting a new simulation.

## Expected result

A successful workflow confirms that:

- The RTL source can be compiled.
- The Cocotb testbench can be executed.
- The simulation completes successfully.
- The verification process can run automatically in GitHub Actions.

## Key concepts learned

- Automated RTL simulation.
- GitHub Actions workflow configuration.
- Dependency installation in CI environments.
- Simulator version consistency.
- Build artifact management.
- Continuous Integration for hardware projects.

## Next exercise

**Exercise c – Regression Workflow**

The next step is to extend the CI pipeline to execute multiple simulations as part of an automated regression test.