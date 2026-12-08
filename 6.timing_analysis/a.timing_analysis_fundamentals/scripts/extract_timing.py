
from pathlib import Path
import re


# ============================================================
# CONFIGURATION
# ============================================================

LIBERTY = Path(
    "/home/fx/pdk/NanGate45-Synopsys-Enablement/"
    "NanGate45/lib/NangateOpenCellLibrary_typical.lib"
)

CELL_NAMES = ["AND2_X1", "OR2_X1"]


# ============================================================
# LIBERTY PARSING
# ============================================================

def extract_cell(text, cell_name):
    """Extract the complete definition of a cell."""

    match = re.search(
        rf"cell\s*\(\s*{re.escape(cell_name)}\s*\)\s*\{{",
        text
    )

    if not match:
        raise ValueError(f"Cell {cell_name} not found")

    start = match.start()
    brace_start = text.find("{", match.start())

    depth = 0

    for index in range(brace_start, len(text)):
        if text[index] == "{":
            depth += 1
        elif text[index] == "}":
            depth -= 1

            if depth == 0:
                return text[start:index + 1]

    raise ValueError(f"Unclosed cell definition: {cell_name}")


def extract_timing_table(cell, timing_type):
    """Extract the complete timing matrix from a Liberty table."""

    match = re.search(
        rf"{timing_type}\s*\([^)]*\)\s*\{{(.*?)\n\s*\}}",
        cell,
        re.DOTALL
    )

    if not match:
        return None

    block = match.group(1)

    index1_match = re.search(
        r'index_1\s*\("([^"]+)"\)',
        block
    )

    index2_match = re.search(
        r'index_2\s*\("([^"]+)"',
        block
    )

    values_match = re.search(
        r'values\s*\((.*?)\)',
        block,
        re.DOTALL
    )

    if not all((index1_match, index2_match, values_match)):
        return None

    input_transitions = [
        float(value.strip())
        for value in index1_match.group(1).split(",")
    ]

    output_loads = [
        float(value.strip())
        for value in index2_match.group(1).split(",")
    ]

    rows = re.findall(
        r'"([^"]+)"',
        values_match.group(1)
    )

    timing_matrix = [
        [
            float(value.strip())
            for value in row.split(",")
        ]
        for row in rows
    ]

    if len(timing_matrix) != len(input_transitions):
        raise ValueError(
            "Timing matrix row count does not match index_1"
        )

    for row in timing_matrix:
        if len(row) != len(output_loads):
            raise ValueError(
                "Timing matrix column count does not match index_2"
            )

    return input_transitions, output_loads, timing_matrix


# ============================================================
# CELL TIMING ANALYSIS
# ============================================================

def analyze_cell(text, cell_name):
    """Analyze rise and fall timing for one standard cell."""

    cell = extract_cell(text, cell_name)

    print("\n" + "=" * 75)
    print(f"Timing analysis for cell: {cell_name}")
    print("=" * 75)

    for timing_type in ("cell_rise", "cell_fall"):

        result = extract_timing_table(cell, timing_type)

        if result is None:
            print(f"\n{timing_type}: data not found")
            continue

        transitions, loads, matrix = result

        print(f"\n{timing_type}")
        print("All delays are expressed in ps")
        print(f"{'Slew / Load':>12}", end="")

        for load in loads:
            print(f"{load:11.4f}", end="")

        print()
        print("-" * (12 + 11 * len(loads)))

        for slew, row in zip(transitions, matrix):

            print(f"{slew * 1000:12.4f}", end="")

            for delay in row:
                print(f"{delay * 1000:11.2f}", end="")

            print()


# ============================================================
# CELL COMPARISON
# ============================================================

