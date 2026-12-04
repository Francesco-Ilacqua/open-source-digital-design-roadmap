
#!/usr/bin/env bash

set -euo pipefail

# Check project name
if [ "$#" -ne 1 ]; then
    echo "Usage: ./create_project.sh <project_name>"
    exit 1
fi

PROJECT_NAME="$1"

echo "Creating project: $PROJECT_NAME"

# Create project directories
mkdir -p "$PROJECT_NAME"/{rtl,testbench,sim,docs,results}

# Create SystemVerilog RTL
cat > "$PROJECT_NAME/rtl/half_adder.sv" <<'EOF'
module half_adder (
    input  logic a,
    input  logic b,
    output logic sum,
    output logic carry
);

    assign sum   = a ^ b;
    assign carry = a & b;

endmodule
EOF

# Create Cocotb testbench
cat > "$PROJECT_NAME/testbench/test_half_adder.py" <<'EOF'
import itertools
import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_half_adder_exhaustive(dut):

    for a, b in itertools.product((0, 1), repeat=2):

        dut.a.value = a
        dut.b.value = b

        await Timer(1, unit="ns")

        expected_sum = a ^ b
        expected_carry = a & b

        actual_sum = int(dut.sum.value)
        actual_carry = int(dut.carry.value)

        assert actual_sum == expected_sum, (
            f"SUM ERROR: a={a}, b={b}, "
            f"expected={expected_sum}, got={actual_sum}"
        )

        assert actual_carry == expected_carry, (
            f"CARRY ERROR: a={a}, b={b}, "
            f"expected={expected_carry}, got={actual_carry}"
        )

    dut._log.info("All Half Adder tests passed!")
EOF

# Create Makefile
cat > "$PROJECT_NAME/sim/Makefile" <<'EOF'
SIM = icarus
TOPLEVEL_LANG = verilog

TOPLEVEL = half_adder
COCOTB_TEST_MODULES = test_half_adder

VERILOG_SOURCES = $(abspath ../rtl/half_adder.sv)

export PYTHONPATH := $(abspath ../testbench):$(PYTHONPATH)

WAVES = 1

include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: wave clean

wave:
	gtkwave sim_build/half_adder.fst

clean:
	rm -rf sim_build results.xml
EOF

# Create README
cat > "$PROJECT_NAME/README.md" <<EOF
# $PROJECT_NAME

A simple digital design project using SystemVerilog and Cocotb.

## Project structure

- \`rtl/\`: SystemVerilog design files
- \`testbench/\`: Cocotb Python testbenches
- \`sim/\`: Simulation Makefile
- \`docs/\`: Project documentation
- \`results/\`: Simulation results

## Requirements

- Icarus Verilog
- Cocotb
- GTKWave

## Run simulation

From the \`sim/\` directory:

\`\`\`bash
make
\`\`\`

## View waveform

\`\`\`bash
make wave
\`\`\`

## Clean generated files

\`\`\`bash
make clean
\`\`\`
EOF

echo ""
echo "Project created successfully!"
echo ""
tree "$PROJECT_NAME" 2>/dev/null || find "$PROJECT_NAME" -maxdepth 2 -type f
