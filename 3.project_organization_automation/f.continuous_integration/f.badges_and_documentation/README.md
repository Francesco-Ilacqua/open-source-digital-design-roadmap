# Badges and Documentation

## Overview

This exercise introduces GitHub Actions status badges and their integration into repository documentation.

Status badges provide an immediate visual indication of the health of Continuous Integration workflows.

They make it easier for developers and contributors to understand whether automated checks are passing or failing.

## Objectives

- Understand what GitHub Actions status badges are.
- Generate badges for repository workflows.
- Integrate badges into a Markdown README.
- Improve repository documentation and visibility.
- Understand the relationship between CI workflows and project documentation.

## GitHub Actions Badges

GitHub provides a badge for each workflow.

The general Markdown syntax is:

```markdown
![Workflow Name](https://github.com/USERNAME/REPOSITORY/actions/workflows/WORKFLOW_FILE/badge.svg)
```

## Repository Badges

The following badges are integrated into the main repository README:

```markdown
![CI Basics](https://github.com/Francesco-Ilacqua/open-source-digital-design-roadmap/actions/workflows/ci-basics.yml/badge.svg)

![RTL Simulation CI](https://github.com/Francesco-Ilacqua/open-source-digital-design-roadmap/actions/workflows/rtl-simulation.yml/badge.svg)

![RTL Regression CI](https://github.com/Francesco-Ilacqua/open-source-digital-design-roadmap/actions/workflows/rtl-regression.yml/badge.svg)
```

Each badge reports the status of its corresponding workflow.

## Expected Results

The repository README displays three workflow badges:

- CI Basics
- RTL Simulation CI
- RTL Regression CI

The badges update automatically according to the latest workflow status for the repository's default branch.

## Key Concepts Learned

- GitHub Actions status badges.
- Markdown image syntax.
- CI workflow status visualization.
- Repository documentation.
- Continuous Integration visibility.

## Conclusion

With this exercise, the Continuous Integration section is complete.

The repository now includes automated checks, RTL simulation, regression testing, artifact management, failure-handling documentation, and workflow status badges.