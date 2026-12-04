# 2:1 Multiplexer — Cocotb Verification

## Objective

Verify a combinational 2:1 multiplexer using Cocotb and Icarus Verilog.

The testbench applies every possible combination of the three one-bit inputs
`a`, `b`, and `sel`. Since there are three binary inputs, the test space
contains:

\[
2^3 = 8
\]

The expected behavior is:

\[
y = (\overline{sel} \land a) \lor (sel \land b)
\]

Equivalently:

- `sel = 0` selects `a`.
- `sel = 1` selects `b`.

## Run the simulation

From this directory, execute:

```bash
make
```

Cocotb compiles `mux2to1.sv`, runs `test_mux2to1.py`, and reports the test
result in the terminal.

To remove generated build files:

```bash
make clean
```

## Testbench approach

The Python testbench uses `itertools.product` to generate all eight input
combinations. For each combination, it:

1. Drives `a`, `b`, and `sel`.
2. Waits for the combinational logic to settle.
3. Calculates the expected output using a Python reference expression.
4. Compares the DUT output with the expected value using an assertion.

A successful run confirms that all eight input combinations produce the
expected output.

## Expected result

The test should pass with **8/8 input combinations checked**.

If the RTL implementation is changed so that an output is incorrect, the
assertion reports the input combination that caused the failure.
