# ============================================================
# Stage 7A - Load and link the Nangate45 mapped design
# Run inside the OpenROAD container.
# ============================================================

set platform "/opt/OpenROAD-flow-scripts/flow/platforms/nangate45"

# Physical technology and standard-cell abstracts
read_lef "$platform/lef/NangateOpenCellLibrary.tech.lef"
read_lef "$platform/lef/NangateOpenCellLibrary.macro.mod.lef"

# Timing library
read_liberty "$platform/lib/NangateOpenCellLibrary_typical.lib"

# Mapped gate-level netlist
read_verilog netlist/register_bank_mapped.v

# Resolve cell instances against the loaded libraries
link_design register_bank

# Save a cell-usage report
report_cell_usage -file reports/openroad_cell_usage.rpt

# Save the linked OpenDB database
write_db results/register_bank_linked.odb

puts "OpenROAD successfully loaded and linked register_bank."
