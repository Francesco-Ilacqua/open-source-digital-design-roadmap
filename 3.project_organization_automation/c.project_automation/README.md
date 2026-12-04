# Python Automation

## Overview

This section introduces Python-based automation techniques for digital design and verification workflows.

Python can be used to automate repetitive tasks, execute simulation tools, manage project directories, collect simulation results, and generate reports.

The main goal is to create reusable scripts that simplify the execution and management of RTL simulation projects.

## Learning Objectives

By completing this section, you will learn how to:

- Use Python to automate digital design workflows.
- Navigate and manage project directories.
- Execute external commands from Python.
- Launch RTL simulations automatically.
- Capture simulation output and return codes.
- Handle errors during simulation execution.
- Generate basic simulation reports.

## Tools and Technologies

- **Python 3** – Automation scripting.
- **Icarus Verilog** – RTL simulation.
- **Cocotb** – Python-based hardware verification.
- **Make** – Simulation build automation.
- **GTKWave** – Waveform visualization.

## Project Structure

```text
c.python_automation/
├── README.md
├── run_simulations.py
├── projects/
│   ├── half_adder_project/
│   │   ├── rtl/
│   │   ├── testbench/
│   │   ├── sim/
│   │   ├── docs/
│   │   └── results/
│   └── mux_project/
│       ├── rtl/
│       ├── testbench/
│       ├── sim/
│       ├── docs/
│       └── results/
└── reports/
```

## Topics

### 1. Python Filesystem Management

Learn how to use Python modules such as `os`, `pathlib`, and `glob` to navigate directories and discover simulation projects.

### 2. Running External Commands

Use the `subprocess` module to execute external tools such as Make and Icarus Verilog from Python scripts.

### 3. Automated Simulation Execution

Develop a Python script that automatically discovers projects and launches their simulations.

### 4. Error Handling

Handle missing files, failed commands, and simulation errors using Python exception handling.

### 5. Simulation Reports

Collect simulation results and generate summary reports showing successful and failed simulations.

## Main Exercise

The main exercise consists of developing `run_simulations.py`.

The script will:

1. Search for available projects inside the `projects/` directory.
2. Locate the simulation directory of each project.
3. Execute `make` automatically.
4. Capture the output of each simulation.
5. Identify successful and failed executions.
6. Generate a final simulation summary.

## Expected Outcome

At the end of this section, a single Python command will be sufficient to launch simulations across multiple RTL projects.

```bash
python3 run_simulations.py
```

This automation workflow will provide the foundation for the regression testing techniques introduced in the next section.