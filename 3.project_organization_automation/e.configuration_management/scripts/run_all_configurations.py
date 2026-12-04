
import subprocess
from datetime import datetime
from pathlib import Path

from load_config import load_config, validate_config


# Locate project directories
SCRIPT_DIR = Path(__file__).resolve().parent
BASE_DIR = SCRIPT_DIR.parent

CONFIG_DIR = BASE_DIR / "config"
PROJECTS_DIR = BASE_DIR / "projects"
REPORTS_DIR = BASE_DIR / "reports"


def run_simulation(config):

    project_name = config["project_name"]
    project_dir = PROJECTS_DIR / project_name
    sim_dir = project_dir / "sim"
    makefile = sim_dir / "Makefile"

    if not project_dir.is_dir():
        raise FileNotFoundError(
            f"Project directory not found: {project_dir}"
        )

    if not makefile.is_file():
        raise FileNotFoundError(
            f"Makefile not found: {makefile}"
        )

    print(f"\n[RUNNING] {project_name}")

    make_args = [
        "make",
        f"SIM={config['simulator']}",
        f"TOPLEVEL={config['top_level']}",
        f"TOPLEVEL_LANG={config['language']}",
        f"WAVES={1 if config['waves'] else 0}"
    ]

    try:
        result = subprocess.run(
            make_args,
            cwd=sim_dir,
            capture_output=True,
            text=True,
            timeout=config["timeout"]
        )

        print(result.stdout)

        if result.stderr:
            print(result.stderr)

        return_code = result.returncode
        status = "PASS" if return_code == 0 else "FAIL"

        log_content = (
            result.stdout
            + "\n"
            + result.stderr
            + f"\nReturn code: {return_code}\n"
        )

    except subprocess.TimeoutExpired as error:

        print(
            f"[ERROR] Simulation timeout exceeded "
            f"({config['timeout']} seconds)"
        )

        stdout = error.stdout or ""
        stderr = error.stderr or ""

        if isinstance(stdout, bytes):
            stdout = stdout.decode(errors="replace")

        if isinstance(stderr, bytes):
            stderr = stderr.decode(errors="replace")

        status = "FAIL"

        log_content = (
            stdout
            + "\n"
            + stderr
            + f"\nTIMEOUT: exceeded {config['timeout']} seconds\n"
        )

    # Save simulation log
    results_dir = project_dir / "results"
    results_dir.mkdir(parents=True, exist_ok=True)

    log_file = results_dir / "simulation.log"

    with log_file.open("w", encoding="utf-8") as file:
        file.write(log_content)

    print(f"[{status}] {project_name}")

    return status


def generate_report(results):

    REPORTS_DIR.mkdir(parents=True, exist_ok=True)

    passed = sum(status == "PASS" for _, status in results)
    failed = sum(status == "FAIL" for _, status in results)

    report_file = REPORTS_DIR / "configuration_regression_report.txt"

    with report_file.open("w", encoding="utf-8") as report:

        report.write("=" * 50 + "\n")
        report.write("CONFIGURATION REGRESSION REPORT\n")
        report.write("=" * 50 + "\n\n")

        report.write(
            f"Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n"
        )

        for config_name, status in results:
            report.write(f"{config_name}: {status}\n")

        report.write("\n" + "-" * 50 + "\n")
        report.write(f"Total configurations: {len(results)}\n")
        report.write(f"Passed: {passed}\n")
        report.write(f"Failed: {failed}\n")
        report.write("-" * 50 + "\n")

    print(f"\n[REPORT] Generated: {report_file}")


def main():

    print("=" * 50)
    print("CONFIGURATION REGRESSION TESTING")
    print("=" * 50)

    # Find all project configurations
    # default.json is a template, not a runnable project
    config_files = sorted(
        path for path in CONFIG_DIR.glob("*.json")
        if path.stem != "default"
    )

    if not config_files:
        print("[WARNING] No project configurations found.")
        return 0

    results = []

    for config_file in config_files:

        config_name = config_file.stem

        print(f"\n[CONFIG] Loading {config_name}")

        try:
            config = load_config(config_name)
            validate_config(config)

            status = run_simulation(config)

        except (FileNotFoundError, ValueError, OSError) as error:
            print(f"[ERROR] {error}")
            status = "FAIL"

        results.append((config_name, status))

    generate_report(results)

    passed = sum(status == "PASS" for _, status in results)
    failed = sum(status == "FAIL" for _, status in results)

    print("\n" + "=" * 50)
    print("REGRESSION SUMMARY")
    print("=" * 50)
    print(f"Total:  {len(results)}")
    print(f"Passed: {passed}")
    print(f"Failed: {failed}")
    print("=" * 50)

    return 1 if failed > 0 else 0


if __name__ == "__main__":
    raise SystemExit(main())
