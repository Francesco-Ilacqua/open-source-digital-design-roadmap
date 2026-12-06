# Exercise B – Boolean Equivalence

## Objective

The objective of this exercise is to understand Boolean equivalence checking using Yosys.

Two RTL implementations can describe the same logical function even when their internal Boolean expressions are different.

Formal equivalence checking verifies whether two implementations produce identical outputs for every possible combination of their inputs.

This exercise compares two XOR implementations and introduces an intentionally incorrect implementation to demonstrate equivalence failure.

## Directory Structure

```text
b.boolean_equivalence/
├── rtl/
│   ├── xor_reference.sv
│   ├── xor_alternative.sv
│   └── xor_bug.sv
├── scripts/
│   ├── xor_equivalence.ys
│   └── xor_bug_equivalence.ys
├── reports/
│   ├── equivalence_status.txt
│   ├── bug_equivalence_status.txt
│   └── bug_equivalence.log
└── README.md
```

## Reference Implementation

The reference implementation uses the XOR operator:

```systemverilog
assign y = a ^ b;
```

This implementation is considered the reference, or gold design.

## Alternative Implementation

The alternative implementation uses AND, OR, and NOT:

```systemverilog
assign y = (a | b) & ~(a & b);
```

The Boolean identity is:

\[
A \oplus B = (A \lor B)\land\neg(A\land B)
\]

Although the expressions are different, they represent the same logical function.

## Equivalence Checking with Yosys

The first script, `xor_equivalence.ys`, performs the following operations:

```tcl
equiv_make xor_reference xor_alternative equiv
hierarchy -top equiv
equiv_simple
equiv_status -assert
```

- `equiv_make`: creates a design that compares the reference and alternative implementations.
- `hierarchy`: selects the equivalence module as the top module.
- `equiv_simple`: attempts to prove the equivalence points.
- `equiv_status -assert`: checks that all equivalence points have been proven.

Run the script from the repository root:

```bash
yosys -s 5.formal_verification/b.boolean_equivalence/scripts/xor_equivalence.ys
```

### Successful Result

The execution produced:

```text
Found 1 unproven $equiv cells (1 groups) in equiv:
  Trying to prove $equiv for \y:
ezsat
    success!
Proved 1 previously unproven $equiv cells.
```

Final result:

```text
Found 1 $equiv cells in equiv:
  Of those cells 1 are proven and 0 are unproven.
Equivalence successfully proven!
```

This confirms that the two XOR implementations produce identical outputs for every possible input combination.

The equivalence proof was performed using Yosys's integrated SAT-based equivalence engine (`ezsat`).

## Detecting a Non-Equivalent Implementation

An intentionally incorrect implementation was introduced in `xor_bug.sv`:

```systemverilog
assign y = a | b;
```

This implements OR instead of XOR.

A second script, `xor_bug_equivalence.ys`, compares this implementation against the reference design.

Run:

```bash
yosys -l 5.formal_verification/b.boolean_equivalence/reports/bug_equivalence.log \
-s 5.formal_verification/b.boolean_equivalence/scripts/xor_bug_equivalence.ys
```

### Failed Result

The execution produced:

```text
Found 1 unproven $equiv cells (1 groups) in equiv_bug:
  Trying to prove $equiv for \y:
ezsat
 failed.
Proved 0 previously unproven $equiv cells.
```

The final status was:

```text
Of those cells 0 are proven and 1 are unproven.
ERROR: Found 1 unproven $equiv cells in 'equiv_status -assert'.
```

This failure is expected: the reference and buggy implementations are not equivalent.

## Boolean Comparison

The difference between XOR and OR can be observed in the truth table:

| a | b | XOR | OR |
|---|---|---|---|
| 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 0 | 1 |

The input combination `a = 1`, `b = 1` produces different outputs.

Therefore, the two implementations cannot be considered equivalent.

Note that the equivalence failure reported by `equiv_simple` establishes that the proof did not succeed. The log generated in this exercise does not itself display an explicit input-level counterexample trace.

## Key Concepts Learned

- Different Boolean expressions can represent the same logical function.
- Formal equivalence checking compares two implementations rather than checking one implementation against manually written assertions.
- Yosys provides the `equiv_make`, `equiv_simple`, and `equiv_status` commands.
- SAT-based reasoning can prove equivalence across all input combinations.
- `equiv_status -assert` makes an unproven equivalence point cause the script to fail.
- A failed equivalence check identifies a functional difference between the implementations.

## Conclusion

The alternative XOR implementation was successfully proven equivalent to the reference implementation.

The intentionally incorrect OR implementation failed the equivalence check.

This exercise demonstrates how formal equivalence checking can validate alternative RTL implementations and detect functional differences without relying on manually selected simulation test vectors.