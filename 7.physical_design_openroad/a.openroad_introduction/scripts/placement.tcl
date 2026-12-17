
# ============================================================
# Stage 7C - Standard-cell placement
# Platform: Nangate45
# ============================================================

source scripts/floorplan.tcl

set platform "/opt/OpenROAD-flow-scripts/flow/platforms/nangate45"

# Configure interconnect resistance and capacitance
source "$platform/setRC.tcl"

# Global placement
global_placement -density 0.30

# Detailed placement and legalization
detailed_placement

# Verify placement legality
check_placement -verbose

# Estimate parasitics using platform RC values
estimate_parasitics -placement

# Save placement results
write_def results/register_bank_placed.def
write_db results/register_bank_placed.odb

puts "Placement completed successfully."
