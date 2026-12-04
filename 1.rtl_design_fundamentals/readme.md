# 01 - Combinational Logic

## Overview

Combinational logic is the foundation of digital hardware design.

A combinational circuit is a digital circuit whose outputs depend only on the current input values.

Unlike sequential circuits, combinational circuits do not store previous values and do not require a clock signal.

This section introduces the basic concepts of combinational logic using Verilog and SystemVerilog.

## Learning Objectives

By the end of this section, you should understand:

- What combinational logic is.
- The difference between combinational and sequential logic.
- Basic logic gates.
- Boolean algebra and logical operators.
- Truth tables.
- Continuous assignments using `assign`.
- Combinational processes using `always_comb`.
- How to avoid unintended latch inference.
- How to simulate and inspect combinational circuits.

## Topics

### 1. Basic Logic Gates

Study the fundamental logic operations:

| Gate | Operation | Verilog Operator |
|---|---|---|
| AND | Logical AND | `&` |
| OR | Logical OR | `|` |
| NOT | Inversion | `~` |
| XOR | Exclusive OR | `^` |
| NAND | NOT AND | `~&` |
| NOR | NOT OR | `~|` |
| XNOR | Exclusive NOR | `~^` |

### 2. Truth Tables

Understand how input combinations determine circuit outputs.

Example: AND gate.

| A | B | Y |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 0 |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

### 3. Continuous Assignments

Use `assign` to describe combinational relationships.

Example:

```systemverilog
module and_gate (
    input  logic a,
    input  logic b,
    output logic y
);

    assign y = a & b;

endmodule
```

### 4. Combinational Processes

Use `always_comb` to describe more complex combinational logic.

Example:

```systemverilog
module logic_block (
    input  logic a,
    input  logic b,
    input  logic sel,
    output logic y
);

    always_comb begin
        if (sel)
            y = a & b;
        else
            y = a | b;
    end

endmodule
```

### 5. Avoiding Latches

A combinational process must assign every output in every possible execution path.

Incorrect example:

```systemverilog
always_comb begin
    if (sel)
        y = a;
end
```

When `sel` is false, `y` is not assigned. This describes storage behavior and can lead to latch inference or a tool diagnostic.

Correct example:

```systemverilog
always_comb begin
    y = 1'b0;

    if (sel)
        y = a;
end
```

## Practical Exercises

| Exercise | Description |
|---|---|
| 01 | Implement basic logic gates |
| 02 | Build a 2-input multiplexer |
| 03 | Build a 4-input multiplexer |
| 04 | Implement a half adder |
| 05 | Implement a full adder |
| 06 | Build a 2-to-4 decoder |
| 07 | Implement a simple comparator |
| 08 | Create a combinational ALU |

## Simulation

Use Icarus Verilog to compile and simulate the designs.

Example compilation:

```bash
iverilog -g2012 -o sim.out logic_gates.sv
```

For proper functional verification, create a testbench that exercises all relevant input combinations.

Run the simulation:

```bash
vvp sim.out
```

Waveforms can be generated using `$dumpfile` and `$dumpvars`, then inspected with GTKWave.

## Tools

- SystemVerilog
- Icarus Verilog
- GTKWave
- OSS CAD Suite

## Expected Results

At the end of this section, you should be able to:

- Design basic combinational circuits.
- Read and write truth tables.
- Translate Boolean expressions into SystemVerilog.
- Use `assign` and `always_comb` correctly.
- Identify and avoid unintended latch inference.
- Simulate and verify combinational logic.

## Next Step

Proceed to:

`02_sequential_logic`

This next section introduces clocked circuits, flip-flops, and the concept of storing state in digital hardware.