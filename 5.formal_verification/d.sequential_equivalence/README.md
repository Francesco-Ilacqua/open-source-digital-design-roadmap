# Exercise D – Sequential Equivalence

## Objective

The objective of this exercise is to understand and perform **sequential equivalence checking** using Yosys and SymbiYosys.

Unlike combinational equivalence, sequential equivalence verifies that two sequential circuits produce equivalent behavior over time, taking into account their internal state and clocked behavior.

In this exercise, a 1-bit register with a synchronous active-high reset is used as the reference design.

## Project Structure

```text
d.sequential_equivalence/
├── rtl/
│   ├── register_reference.sv
│   ├── register_alternative.sv
│   ├── register_bug.sv
│   └── register_formal.sv
├── scripts/
│   ├── register_equivalence.ys
│   └── register_bug_equivalence.ys
├── reports/
└── register_bug.sby
```

## 1. Reference Design

The reference implementation describes a 1-bit register with synchronous reset.

```systemverilog
module register_reference (
    input logic clk,
    input logic rst,
    input logic d,
    output logic q
);
    always_ff @(posedge clk) begin
        if (rst)
            q <= 1'b0;
        else
            q <= d;
    end
endmodule
```

At every rising edge of the clock:

- If `rst` is high, the register is cleared.
- Otherwise, the input `d` is stored in `q`.

## 2. Alternative Implementation

The alternative implementation separates the next-state logic from the sequential logic.

```systemverilog
module register_alternative (
    input logic clk,
    input logic rst,
    input logic d,
    output logic q
);
    logic next_q;

    assign next_q = rst ? 1'b0 : d;

    always_ff @(posedge clk) begin
        q <= next_q;
    end
endmodule
```

Although the RTL structure is different, both implementations describe the same sequential behavior.

## 3. Sequential Equivalence with Yosys

The equivalence check is performed using the Yosys formal equivalence commands.

The script `scripts/register_equivalence.ys` contains:

```tcl
read_verilog -sv 5.formal_verification/d.sequential_equivalence/rtl/register_reference.sv
read_verilog -sv 5.formal_verification/d.sequential_equivalence/rtl/register_alternative.sv

proc
opt

equiv_make register_reference register_alternative equiv_register

hierarchy -top equiv_register

equiv_simple
equiv_induct

tee -o 5.formal_verification/d.sequential_equivalence/reports/equivalence_status.txt equiv_status -assert
```

### Command explanation

| Command | Description |
|---|---|
| `read_verilog -sv` | Reads the SystemVerilog source files. |
| `proc` | Converts procedural blocks into internal hardware representations. |
| `opt` | Performs basic optimizations. |
| `equiv_make` | Creates an equivalence-checking module. |
| `hierarchy` | Checks and establishes the top-level module. |
| `equiv_simple` | Attempts to prove equivalence using SAT-based methods. |
| `equiv_induct` | Attempts an inductive proof for remaining equivalence points. |
| `equiv_status -assert` | Reports the equivalence status and fails if equivalence is not proven. |

### Run the equivalence check

From the repository root:

```bash
source ~/tools/oss-cad-suite/environment

yosys -l 5.formal_verification/d.sequential_equivalence/reports/equivalence.log \
    -s 5.formal_verification/d.sequential_equivalence/scripts/register_equivalence.ys
```

### Expected result

The equivalence check successfully proves the two implementations equivalent.

The report shows:

- 1 proven equivalence point.
- 0 unproven equivalence points.
- Equivalence successfully proven.

In this case, `equiv_simple` proves the output equivalence, so `equiv_induct` has no remaining unproven points to process.

## 4. Introducing a Design Bug

To test the verification flow, a faulty implementation is introduced.

The file `rtl/register_bug.sv` contains:

```systemverilog
module register_bug (
    input logic clk,
    input logic rst,
    input logic d,
    output logic q
);
    always_ff @(posedge clk) begin
        q <= d;
    end
endmodule
```

The bug is that the implementation ignores the reset input.

### Expected behavior

| rst | d | Reference next q | Bug next q |
|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 0 |
| 1 | 1 | 0 | 1 |

When `rst = 1` and `d = 1`, the implementations produce different next-state values.

This is a functional mismatch that formal verification should detect.

## 5. Equivalence Check with the Buggy Design

The script `scripts/register_bug_equivalence.ys` compares the reference implementation against the faulty implementation.

```tcl
read_verilog -sv 5.formal_verification/d.sequential_equivalence/rtl/register_reference.sv
read_verilog -sv 5.formal_verification/d.sequential_equivalence/rtl/register_bug.sv

proc
opt

equiv_make register_reference register_bug equiv_register_bug

hierarchy -top equiv_register_bug

equiv_simple
equiv_induct

tee -o 5.formal_verification/d.sequential_equivalence/reports/bug_equivalence_status.txt equiv_status -assert
```

Run it with:

```bash
yosys -l 5.formal_verification/d.sequential_equivalence/reports/bug_equivalence.log \
    -s 5.formal_verification/d.sequential_equivalence/scripts/register_bug_equivalence.ys
```

### Expected result

The equivalence check fails because the reset behavior is different.

The report identifies:

- 0 proven equivalence points.
- 1 unproven equivalence point.

The non-equivalence is detected by the formal tool.

## 6. Counterexample Generation with SymbiYosys

To investigate the failure at the signal level, a formal harness is used to compare the reference and buggy implementations.

The harness instantiates both designs with common inputs and asserts that their outputs remain equal.

SymbiYosys runs the formal verification using the Boolector SMT solver.

The configuration file `register_bug.sby` uses:

```ini
[options]
mode bmc
depth 5
multiclock on

[engines]
smtbmc boolector

[script]
read -formal -sv register_reference.sv register_bug.sv register_formal.sv
prep -top register_formal

[files]
rtl/register_reference.sv
rtl/register_bug.sv
rtl/register_formal.sv
```

Run the verification from the exercise directory:

```bash
sby -f register_bug.sby
```

### Expected result

SymbiYosys returns `FAIL` and generates a counterexample trace.

The trace is saved in the SBY result directory:

```text
register_bug/
└── engine_0/
    └── trace.vcd
```

The waveform can be inspected with GTKWave:

```bash
gtkwave register_bug/engine_0/trace.vcd
```

The counterexample demonstrates that the reference and buggy registers can produce different outputs when reset is asserted and the input is high.

## 7. Results

| Verification | Expected result |
|---|---|
| Reference vs. alternative (Yosys) | PASS |
| Reference vs. buggy implementation (Yosys) | FAIL |
| Reference vs. buggy implementation (SymbiYosys) | FAIL – counterexample generated |

## 8. Key Learnings

Through this exercise, the following concepts were explored:

- Sequential equivalence checking.
- Differences between RTL implementations with identical behavior.
- State-based formal verification.
- Yosys equivalence commands.
- Detecting reset-related design bugs.
- Counterexample generation using SymbiYosys.
- Inspecting formal traces with GTKWave.

**Conclusion:** Sequential equivalence checking makes it possible to verify that two RTL implementations behave identically over time, even when their internal coding structures differ. Formal counterexamples help identify the exact conditions under which two designs diverge.