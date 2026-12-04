# Regression Testing

## Overview

Regression testing is a verification methodology used to ensure that modifications to a design do not introduce new errors or break previously working functionality.

In digital hardware design, regression testing consists of automatically executing a collection of verification tests after changes to RTL code or verification environments.

## Learning Objectives

By completing this section, you will learn how to:

- Understand the purpose of regression testing.
- Organize multiple verification tests.
- Execute multiple simulations automatically.
- Detect failed tests and regressions.
- Collect and summarize verification results.
- Generate regression reports.

## Tools and Technologies

- **Python 3** – Regression automation.
- **Cocotb** – Hardware verification.
- **Icarus Verilog** – RTL simulation.
- **Make** – Simulation execution.
- **GTKWave** – Waveform inspection.

## Project Structure

```text
d.regression_testing/
├── README.md
├── regression.py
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

## Topics

### 1. Regression Testing Fundamentals

Understand why previously verified functionality must be tested again after design modifications.

### 2. Test Suite Organization

Organize verification tests into reusable test suites.

### 3. Automated Regression Execution

Develop Python scripts to execute multiple simulations automatically.

### 4. Failure Detection

Identify failed tests and determine whether a design modification introduced a regression.

### 5. Regression Reports

Generate reports containing test results and overall verification status.

## Main Exercise

Develop `regression.py` to:

1. Discover available hardware projects.
2. Execute their verification environments.
3. Collect simulation results.
4. Identify successful and failed projects.
5. Generate a regression summary report.

## Expected Outcome

A single Python command will execute the regression suite across all configured hardware projects.

```bash
python3 regression.py
```

The result will be a centralized report describing the verification status of the entire project collection.