
import json
from pathlib import Path


# Get the directory containing this script
SCRIPT_DIR = Path(__file__).resolve().parent

# Get the configuration directory
CONFIG_DIR = SCRIPT_DIR.parent / "config"


def load_config(config_name):
    """
    Load a JSON configuration file.
    """

    config_file = CONFIG_DIR / f"{config_name}.json"

    if not config_file.is_file():
        raise FileNotFoundError(
            f"Configuration file not found: {config_file}"
        )

    with config_file.open("r", encoding="utf-8") as file:
        config = json.load(file)

    if not isinstance(config, dict):
        raise ValueError("Configuration must be a JSON object")

    return config


def validate_config(config):
    """
    Validate configuration fields and values.
    """

    required_fields = [
        "project_name",
        "simulator",
        "top_level",
        "language",
        "waves",
        "timeout"
    ]

    # Check required fields
    for field in required_fields:
        if field not in config:
            raise ValueError(
                f"Missing required configuration field: {field}"
            )

    # Validate project name
    if not isinstance(config["project_name"], str):
        raise ValueError("'project_name' must be a string")

    if not config["project_name"].strip():
        raise ValueError("'project_name' cannot be empty")

    # Validate simulator
    if config["simulator"] not in ["icarus"]:
        raise ValueError("Unsupported simulator")

    # Validate top-level module
    if not isinstance(config["top_level"], str):
        raise ValueError("'top_level' must be a string")

    if not config["top_level"].strip():
        raise ValueError("'top_level' cannot be empty")

    # Validate HDL language
    if config["language"] not in ["verilog", "systemverilog"]:
        raise ValueError("Unsupported HDL language")

    # Validate waveform setting
    if not isinstance(config["waves"], bool):
        raise ValueError("'waves' must be true or false")

    # Validate timeout
    if (
        isinstance(config["timeout"], bool)
        or not isinstance(config["timeout"], int)
        or config["timeout"] <= 0
    ):
        raise ValueError("'timeout' must be a positive integer")

    return True


def main():

    import sys

    if len(sys.argv) != 2:
        print("Usage: python load_config.py <config_name>")
        return 1

    config_name = sys.argv[1]

    try:
        config = load_config(config_name)
        validate_config(config)

        print("=" * 40)
        print("CONFIGURATION LOADED")
        print("=" * 40)

        for key, value in config.items():
            print(f"{key}: {value}")

        print("=" * 40)
        print("Configuration is valid!")

        return 0

    except (FileNotFoundError, json.JSONDecodeError, ValueError) as error:
        print(f"[ERROR] {error}")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