def compare_cells(text, cell_names):
    """Compare two cells across all slew and load combinations."""

    if len(cell_names) != 2:
        raise ValueError("Exactly two cells are required")

    cell_a = extract_cell(text, cell_names[0])
    cell_b = extract_cell(text, cell_names[1])

    print("\n" + "=" * 85)
    print(f"Cell comparison: {cell_names[0]} vs {cell_names[1]}")
    print("=" * 85)

    for timing_type in ("cell_rise", "cell_fall"):

        result_a = extract_timing_table(cell_a, timing_type)
        result_b = extract_timing_table(cell_b, timing_type)

        if result_a is None or result_b is None:
            print(f"\nCannot compare {timing_type}: missing data")
            continue

        slews_a, loads_a, matrix_a = result_a
        slews_b, loads_b, matrix_b = result_b

        if len(slews_a) != len(slews_b):
            print(f"\nCannot compare {timing_type}: different slew counts")
            continue

        if len(loads_a) != len(loads_b):
            print(f"\nCannot compare {timing_type}: different load counts")
            continue

        if any(
            abs(a - b) > 1e-12
            for a, b in zip(slews_a, slews_b)
        ):
            print(f"\nCannot compare {timing_type}: different input transitions")
            continue

        if any(
            abs(a - b) > 1e-12
            for a, b in zip(loads_a, loads_b)
        ):
            print(f"\nCannot compare {timing_type}: different output loads")
            continue

        print(f"\n{timing_type}")

        print(
            f"{'Input slew':>12} | "
            f"{'Load':>10} | "
            f"{cell_names[0] + ' (ps)':>15} | "
            f"{cell_names[1] + ' (ps)':>15} | "
            f"{'Faster':>10} | "
            f"{'Improvement':>12}"
        )

        print("-" * 95)

        for slew, row_a, row_b in zip(
            slews_a, matrix_a, matrix_b
        ):

            for load, delay_a, delay_b in zip(
                loads_a, row_a, row_b
            ):

                delay_a_ps = delay_a * 1000
                delay_b_ps = delay_b * 1000

                if delay_a_ps < delay_b_ps:
                    faster = cell_names[0]
                elif delay_b_ps < delay_a_ps:
                    faster = cell_names[1]
                else:
                    faster = "Equal"

                if delay_b_ps != 0:
                    improvement = (
                        (delay_b_ps - delay_a_ps) / delay_b_ps
                    ) * 100
                else:
                    improvement = 0.0

                print(
                    f"{slew * 1000:12.4f} | "
                    f"{load:10.4f} | "
                    f"{delay_a_ps:15.2f} | "
                    f"{delay_b_ps:15.2f} | "
                    f"{faster:>10} | "
                    f"{improvement:11.2f}%"
                )

# =====================
#analyze_delay_extremes
# =====================


def analyze_delay_extremes(text, cell_name):
    """Find minimum, maximum and average delay in each timing matrix."""

    cell = extract_cell(text, cell_name)

    print("\n" + "=" * 75)
    print(f"Delay extremes for cell: {cell_name}")
    print("=" * 75)

    for timing_type in ("cell_rise", "cell_fall"):

        result = extract_timing_table(cell, timing_type)

        if result is None:
            print(f"\n{timing_type}: data not found")
            continue

        slews, loads, matrix = result

        # Collect every delay and its corresponding conditions
        points = []

        for i, row in enumerate(matrix):
            for j, delay in enumerate(row):
                points.append({
                    "delay": delay,
                    "slew": slews[i],
                    "load": loads[j]
                })

        minimum = min(points, key=lambda point: point["delay"])
        maximum = max(points, key=lambda point: point["delay"])

        average = sum(
            point["delay"] for point in points
        ) / len(points)

        print(f"\n{timing_type}")

        print(
            f"Minimum delay: {minimum['delay'] * 1000:.2f} ps"
        )
        print(
            f"  Input slew: {minimum['slew'] * 1000:.4f} ps"
        )
        print(
            f"  Output load: {minimum['load']:.4f} fF"
        )

        print(
            f"Maximum delay: {maximum['delay'] * 1000:.2f} ps"
        )
        print(
            f"  Input slew: {maximum['slew'] * 1000:.4f} ps"
        )
        print(
            f"  Output load: {maximum['load']:.4f} fF"
        )

        print(
            f"Average delay: {average * 1000:.2f} ps"
        )

        print(f"Analyzed points: {len(points)}")



# ============================================================
# MAIN
# ============================================================

def main():
    """Run timing analysis and cell comparison."""

    if not LIBERTY.exists():
        raise FileNotFoundError(
            f"Liberty library not found: {LIBERTY}"
        )

    text = LIBERTY.read_text()

    # Analyze each selected cell
    for cell_name in CELL_NAMES:
        analyze_cell(text, cell_name)

    for cell_name in CELL_NAMES:
        analyze_delay_extremes(text, cell_name)

    # Compare all timing conditions
    compare_cells(text, CELL_NAMES)

    print("\n" + "=" * 75)
    print("Timing analysis completed.")
    print("=" * 75)


if __name__ == "__main__":
    main()
