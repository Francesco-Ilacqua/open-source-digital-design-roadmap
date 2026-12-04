# Configuration Management

## Overview

This section introduces configuration management for digital design projects.

Configuration management separates project settings from RTL source code, testbenches, and automation scripts.

This approach improves project portability, maintainability, and reusability.

## Learning Objectives

- Understand configuration files.
- Store project settings using JSON.
- Load JSON configurations with Python.
- Validate configuration parameters.
- Select projects dynamically.
- Configure simulations through external settings.
- Automate multiple project simulations.
- Generate regression reports.

## Directory Structure

```text
e.configuration_management/
├── README.md
├── config/
│   ├── default.json
│   ├── half_adder.json
│   └── mux.json
├── scripts/
│   ├── load_config.py
│   ├── run_configured_simulation.py
│   └── run_all_configurations.py
├── projects/
│   ├── half_adder_project/
│   │   ├── rtl/
│   │   ├── testbench/
│   │   ├── sim/
│   │   └── results/
│   └── mux_project/
│       ├── rtl/
│       ├── testbench/
│       ├── sim/
│       └── results/
└── reports/
```

## Configuration Files

Project settings are stored in JSON files.

Example:

```json
{
    "project_name": "half_adder_project",
    "simulator": "icarus",
    "top_level": "half_adder",
    "language": "verilog",
    "waves": true,
    "timeout": 1000
}
```

## Python Scripts

### load_config.py

Loads and validates JSON configuration files.

### run_configured_simulation.py

Runs a selected project using its configuration.

### run_all_configurations.py

Automatically discovers and executes all project configurations, excluding the default template.

It also generates a regression report.

## Running Simulations

Run a single project:

```bash
python3 scripts/run_configured_simulation.py half_adder
```

Run the MUX project:

```bash
python3 scripts/run_configured_simulation.py mux
```

Run all configured projects:

```bash
python3 scripts/run_all_configurations.py
```

## Results and Reports

Each project stores its simulation log in its own `results/` directory.

The global regression report is generated in:

```text
reports/configuration_regression_report.txt
```

## Expected Outcome

At the end of this section, the user will be able to:

- Manage multiple digital design projects through JSON files.
- Load and validate project configurations.
- Select simulation settings dynamically.
- Execute individual or multiple simulations.
- Generate automated regression reports.