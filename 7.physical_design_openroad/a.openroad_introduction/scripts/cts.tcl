
# Stage 7D - Clock Tree Synthesis

# Load the placed design and timing constraints
source scripts/placement.tcl
read_sdc constraints/register_bank.sdc

# Configure clock routing parasitics
set platform "/opt/OpenROAD-flow-scripts/flow/platforms/nangate45"
source "$platform/setRC.tcl"

# Build the clock tree
clock_tree_synthesis \
    -root_buf CLKBUF_X3 \
    -buf_list {CLKBUF_X3} \
    -wire_unit 20

# Report CTS statistics
report_cts -out_file reports/cts_report.rpt

# Report clock skew
report_clock_skew

# Estimate parasitics after CTS
estimate_parasitics -placement

# Save results
write_def results/register_bank_cts.def
write_db results/register_bank_cts.odb

puts "Clock Tree Synthesis completed successfully."
