# Exercise A – GitHub Actions Basics

## 1. Overview

This exercise introduces the fundamentals of **GitHub Actions**, GitHub's built-in automation and Continuous Integration (CI) platform.

The goal is to create a first automated workflow that runs whenever changes are pushed to the repository or a Pull Request is opened.

## 2. Learning Objectives

- Understand the basic structure of a GitHub Actions workflow.
- Learn how to define workflow triggers.
- Understand jobs, runners and steps.
- Execute shell commands automatically.
- Monitor workflow execution through the GitHub Actions interface.

## 3. Project Structure

```text
a.github_actions_basics/
├── README.md
└── ci-basics.yml
```

The operational workflow is stored in the repository's `.github/workflows/` directory.

## 4. Workflow Configuration

The workflow is defined in `ci-basics.yml`.

It includes:

- `name`: workflow name.
- `on`: events that trigger the workflow.
- `jobs`: collection of jobs to execute.
- `runs-on`: virtual machine used to run the job.
- `steps`: individual operations.
- `uses`: invokes an existing GitHub Action.
- `run`: executes a shell command.

## 5. Workflow Triggers

The workflow is configured to run on:

- `push`: when changes are pushed to the `main` branch.
- `pull_request`: when a Pull Request targets the `main` branch.
- `workflow_dispatch`: allows manual execution from GitHub.

## 6. Executed Operations

The workflow performs the following operations:

1. Checks out the repository using `actions/checkout`.
2. Prints a welcome message.
3. Displays the repository structure.
4. Checks that `README.md` exists.

## 7. Execution

To publish changes to GitHub:

```bash
git add .github/workflows/ci-basics.yml
git commit -m "Add first GitHub Actions workflow"
git push
```

The workflow can be monitored from:

**GitHub Repository → Actions → CI Basics**

## 8. Expected Result

All workflow steps should complete successfully.

A green check mark indicates that the workflow completed without errors.

## 9. Key Concepts Learned

- Continuous Integration fundamentals.
- YAML workflow configuration.
- GitHub Actions triggers.
- Jobs, runners and steps.
- Automated repository checks.
- Workflow execution and monitoring.

## 10. Next Exercise

**Exercise B – Automated Simulation**

The next exercise will extend this workflow by installing Python, Icarus Verilog and Cocotb, then automatically compiling and simulating RTL designs.