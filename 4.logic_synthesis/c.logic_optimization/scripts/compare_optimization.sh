#!/bin/bash

set -e

RTL="4.logic_synthesis/c.logic_optimization/rtl/logic_optimization_demo.sv"
REPORT_DIR="4.logic_synthesis/c.logic_optimization/reports"
NETLIST_DIR="4.logic_synthesis/c.logic_optimization/netlist"

mkdir -p "$REPORT_DIR" "$NETLIST_DIR"

BEFORE_LOG="$REPORT_DIR/before_optimization.log"
AFTER_LOG="$REPORT_DIR/after_optimization.log"

BEFORE_STAT="$REPORT_DIR/before_optimization_stat.txt"
AFTER_STAT="$REPORT_DIR/after_optimization_stat.txt"

DIFF_FILE="$REPORT_DIR/optimization_diff.txt"

NETLIST="$NETLIST_DIR/logic_optimization_netlist.v"

echo "=========================================="
echo " Yosys Logic Optimization Comparison"
echo "=========================================="

if [[ ! -f "$RTL" ]]; then
    echo "ERROR: RTL file not found"
    exit 1
fi

echo "[1/3] Running Yosys BEFORE optimization..."

yosys -l "$BEFORE_LOG" -p "
    read_verilog -sv $RTL;
    hierarchy -top logic_optimization_demo;
    tee -o $BEFORE_STAT stat;
"

echo "[2/3] Running Yosys AFTER optimization..."

yosys -l "$AFTER_LOG" -p "
    read_verilog -sv $RTL;
    hierarchy -top logic_optimization_demo;
    opt;
    tee -o $AFTER_STAT stat;
    write_verilog -noattr $NETLIST;
"

echo "[3/3] Comparing statistics..."

diff -u "$BEFORE_STAT" "$AFTER_STAT" > "$DIFF_FILE" || true

if [[ -s "$DIFF_FILE" ]]; then
    echo ""
    echo "Differences found:"
    cat "$DIFF_FILE"
else
    echo "No differences found."
fi

echo ""
echo "Generated reports:"
echo "  $BEFORE_STAT"
echo "  $AFTER_STAT"
echo "  $DIFF_FILE"

echo ""
echo "Optimization comparison completed."
