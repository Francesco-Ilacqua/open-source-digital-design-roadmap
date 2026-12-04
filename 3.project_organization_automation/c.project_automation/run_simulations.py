
from pathlib import Path
import subprocess
from datetime import datetime


# --------------------------------------------------
# Project paths
# --------------------------------------------------

SCRIPT_DIR = Path(__file__).resolve().parent
PROJECTS_DIR = SCRIPT_DIR / "projects"
REPORTS_DIR = SCRIPT_DIR / "reports"


# --------------------------------------------------
# Simulation execution
# --------------------------------------------------

def run_simulation(project_dir):

    project_name = project_dir.name
    sim_dir = project_dir / "sim"
    makefile = sim_dir / "Makefile"

    print(f"\n[RUNNING] {project_name}")

    if not sim_dir.is_dir():
        print(f"[SKIPPED] Simulation directory not found")
        return "SKIPPED"

    if not makefile.is_file():
        print(f"[SKIPPED] Makefile not found")
        return "SKIPPED"

    try:
        result = subprocess.run(
            ["make"],
            cwd=sim_dir,
            capture_output=True,
            text=True
        )

        print(result.stdout)

        if result.stderr:
            print(result.stderr)

        if result.returncode == 0:
            print(f"[PASS] {project_name}")
            status = "PASS"
        else:
            print(f"[FAIL] {project_name}")
            status = "FAIL"

        # Save individual simulation log
        results_dir = project_dir / "results"
        results_dir.mkdir(parents=True, exist_ok=True)

        log_file = results_dir / "simulation.log"

        with log_file.open("w", encoding="utf-8") as log:
            log.write(result.stdout)
            log.write("\n")
            log.write(result.stderr)
            log.write(f"\nReturn code: {result.returncode}\n")

        return status

    except OSError as error:
        print(f"[ERROR] {error}")
        return "FAIL"


# --------------------------------------------------
# Report generation
# --------------------------------------------------

def generate_report(results):

    REPORTS_DIR.mkdir(parents=True, exist_ok=True)

    passed = sum(status == "PASS" for _, status in results)
    failed = sum(status == "FAIL" for _, status in results)
    skipped = sum(status == "SKIPPED" for _, status in results)

    report_file = REPORTS_DIR / "simulation_report.txt"

    with report_file.open("w", encoding="utf-8") as report:

        report.write("=" * 50 + "\n")
        report.write("       RTL SIMULATION REPORT\n")
        report.write("=" * 50 + "\n\n")

        report.write(
            f"Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n"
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
    print("       RTL SIMULATION AUTOMATION")
    print("=" * 50)

    if not PROJECTS_DIR.is_dir():
        print("[ERROR] Projects directory not found")
        return 1

    projects = sorted(
        path for path in PROJECTS_DIR.iterdir()
        if path.is_dir()
    )

    if not projects:
        print("[WARNING] No projects found.")
        return 0

    results = []

    for project in projects:
        status = run_simulation(project)
        results.append((project.name, status))

    # Generate global report
    generate_report(results)

    # Print summary
    passed = sum(status == "PASS" for _, status in results)
    failed = sum(status == "FAIL" for _, status in results)
    skipped = sum(status == "SKIPPED" for _, status in results)

    print("\n" + "=" * 50)
    print("Simulation Summary")
    print("=" * 50)

    print(f"Total projects: {len(results)}")
    print(f"Passed:         {passed}")
    print(f"Failed:         {failed}")
    print(f"Skipped:        {skipped}")

    print("=" * 50)

    return 1 if failed > 0 else 0


if __name__ == "__main__":
    raise SystemExit(main())
