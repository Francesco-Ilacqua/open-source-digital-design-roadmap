# Failure Handling

## Overview

This exercise explores how GitHub Actions handles failures during an automated RTL simulation workflow.

A Continuous Integration (CI) pipeline must detect errors, report unsuccessful jobs, and preserve useful debugging information.

Failure handling is an essential part of a reliable verification environment because a failed simulation should be clearly reported without losing the artifacts needed to investigate the problem.

## Objectives

- Understand how GitHub Actions detects failed steps.
- Learn how a failed step affects subsequent workflow steps.
- Understand the use of `if: always()`.
- Preserve simulation artifacts even when a test fails.
- Learn how to inspect failed workflow executions.

## Failure Handling in GitHub Actions

By default, when a workflow step fails, GitHub Actions skips subsequent steps in the same job.

For example:

```yaml
- name: Run RTL simulation
  run: make CIRCUIT=${{ matrix.circuit }}

- name: Upload simulation artifacts
  uses: actions/upload-artifact@v4
```

If the simulation fails, the artifact upload step is normally skipped.

This can be problematic because the simulation results may contain useful debugging information.

## Using if: always()

The `if: always()` condition allows a step to execute regardless of whether previous steps succeeded or failed.

In the regression workflow, artifact upload is configured as follows:

```yaml
- name: Upload simulation artifacts
  if: always()
  uses: actions/upload-artifact@v4
  with:
    name: regression-${{ matrix.circuit }}-artifacts
    path: |
      2.cocotb_simulation_verification/b.combinational_testing/results.xml
      2.cocotb_simulation_verification/b.combinational_testing/sim_build_${{ matrix.circuit }}/*.fst
    if-no-files-found: warn
    retention-days: 14
```

This configuration attempts to upload the available simulation artifacts even if the simulation step fails.

The `if-no-files-found: warn` option prevents missing artifact files from causing an additional failure.

## Inspecting a Failed Workflow

When a workflow execution fails:

1. Open the repository on GitHub.
2. Navigate to the Actions tab.
3. Select the failed workflow execution.
4. Open the failed job.
5. Inspect the logs of the failed step.
6. Identify the error reported by the simulator or Cocotb.

The logs help distinguish between different types of problems, such as:

- RTL compilation errors.
- Simulation errors.
- Cocotb assertion failures.
- Missing dependencies.
- Incorrect workflow configuration.

## Simulation Artifacts and Debugging

Even when a simulation fails, the workflow may produce useful artifacts:

| Artifact | Purpose |
|---|---|
| `results.xml` | Contains test execution results and failure information |
| `.fst` | Contains waveform data for signal-level debugging |

These files can be downloaded from the workflow execution page when the upload step succeeds.

The waveform can be inspected with GTKWave.

## Expected Results

A correctly configured workflow should:

- Report a failed simulation as a failed job.
- Skip ordinary subsequent steps after the failure.
- Execute the artifact upload step because of `if: always()`.
- Preserve available simulation results and waveforms.

## Key Concepts Learned

- Failure detection in CI pipelines.
- GitHub Actions step execution behavior.
- Conditional workflow execution with `if: always()`.
- Debugging failed automated simulations.
- Preserving artifacts for post-failure analysis.

## Next Exercise

The next exercise introduces badges and documentation, showing how to communicate the status of automated verification workflows directly in the repository README.