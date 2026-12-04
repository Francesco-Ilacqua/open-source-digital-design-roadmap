
import sys
import subprocess
from pathlib import Path

from load_config import load_config, validate_config


# Locate the main directories
SCRIPT_DIR = Path(__file__).resolve().parent
BASE_DIR = SCRIPT_DIR.parent

PROJECTS_DIR = BASE_DIR / "projects"
REPORTS_DIR = BASE_DIR / "reports"


def run_simulation(config):

    project_name = config["project_name"]
    project_dir = PROJECTS_DIR / project_name
    sim_dir = project_dir / "sim"

    makefile = sim_dir / "Makefile"

    # Check project directory
    if not project_dir.is_dir():
        raise FileNotFoundError(
            f"Project directory not found: {project_dir}"
        )

    if not makefile.is_file():
        raise FileNotFoundError(
            f"Makefile not found: {makefile}"
        )

    print(f"\n[RUNNING] {project_name}")

    # Prepare simulation arguments
    make_args = [
        "make",
        f"SIM={config['simulator']}",
        f"TOPLEVEL={config['top_level']}",
        f"TOPLEVEL_LANG={config['language']}",
        f"WAVES={1 if config['waves'] else 0}"
    ]

    try:
        # Execute simulation with timeout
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

        return_code = 1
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

    return return_code


def main():

    if len(sys.argv) != 2:
        print(
            "Usage: python run_configured_simulation.py <config_name>"
        )
        return 1

    config_name = sys.argv[1]

    try:
        # Load and validate configuration
        config = load_config(config_name)
        validate_config(config)

        print(f"[CONFIG] Loaded: {config_name}")

        # Run selected project
        return run_simulation(config)

    except (FileNotFoundError, ValueError) as error:
        print(f"[ERROR] {error}")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
