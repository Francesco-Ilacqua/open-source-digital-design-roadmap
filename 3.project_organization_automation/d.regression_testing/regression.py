
from pathlib import Path
import subprocess
from datetime import datetime


# --------------------------------------------------
# Project configuration
# --------------------------------------------------

SCRIPT_DIR = Path(__file__).resolve().parent

PROJECTS_DIR = SCRIPT_DIR / "projects"
REPORTS_DIR = SCRIPT_DIR / "reports"


# --------------------------------------------------
# Run regression for one project
# --------------------------------------------------

def run_project(project_dir):

    project_name = project_dir.name
    sim_dir = project_dir / "sim"
    makefile = sim_dir / "Makefile"

    results_dir = project_dir / "results"
    results_dir.mkdir(parents=True, exist_ok=True)

    log_file = results_dir / "regression.log"

    print(f"\n[RUNNING] {project_name}")

    # Check simulation directory
    if not sim_dir.is_dir():
        print("[SKIPPED] Simulation directory not found")
        return "SKIPPED"

    # Check Makefile
    if not makefile.is_file():
        print("[SKIPPED] Makefile not found")
        return "SKIPPED"

    try:

        # Execute regression tests
        result = subprocess.run(
            ["make"],
            cwd=sim_dir,
            capture_output=True,
            text=True
        )

        # Print simulation output
        print(result.stdout)

        if result.stderr:
            print(result.stderr)

        # Save individual log
        with log_file.open("w", encoding="utf-8") as log:
            log.write("REGRESSION LOG\n")
            log.write(f"Project: {project_name}\n")
            log.write(f"Date: {datetime.now().astimezone()}\n")
            log.write("=" * 50 + "\n")
            log.write(result.stdout)
            log.write("\n")
            log.write(result.stderr)
            log.write(f"\nReturn code: {result.returncode}\n")

        # Evaluate result
        if result.returncode == 0:
            print(f"[PASS] {project_name}")
            return "PASS"

        print(f"[FAIL] {project_name}")
        return "FAIL"

    except OSError as error:

        print(f"[ERROR] Could not execute {project_name}: {error}")

        with log_file.open("w", encoding="utf-8") as log:
            log.write(f"Execution error: {error}\n")

        return "FAIL"


# --------------------------------------------------
# Generate regression report
# --------------------------------------------------

def generate_report(results):

    REPORTS_DIR.mkdir(parents=True, exist_ok=True)

    passed = sum(status == "PASS" for _, status in results)
    failed = sum(status == "FAIL" for _, status in results)
    skipped = sum(status == "SKIPPED" for _, status in results)

    report_file = REPORTS_DIR / "regression_report.txt"

    with report_file.open("w", encoding="utf-8") as report:

        report.write("=" * 50 + "\n")
        report.write("           REGRESSION TEST REPORT\n")
        report.write("=" * 50 + "\n\n")

        report.write(
            f"Date: {datetime.now().astimezone()}\n\n"
        )

        for project_name, status in results:

            report.write(f"Project: {project_name}\n")
            report.write(f"Status:  {status}\n\n")

        report.write("-" * 50 + "\n")
        report.write(f"Total projects: {len(results)}\n")
        report.write(f"Passed:         {passed}\n")
        report.write(f"Failed:         {failed}\n")
        report.write(f"Skipped:        {skipped}\n")
        report.write("-" * 50 + "\n")

    print(f"\n[REPORT] Generated: {report_file}")


# --------------------------------------------------
# Main function
# --------------------------------------------------

def main():

    print("=" * 50)
    print("          REGRESSION TEST RUNNER")
    print("=" * 50)

    if not PROJECTS_DIR.is_dir():
        print("[ERROR] Projects directory not found")
        return 1

    # Discover projects
    projects = sorted(
        path for path in PROJECTS_DIR.iterdir()
        if path.is_dir()
    )

    if not projects:
        print("[WARNING] No projects found")
        return 1

    results = []

    # Execute every project
    for project in projects:

        status = run_project(project)

        results.append((project.name, status))

    # Generate global report
    generate_report(results)

    # Calculate statistics
    passed = sum(status == "PASS" for _, status in results)
    failed = sum(status == "FAIL" for _, status in results)
    skipped = sum(status == "SKIPPED" for _, status in results)

    # Print summary
    print("\n" + "=" * 50)
    print("REGRESSION SUMMARY")
    print("=" * 50)

    print(f"Total projects: {len(results)}")
    print(f"Passed:         {passed}")
    print(f"Failed:         {failed}")
    print(f"Skipped:        {skipped}")

    print("=" * 50)

    # Return failure if at least one project failed
    return 1 if failed > 0 else 0


# --------------------------------------------------
# Entry point
# --------------------------------------------------

if __name__ == "__main__":
    raise SystemExit(main())
