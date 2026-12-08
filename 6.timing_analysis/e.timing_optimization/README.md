# Exercise E – Timing Optimization

## 1. Objective

The objective of this exercise is to investigate how different optimization techniques affect the timing and area of a synthesized digital circuit.

The experiments use:

- SystemVerilog RTL.
- Yosys for synthesis.
- ABC for combinational technology mapping.
- Nangate45 standard cells.
- OpenSTA for Static Timing Analysis.

The exercise compares a reference implementation against several optimization attempts.

The main lesson is that an optimization must be evaluated using the mapped netlist and timing reports. A simpler RTL expression or a larger standard cell does not necessarily produce a faster circuit.

## 2. Design under test

The design is a sequential circuit with three independent combinational functions.

It contains:

- Six registered inputs.
- Three registered outputs.
- A synchronous active-high reset.

The reference RTL is stored in:

`rtl/timing_optimization_reference.sv`

The working RTL is stored in:

`rtl/timing_optimization_demo.sv`

The reference design implements the following functions:

### Path A

`comb_a = (a_reg & b_reg) | c_reg`

This function implements an AND followed by an OR.

### Path B

The initial expression was:

`comb_b = ((d_reg ^ e_reg) & f_reg) | d_reg`

Using Boolean algebra:

`((d XOR e) AND f) OR d = (e AND f) OR d`

Therefore, the expression can be simplified to:

`comb_b = (e_reg & f_reg) | d_reg`

### Path C

The original expression was:

`comb_c = (a_reg | c_reg) & b_reg`

It is logically equivalent to:

`comb_c = (a_reg & b_reg) | (c_reg & b_reg)`

The reference RTL preserves the equivalent form used for the experiments.

## 3. Baseline synthesis and timing analysis

The reference design was synthesized and mapped to Nangate45 cells.

The synthesis flow was:

1. Read the SystemVerilog RTL.
2. Elaborate the design hierarchy.
3. Run generic synthesis without ABC.
4. Map flip-flops using `dfflibmap`.
5. Map combinational logic using ABC.
6. Clean the design.
7. Generate statistics and a mapped Verilog netlist.

The mapped netlist is:

`netlist/timing_optimization_reference.v`

The synthesis log is:

`reports/synthesis_reference.log`

### Baseline synthesis results

| Metric | Result |
|---|---:|
| Total cells | 28 |
| DFF_X1 | 9 |
| Total cell area | 54.796 |
| Sequential area | 40.698 |
| Sequential area percentage | 74.27% |

The mapped design contains:

- 1 AOI21_X1
- 9 DFF_X1
- 7 INV_X1
- 9 NOR2_X1
- 2 NOR3_X1

### Baseline timing constraints

The reference SDC file is:

`constraints_reference.sdc`

The clock period is `5.0ns`, with `0.1ns` clock uncertainty.

Input and output delays are set to `0.5ns`, and output loads are set to `5fF`.

The STA script is:

`scripts/run_reference_sta.tcl`

The report is:

`reports/sta_reference.log`

### Baseline timing results

The most critical reported paths have approximately:

| Metric | Result |
|---|---:|
| Worst data arrival time | 0.14ns |
| Worst slack | 4.72ns |
| Clock period | 5.00ns |

The critical paths include register-to-register paths in the logic associated with Paths A and C.

The path associated with Path B has a data arrival time of approximately `0.13ns`.

These results establish the reference against which the following experiments are compared.

## 4. Experiment 1 – Boolean simplification

The original Path B expression was:

`((d_reg ^ e_reg) & f_reg) | d_reg`

It was replaced with the equivalent expression:

`(e_reg & f_reg) | d_reg`

The simplification follows from the Boolean identity:

`((d XOR e) AND f) OR d = (e AND f) OR d`

Both versions were synthesized using the same Yosys and ABC flow.

### Result

The mapped synthesis statistics were identical:

