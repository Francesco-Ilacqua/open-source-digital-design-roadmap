
#!/usr/bin/env bash

set -euo pipefail

# Check project name
if [[ $# -lt 1 ]]; then
    echo "Usage: ./create_project.sh <project_name>"
    exit 1
fi

PROJECT_NAME="$1"

# Create project directories
echo "Creating project: ${PROJECT_NAME}"

mkdir -p "${PROJECT_NAME}"/{rtl,testbench,sim,docs}

# Create placeholder files
touch "${PROJECT_NAME}/rtl/.gitkeep"
touch "${PROJECT_NAME}/testbench/.gitkeep"
touch "${PROJECT_NAME}/sim/.gitkeep"
touch "${PROJECT_NAME}/docs/.gitkeep"

# Create README
cat > "${PROJECT_NAME}/README.md" <<EOF
# ${PROJECT_NAME}

## Project Structure

- \`rtl/\`: SystemVerilog RTL source files.
- \`testbench/\`: Cocotb verification files.
- \`sim/\`: Simulation configuration and results.
- \`docs/\`: Project documentation.

## Tools

- SystemVerilog
- Cocotb
- Icarus Verilog
- GTKWave

## Usage

Project-specific build and simulation instructions will be added here.
EOF

echo
echo "Project created successfully!"
echo
tree "${PROJECT_NAME}" 2>/dev/null || find "${PROJECT_NAME}" -print
