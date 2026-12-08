# Exercise F – Formal Verification Automation

## Objective

The goal of this exercise is to automate formal verification using **SymbiYosys (SBY)** and **Boolector**.

Instead of launching formal verification tasks manually, a single shell script executes both assertion checking and cover analysis, collects their logs, and generates a summary report.

This makes formal verification easier to reproduce and prepares the project for future continuous integration workflows.

## Directory Structure

```text
f.formal_verification_automation/
├── README.md
├── formal/
├── rtl/
├── scripts/
│   └── run_formal.sh
└── reports/
    ├── assertions.log
    ├── cover.log
    └── formal_status.txt
```

The RTL design and formal testbench are reused from Exercise E:

```text
e.assertions_and_properties/
├── rtl/
│   └── register_enable.sv
├── formal/
│   └── register_enable_formal.sv
├── assertions.sby
└── assertions_cover.sby
```

## Automated Verification Flow

The automation script is located at:

```text
scripts/run_formal.sh
```

It performs the following operations:

1. Resolves the repository root independently of the current working directory.
2. Creates the reports directory if it does not exist.
3. Executes the assertion verification task.
4. Executes the cover verification task.
5. Saves the complete output of each task in a separate log file.
6. Generates a summary report.
7. Returns exit code `0` only when both tasks pass.

## Running the Automation

From the repository root:

```bash
bash 5.formal_verification/f.formal_verification_automation/scripts/run_formal.sh
```

The script can also be executed directly after making it executable:

```bash
chmod +x 5.formal_verification/f.formal_verification_automation/scripts/run_formal.sh

5.formal_verification/f.formal_verification_automation/scripts/run_formal.sh
```

## Verification Tasks

### 1. Assertion Checking

The script executes:

```bash
sby -f assertions.sby
```

This task checks whether the properties defined in the formal testbench hold for all permitted input sequences within the configured proof model.

The configuration uses:

- SymbiYosys
- SMT-based model checking (`smtbmc`)
- Boolector as the solver
- Bounded checking and temporal induction

A successful proof indicates that the checked assertions hold under the assumptions and formal model.

### 2. Cover Analysis

The script also executes:

```bash
sby -f assertions_cover.sby
```

Cover analysis searches for an input sequence that reaches a specified cover statement.

In this exercise, the cover property checks whether the register output can reach logic `1`:

```systemverilog
cover(q == 1'b1);
```

A successful cover result means that the target scenario is reachable. SymbiYosys also generates a VCD trace that can be inspected with GTKWave.

## Generated Reports

All automation reports are stored in:

```text
reports/
```

| File | Description |
|---|---|
| `assertions.log` | Complete assertion verification output |
| `cover.log` | Complete cover analysis output |
| `formal_status.txt` | Summary of verification results |

The summary report contains:

```text
Formal Verification Summary
============================
Assertions: PASS
Cover:      PASS
Overall:    PASS
Date:       ...
```

## Interpreting Results

The automation distinguishes three outcomes:

- **Assertions PASS:** all checked assertions have been proven under the configured formal assumptions.
- **Cover PASS:** the requested cover scenario has been reached.
- **Overall PASS:** both verification tasks completed successfully.

If either task fails or encounters an execution error, the overall result becomes `FAIL` and the script returns a non-zero exit code.

This behavior is particularly useful when integrating the script into a CI pipeline, since automated systems can detect unsuccessful verification runs.

## Results

The automation was executed successfully.

| Verification | Result |
|---|---|
| Assertion checking | PASS |
| Cover analysis | PASS |
| Overall automation | PASS |

The generated logs and summary report confirm that both formal verification tasks completed successfully.

## Future Improvements

Possible extensions include:

- Integrating the formal verification script into GitHub Actions.
- Adding more formal properties and cover scenarios.
- Supporting multiple RTL modules and verification configurations.
- Archiving VCD counterexamples and cover traces as CI artifacts.
- Producing machine-readable reports for automated analysis.

## Conclusion

This exercise demonstrates how formal verification can be integrated into a repeatable automation flow.

A single shell script now executes assertion checking and cover analysis, records detailed logs, generates a summary, and provides a meaningful exit code.

The resulting workflow is a foundation for integrating formal verification into a larger RTL development and continuous integration process.