| Metric | Original expression | Simplified expression |
|---|---:|---:|
| Total cells | 28 | 28 |
| Cell area | 54.796 | 54.796 |
| DFF_X1 | 9 | 9 |

The timing reports were also effectively identical.

### Conclusion

ABC had already discovered and implemented the simplified Boolean function during technology mapping.

This experiment demonstrates that source-level Boolean simplification does not necessarily produce a better mapped circuit when the synthesis tool already performs the same optimization.

## 5. Experiment 2 – Standard-cell drive strength

The Nangate45 library provides multiple drive-strength variants for several cells.

Examples include:

- NOR2_X1, NOR2_X2, NOR2_X4
- NOR3_X1, NOR3_X2, NOR3_X4
- AOI21_X1, AOI21_X2, AOI21_X4
- DFF_X1, DFF_X2

The objective was to investigate whether selecting stronger cells could reduce the critical-path delay.

Yosys ABC supports the `-dont_use` option to exclude specific cells from combinational mapping.

Several experiments were performed by excluding selected cells, including:

- AOI21_X1
- NOR2_X1
- NOR3_X1

A separate experiment used ABC's `-D` delay target.

### Results

One experiment excluding NOR2_X1 and NOR3_X1 produced:

| Metric | Reference | Alternative mapping |
|---|---:|---:|
| Total cells | 28 | 24 |
| Cell area | 54.796 | 55.594 |
| DFF_X1 | 9 | 9 |
| Worst slack | 4.72ns | 4.70ns |

The alternative mapping used stronger NOR2_X2 cells and different compound gates.

However, the worst reported slack became slightly worse.

Other mapping experiments also failed to produce a consistent timing improvement.

### Conclusion

Using stronger cells does not guarantee better timing.

The actual result depends on:

- The selected cell function.
- Input transition.
- Output load.
- Pin-specific timing arcs.
- The surrounding logic.
- The mapping decisions made by ABC.

A stronger cell may have a larger area and different timing characteristics. The complete mapped path must be evaluated rather than assuming that a larger drive-strength number always means a faster path.

## 6. Experiment 3 – Pipeline insertion

The next experiment investigated an architectural optimization: dividing Path B across additional pipeline stages.

The pipelined RTL is stored in:

`rtl/timing_optimization_demo.sv`

The mapped netlist is:

`netlist/timing_optimization_pipelined.v`

The synthesis report is:

`reports/synthesis_pipelined.log`

The STA report is:

`reports/sta_pipelined.log`

### Pipeline architecture

The original Path B function is:

`comb_b = (e_reg & f_reg) | d_reg`

The pipelined implementation introduces two intermediate registers:

- `and_reg`
- `d_delay`

The first stage computes:

`and_reg <= e_reg & f_reg`

The second register delays the other operand:

`d_delay <= d_reg`

The output is then computed using:

`y_b <= and_reg | d_delay`

This divides the combinational work into two clock-to-clock stages.

**Important:** this transformation adds one clock cycle of latency to `y_b` compared with the reference implementation. The other outputs retain their original latency.

### Pipelined synthesis results

| Metric | Reference | Pipelined |
|---|---:|---:|
| Total cells | 28 | 34 |
| DFF_X1 | 9 | 11 |
| Total cell area | 54.796 | 66.500 |
| Sequential area | 40.698 | 49.742 |

The area increase is approximately:

`(66.500 - 54.796) / 54.796 × 100 = 21.36%`

The additional two flip-flops account for much of the increase in sequential area.

### Pipelined timing results

The pipelined design was analyzed using the same clock period and timing constraints as the reference design.

The reported paths include:

| Path | Startpoint | Endpoint | Data arrival |
|---|---|---|---:|
| A/C path | c_reg | y_c | 0.14ns |
| A/C path | b_reg | y_a | 0.14ns |
| B stage 1 | f_reg | and_reg | 0.12ns |
| B stage 2 | d_delay | y_b | 0.12ns |
| B input register path | d_reg | d_delay | 0.11ns |

