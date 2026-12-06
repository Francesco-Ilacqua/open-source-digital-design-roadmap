# Exercise A – Formal Verification Introduction

## Objective

The objective of this exercise is to introduce formal verification using Yosys, SymbiYosys (SBY), and the Boolector SMT solver.

Unlike simulation, which checks a design using a finite set of test vectors, formal verification mathematically proves whether specified properties hold for all possible input combinations within the verification model.

This exercise uses a Half Adder to demonstrate both a successful proof and the detection of an intentional RTL bug.

## Directory Structure

```text
a.formal_verification_introduction/
├── formal/
│   └── half_adder_formal.sv
├── rtl/
│   ├── half_adder.sv
│   └── half_adder_bug.sv
├── half_adder.sby
├── half_adder_bug.sby
└── README.md
```

The `half_adder` implementation remains unchanged. A separate `half_adder_bug.sv` file is used to introduce an intentional design error without modifying the original RTL.

## Design Under Verification

The correct Half Adder implements the following Boolean equations:

```systemverilog
assign sum   = a ^ b;
assign carry = a & b;
```

The formal testbench instantiates the design and defines two properties:

```systemverilog
assert(sum == (a ^ b));
assert(carry == (a & b));
```

The inputs are declared using the `anyconst` attribute:

```systemverilog
(* anyconst *) logic a;
(* anyconst *) logic b;
```

This allows the formal engine to consider arbitrary input values rather than relying on manually selected simulation vectors.

## Formal Configuration

The SymbiYosys configuration uses:

```ini
[options]
mode prove
depth 1

[engines]
smtbmc boolector
```

- `mode prove`: requests a formal proof.
- `depth 1`: sets the initial bounded exploration depth.
- `smtbmc boolector`: uses the SMT-based model checker with Boolector.

The proof engine can also perform temporal induction to establish that the properties hold beyond the initial bounded check.

## Running the Correct Design

Activate OSS CAD Suite:

```bash
source ~/tools/oss-cad-suite/environment
```

Navigate to this exercise directory and run:

```bash
sby -f half_adder.sby
```

Expected result:

```text
Status: passed
successful proof by k-induction.
DONE (PASS, rc=0)
```

The generated status file contains:

```text
PASS 0 0
```

This confirms that both formal assertions hold for every possible combination of the two inputs.

## Detecting an Intentional RTL Bug

A second RTL implementation was created without modifying the original design.

In `rtl/half_adder_bug.sv`, the carry output intentionally uses OR instead of AND:

```systemverilog
assign carry = a | b;
```

The corresponding configuration, `half_adder_bug.sby`, reads this alternative RTL file while reusing the same formal testbench.

Run:

```bash
sby -f half_adder_bug.sby
```

Expected result:

```text
FAIL
```

The generated status file reports:

```text
FAIL 2 0
```

This failure is expected and demonstrates that formal verification can detect an incorrect implementation.

## Counterexample Analysis

The formal engine generates a counterexample identifying an input combination that violates an assertion.

The generated trace contains:

```systemverilog
UUT.a = 1'b0;
UUT.b = 1'b1;
```

For these inputs:

| Signal | Expected | Buggy implementation |
|---|---:|---:|
| `a` | 0 | 0 |
| `b` | 1 | 1 |
| `sum` | 1 | 1 |
| `carry` | 0 | 1 |

The sum property remains satisfied, but the carry property fails:

```systemverilog
assert(carry == (a & b));
```

This is because:

```text
0 AND 1 = 0
0 OR  1 = 1
```

The counterexample proves that the buggy implementation does not satisfy the specified Half Adder behavior.

Useful generated files include:

- `half_adder_bug/status`: final verification status.
- `half_adder_bug/engine_0/trace_tb.v`: generated testbench containing the counterexample inputs.
- `half_adder_bug/engine_0/trace.vcd`: waveform representation of the counterexample.
- `half_adder_bug/logfile.txt`: complete SymbiYosys execution log.

## Key Concepts Learned

- Formal verification checks properties mathematically rather than relying only on simulation vectors.
- `anyconst` allows the engine to explore arbitrary input values.
- Assertions describe the expected behavior of the design.
- SymbiYosys orchestrates the formal verification flow.
- Boolector acts as the SMT solver.
- A successful proof establishes that the specified properties hold within the verification model.
- A failed proof can produce a counterexample showing exactly how the design violates a property.
- Keeping correct and intentionally buggy RTL implementations in separate files makes experiments reproducible and avoids accidental modifications to the original design.

## Conclusion

The correct Half Adder passed formal verification, while the intentionally buggy implementation failed and produced a counterexample.

This exercise demonstrates one of the main advantages of formal verification: it can identify functional errors and provide concrete evidence of property violations, even when a conventional simulation testbench might not have exercised the problematic input combination.