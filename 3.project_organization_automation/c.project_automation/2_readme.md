## Simulation Reports

The automation script generates both individual simulation logs and a global simulation report.

### Individual Logs

Each project stores its simulation output inside its `results/` directory.

```text
projects/
└── half_adder_project/
    └── results/
        └── simulation.log
```

### Global Report

A summary report is automatically generated inside the `reports/` directory.

```text
reports/
└── simulation_report.txt
```

The report contains:

- Project names
- Simulation status (PASS, FAIL, SKIPPED)
- Total number of projects
- Number of successful simulations
- Number of failed simulations
- Number of skipped projects

Run the automation script to generate an updated report:

```bash
python3 run_simulations.py
```