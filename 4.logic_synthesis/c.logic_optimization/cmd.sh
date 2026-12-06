#!/bin/bash

# ==========================================
# Logic Optimization - Before/After Comparison
# ==========================================

set -e

# Project paths
RTL="4.logic_synthesis/c.logic_optimization/rtl/logic_optimization_demo.sv"
REPORT_DIR="4.logic_synthesis/c.logic_optimization/reports"
NETLIST_DIR="4.logic_synthesis/c.logic_optimization/netlist"

# Create output directories
mkdir -p "$REPORT_DIR" "$NETLIST_DIR"

# Output files
BEFORE_LOG="$REPORT_DIR/before_optimization.log"
AFTER_LOG="$REPORT_DIR/after_optimization.log"
BEFORE_STAT="$REPORT_DIR/before_optimization_stat.txt"
AFTER_STAT="$REPORT_DIR/after_optimization_stat.txt"
DIFF_FILE="$REPORT_DIR/optimization_diff.txt"
NETLIST="$NETLIST_DIR/logic_optimization_netlist.v"

echo "=========================================="
echo " Yosys Logic Optimization Comparison"
echo "=========================================="

# Check RTL source
if [[ ! -f "$RTL" ]]; then
    echo "ERROR: RTL file not found: $RTL"
    exit 1
fi

# ------------------------------------------
# 1. Run synthesis before optimization
# ------------------------------------------

echo ""
echo "[1/4] Running Yosys BEFORE optimization..."

yosys -l "$BEFORE_LOG" -p "
    read_verilog -sv $RTL;
    hierarchy -top logic_optimization_demo;
    stat;
"

# Extract statistics
sed -n '/=== logic_optimization_demo ===/,/^[[:space:]]*$/p' \
    "$BEFORE_LOG" > "$BEFORE_STAT"

# ------------------------------------------
# 2. Run synthesis after optimization
# ------------------------------------------

echo ""
echo "[2/4] Running Yosys AFTER optimization..."

yosys -l "$AFTER_LOG" -p "
    read_verilog -sv $RTL;
    hierarchy -top logic_optimization_demo;
    opt;
    stat;
    write_verilog -noattr $NETLIST;
"

# Extract statistics
sed -n '/=== logic_optimization_demo ===/,/^[[:space:]]*$/p' \
    "$AFTER_LOG" > "$AFTER_STAT"

# ------------------------------------------
# 3. Compare statistics
# ------------------------------------------

echo ""
echo "[3/4] Comparing statistics..."

diff -u "$BEFORE_STAT" "$AFTER_STAT" > "$DIFF_FILE" || true

if [[ -s "$DIFF_FILE" ]]; then
    echo ""
    echo "Differences found:"
    cat "$DIFF_FILE"
else
    echo "No differences found in the extracted statistics."
fi

# ------------------------------------------
# 4. Summary
# ------------------------------------------

echo ""
echo "[4/4] Generated files:"
echo "  Before log:  $BEFORE_LOG"
echo "  After log:   $AFTER_LOG"
echo "  Before stat: $BEFORE_STAT"
echo "  After stat:  $AFTER_STAT"
echo "  Diff:        $DIFF_FILE"
echo "  Netlist:     $NETLIST"

echo ""
echo "Optimization comparison completed."
