# B. Timing Constraints

## Overview

This exercise introduces timing constraints used in Static Timing Analysis (STA).

Timing constraints describe the operating conditions of a digital circuit and define the timing requirements that must be satisfied by its signals and paths.

They are usually written using **Synopsys Design Constraints (SDC)**, a Tcl-based format supported by tools such as OpenSTA.

The goal is to understand how timing constraints influence timing analysis and how to describe the external environment of a digital design.

## Objectives

- Understand the purpose of timing constraints.
- Learn the basic SDC commands.
- Define clock period and clock uncertainty.
- Constrain input and output delays.
- Understand input transition and output load.
- Understand the difference between internal and external timing requirements.
- Prepare an SDC file for use with OpenSTA.

## Project Structure

```text
b.timing_constraints/
├── README.md
├── constraints/
│   └── timing_constraints.sdc
├── reports/
└── scripts/
```

## 1. What Are Timing Constraints?

Timing constraints describe the timing requirements of a digital circuit.

A synthesis or timing analysis tool needs to know:

- How fast the clock operates.
- When input signals arrive.
- When output signals are required.
- How much uncertainty exists in the clock.
- What electrical load is connected to the outputs.

Without these constraints, the timing analysis cannot accurately determine whether the design meets its timing requirements.

## 2. Clock Constraints

The clock defines the timing reference for sequential circuits.

The main SDC command is:

```tcl
create_clock -name core_clk -period 10.0 [get_ports clk]
```

This creates a clock named `core_clk` with a period of 10 ns.

The corresponding frequency is:

\[
f = \frac{1}{T}
\]

\[
f = \frac{1}{10\ ns} = 100\ MHz
\]

The clock period determines the time available for data to propagate between sequential elements.

### Clock Uncertainty

Clock uncertainty represents timing margin reserved for effects such as jitter and clock-related variation.

Example:

```tcl
set_clock_uncertainty 0.2 [get_clocks core_clk]
```

This defines 0.2 ns of clock uncertainty.

Clock uncertainty reduces the available timing budget.

## 3. Input Delay

Input delay describes how long an external signal takes to arrive at the design input relative to the reference clock.

Example:

```tcl
set_input_delay 1.0 -clock core_clk [get_ports {a b c}]
```

This specifies that the input signals may arrive 1 ns after the reference clock edge.

Input delay is important when a design receives signals from another circuit or device.

It models part of the timing behavior outside the current design.

## 4. Output Delay

Output delay describes the time required by an external device to receive data from the design output.

Example:

```tcl
set_output_delay 1.0 -clock core_clk [get_ports {y_a y_b}]
```

This specifies an external timing requirement of 1 ns relative to the reference clock.

Output delay reduces the time available for the internal circuit to deliver valid data.

## 5. Input Transition

Input transition describes the rise or fall time of an input signal.

Example:

```tcl
set_input_transition 0.05 [get_ports {a b c}]
```

The value is expressed in nanoseconds.

Input transition affects the delay of standard cells because cell timing depends on the input signal slew.

A slow input transition can increase the propagation delay of a logic cell.

## 6. Output Load

Output load represents the capacitive load connected to a design output.

Example:

```tcl
set_load 5.0 [get_ports {y_a y_b}]
```

The value is expressed in femtofarads when using the Nangate45 library conventions.

A higher output capacitance generally increases the delay required to drive the output.

## 7. Complete SDC Example

The following example combines the main timing constraints:

```tcl
# Clock definition
create_clock -name core_clk -period 10.0 [get_ports clk]

# Clock uncertainty
set_clock_uncertainty 0.2 [get_clocks core_clk]

# Input delays
set_input_delay 1.0 -clock core_clk [get_ports {a b c}]

# Input transitions
set_input_transition 0.05 [get_ports {a b c}]

# Output delays
set_output_delay 1.0 -clock core_clk [get_ports {y_a y_b}]

# Output loads
set_load 5.0 [get_ports {y_a y_b}]
```

This example describes a circuit operating with a 100 MHz clock and specifies basic assumptions about its external environment.

The values are illustrative and should be adapted to the actual system requirements.

## 8. Timing Budget

The timing budget is the time available for a signal to propagate through the internal logic while satisfying the external timing requirements.

For a simple register-to-register path:

\[
T_{available} = T_{clock} - T_{uncertainty} - T_{setup}
\]

For input-to-register and register-to-output paths, input and output delays must also be considered.

The exact timing equations depend on the path type, clock relationships, and timing constraints.

## 9. Important SDC Commands

| Command | Purpose |
|---|---|
| `create_clock` | Defines a clock |
| `set_clock_uncertainty` | Defines clock timing margin |
| `set_input_delay` | Defines external input arrival time |
| `set_output_delay` | Defines external output timing requirement |
| `set_input_transition` | Defines input signal transition time |
| `set_load` | Defines output capacitance |
| `get_ports` | Selects design ports |
| `get_clocks` | Selects clocks |

## 10. Conclusions

Timing constraints are essential for meaningful Static Timing Analysis.

They describe the clock and the external environment of the circuit, allowing timing tools to calculate whether signals arrive within the required time.

The main concepts introduced in this exercise are:

- Clock period determines the timing reference.
- Clock uncertainty reduces the available timing margin.
- Input delay models external signal arrival.
- Output delay models external timing requirements.
- Input transition and output load affect cell delay.

These concepts are the foundation for the next exercise, where Yosys will prepare a technology-mapped netlist for detailed timing analysis with OpenSTA.