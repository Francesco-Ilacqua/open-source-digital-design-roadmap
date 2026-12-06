# Exercise C – Combinational Equivalence

## Objective

The objective of this exercise is to perform formal equivalence checking between two combinational RTL implementations.

Building on the previous Boolean equivalence exercise, this exercise uses complete RTL modules implementing a 2-to-1 multiplexer.

The goal is to demonstrate that two structurally different implementations can be functionally equivalent and that formal verification can detect an intentionally incorrect implementation.

## Directory Structure

```text
c.combinational_equivalence/
├── rtl/
│   ├── mux_reference.sv
│   ├── mux_alternative.sv
│   └── mux_bug.sv
├── scripts/
│   ├── mux_equivalence.ys
│   └── mux_bug_equivalence.ys
├── reports/
│   ├── equivalence_status.txt
│   ├── bug_equivalence_status.txt
│   └── bug_equivalence.log
└── README.md
```

## Reference Implementation

The reference multiplexer uses the SystemVerilog conditional operator:

```systemverilog
assign y = sel ? b : a;
```

Its behavior is:

- `sel = 0`: output `y` follows input `a`.
- `sel = 1`: output `y` follows input `b`.

This implementation is considered the reference, or GOLD design.

## Alternative Implementation

The alternative implementation uses basic Boolean operators:

```systemverilog
assign y = (a & ~sel) | (b & sel);
```

The corresponding Boolean equation is:

\[
y = (a \land \neg sel) \lor (b \land sel)
\]

Although the RTL descriptions are different, they represent the same combinational function.

## Formal Equivalence Checking

The script `mux_equivalence.ys` performs the comparison:

```tcl
read_verilog -sv mux_reference.sv
read_verilog -sv mux_alternative.sv

equiv_make mux_reference mux_alternative equiv_mux
hierarchy -top equiv_mux

equiv_simple

equiv_status -assert
```

The main commands are:

- `equiv_make`: creates an equivalence checking module using the two implementations.
- `hierarchy`: selects the equivalence module as the top module.
- `equiv_simple`: attempts to prove the equivalence points using SAT-based reasoning.
- `equiv_status -assert`: verifies that all equivalence points have been proven.

Run the script from the repository root:

```bash
yosys -s 5.formal_verification/c.combinational_equivalence/scripts/mux_equivalence.ys
```

### Successful Result

The execution produced:

```text
Found 1 unproven $equiv cells (1 groups) in equiv_mux:
  Trying to prove $equiv for \y:
ezsat
    success!
Proved 1 previously unproven $equiv cells.
```

Final result:

```text
Found 1 $equiv cells in equiv_mux:
  Of those cells 1 are proven and 0 are unproven.
Equivalence successfully proven!
```

This confirms that the reference and alternative implementations produce identical outputs for every possible combination of the three inputs.

## Boolean Analysis

The multiplexer has three binary inputs: `a`, `b`, and `sel`.

Therefore, there are eight possible input combinations.

| a | b | sel | Reference | Alternative |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 | 0 |
| 0 | 1 | 0 | 0 | 0 |
| 0 | 1 | 1 | 1 | 1 |
| 1 | 0 | 0 | 1 | 1 |
| 1 | 0 | 1 | 0 | 0 |
| 1 | 1 | 0 | 1 | 1 |
| 1 | 1 | 1 | 1 | 1 |

All combinations produce matching outputs.

## Detecting an Incorrect Implementation

An intentionally incorrect implementation was created in `mux_bug.sv`:

```systemverilog
assign y = (a & sel) | (b & ~sel);
```

The selection signals are swapped, causing the multiplexer to select the opposite input.

A second script, `mux_bug_equivalence.ys`, compares this implementation against the reference design.

Run:

```bash
yosys -l 5.formal_verification/c.combinational_equivalence/reports/bug_equivalence.log \
-s 5.formal_verification/c.combinational_equivalence/scripts/mux_bug_equivalence.ys
```

### Failed Result

The execution produced:

```text
Found 1 unproven $equiv cells (1 groups) in equiv_mux_bug:
  Trying to prove $equiv for \y:
ezsat
 failed.
Proved 0 previously unproven $equiv cells.
```

The final result was:

```text
Of those cells 0 are proven and 1 are unproven.
ERROR: Found 1 unproven $equiv cells in 'equiv_status -assert'.
```

This failure is expected and confirms that the buggy implementation is not equivalent to the reference.

## Bug Analysis

Consider the following input combination:

| a | b | sel | Reference | Bug |
|---|---|---|---|---|
| 1 | 0 | 0 | 1 | 0 |

With `sel = 0`, the correct multiplexer selects `a`.

The buggy implementation selects `b` instead.

Consequently, the two outputs differ.

The Yosys log reports an unproven equivalence point. It does not display an explicit input-level counterexample trace in this exercise.

## Key Concepts Learned

- Formal equivalence checking can compare complete combinational RTL modules.
- Structurally different implementations can describe the same logical function.
- The GOLD and GATE terminology distinguishes the reference and alternative implementations.
- `equiv_make` constructs the comparison model.
- `equiv_simple` uses SAT-based reasoning to prove equivalence.
- `equiv_status -assert` makes unproven equivalence points cause a verification failure.
- An incorrect selection signal can be detected without manually writing simulation test vectors.
- Formal equivalence checking is useful for validating alternative RTL implementations and detecting functional regressions.

## Conclusion

The alternative multiplexer implementation was successfully proven equivalent to the reference design.

The intentionally incorrect implementation failed the equivalence check because it selects the wrong input.

This exercise demonstrates how formal verification can establish functional equivalence between combinational RTL implementations and detect design errors systematically.