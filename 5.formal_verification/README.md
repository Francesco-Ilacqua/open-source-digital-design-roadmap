# Stage 5 – Formal Verification

## Overview

Formal Verification is a mathematical approach used to verify that a digital hardware design satisfies a set of specified properties.

Unlike simulation-based verification, which checks the design using selected input stimuli, formal verification analyzes the design's behavior across all possible input combinations within the defined verification model.

This stage introduces the fundamental concepts and tools used for formal verification of RTL designs.

## Objectives

By completing this stage, the main objectives are:

- Understand the difference between simulation and formal verification.
- Learn Boolean equivalence checking.
- Verify combinational circuit equivalence.
- Understand sequential equivalence.
- Write and analyze assertions and properties.
- Automate formal verification flows.

## Formal Verification vs Simulation

Simulation-based verification:

- Applies selected input vectors to the RTL design.
- Observes the resulting outputs.
- Depends on the quality and coverage of the testbench.

Formal verification:

- Uses mathematical methods to analyze design behavior.
- Can explore all possible input combinations within the verification model.
- Can prove whether specified properties hold or produce counterexamples when they do not.

## Formal Verification Flow

A typical formal verification flow includes:

1. RTL elaboration.
2. Definition of properties or reference behavior.
3. Formal analysis.
4. Proof or counterexample generation.
5. Debugging and correction of design errors.

## Tools

The exercises will introduce open-source formal verification tools, including:

- **Yosys:** RTL processing and formal-flow integration.
- **SymbiYosys (sby):** Frontend and orchestration tool for formal verification.
- **Boolector / Bitwuzla / other supported SMT solvers:** Engines used to solve formal verification problems.

Tool availability and supported features will be checked during the exercises.

## Exercises

| Exercise | Topic                            |
| -------- | -------------------------------- |
| A        | Formal Verification Introduction |
| B        | Boolean Equivalence              |
| C        | Combinational Equivalence        |
| D        | Sequential Equivalence           |
| E        | Assertions and Properties        |
| F        | Formal Verification Automation   |

## Expected Outcomes

At the end of this stage, it should be possible to:

- Explain the principles of formal verification.
- Compare formal verification with simulation.
- Prove equivalence between simple logic implementations.
- Analyze combinational and sequential properties.
- Interpret counterexamples.
- Integrate formal checks into an automated hardware design workflow.

## Relation to Previous Stages

This stage builds on the RTL design, simulation, verification, automation, and synthesis concepts developed in the previous stages.

Formal verification adds another layer of confidence by checking properties beyond the input combinations explicitly exercised by simulation.