The overall worst slack remained approximately `4.72ns`.

The original Path B had a reported data arrival time of approximately `0.13ns`. In the pipelined design, the reported B-related stages have arrival times around `0.12ns`.

These values indicate that the selected logic has been divided into shorter stages. However, the overall critical paths still belong to the unchanged logic in Paths A and C.

The small difference between `0.13ns` and `0.12ns` should also be interpreted cautiously: the reports are rounded to two decimal places, and the complete timing behavior depends on the individual paths and their cell arcs.

### Conclusion

Pipeline insertion successfully divided Path B into additional stages, but it did not improve the overall worst slack of the design.

The transformation also:

- Increased cell area by approximately 21.4%.
- Added two flip-flops.
- Increased the latency of `y_b` by one clock cycle.
- Left the critical paths in the other logic functions largely unchanged.

For this particular design and set of constraints, the cost of the pipeline is not justified by the measured improvement.

This does not mean pipelining is ineffective. It means that pipeline insertion should target a genuinely critical path and should be evaluated against area, latency, throughput, and timing requirements.

## 7. Overall comparison

| Experiment | Area | Worst slack | Main observation |
|---|---:|---:|---|
| Reference | 54.796 | 4.72ns | Baseline |
| Boolean simplification | 54.796 | Approximately unchanged | ABC already optimized the expression |
| Stronger-cell mapping | 55.594 in one experiment | 4.70ns | No timing improvement |
| Pipeline insertion | 66.500 | 4.72ns | Shorter B stages, but higher area and latency |

## 8. Reproducibility

The main project files are organized as follows:

```text
e.timing_optimization/
├── README.md
├── constraints_reference.sdc
├── rtl/
│   ├── timing_optimization_demo.sv
│   └── timing_optimization_reference.sv
├── netlist/
│   ├── timing_optimization_reference.v
│   ├── timing_optimization_stronger.v
│   └── timing_optimization_pipelined.v
├── scripts/
│   ├── run_reference_sta.tcl
│   ├── run_stronger_sta.tcl
│   ├── run_pipelined_sta.tcl
│   └── synthesize_stronger_cells.ys
└── reports/
    ├── synthesis_reference.log
    ├── synthesis_pipelined.log
    ├── synthesis_stronger.log
    ├── sta_reference.log
    ├── sta_stronger.log
    ├── sta_comb_stronger.log
    ├── sta_pipelined.log
    └── comparison.txt
```

Some filenames may differ depending on which experimental versions are retained locally.

The Nangate45 Liberty file is installed outside the repository. Update the library path in scripts if the PDK is installed in a different location.

To reproduce the reference synthesis, run the Yosys synthesis flow used for the baseline and save the mapped netlist to `netlist/timing_optimization_reference.v`.

To reproduce the reference STA report:

```bash
sta -exit 6.timing_analysis/e.timing_optimization/scripts/run_reference_sta.tcl \
2>&1 | tee 6.timing_analysis/e.timing_optimization/reports/sta_reference.log
```

To reproduce the pipelined STA report:

```bash
sta -exit 6.timing_analysis/e.timing_optimization/scripts/run_pipelined_sta.tcl \
2>&1 | tee 6.timing_analysis/e.timing_optimization/reports/sta_pipelined.log
```

## 9. Final learning outcomes

This exercise demonstrates several important principles of timing optimization:

1. RTL simplification does not always improve the mapped netlist.
2. Stronger standard cells do not automatically provide better timing.
3. The critical path must be identified before attempting optimization.
4. Pipeline insertion can reduce logic depth per stage.
5. Pipeline insertion introduces additional registers, area, and latency.
6. The global worst slack may remain unchanged if another path becomes critical.
7. Synthesis statistics and STA reports must be evaluated together.

The most important result is that timing optimization is an iterative engineering process. Every proposed optimization must be verified on the synthesized implementation, not judged only by the appearance of the RTL.
