
# Stage 7E - Detailed Routing
# Nangate45 platform

set platform "/opt/OpenROAD-flow-scripts/flow/platforms/nangate45"

# Load technology
read_lef "$platform/lef/NangateOpenCellLibrary.tech.lef"
read_lef "$platform/lef/NangateOpenCellLibrary.macro.mod.lef"
read_liberty "$platform/lib/NangateOpenCellLibrary_typical.lib"

# Load globally routed design
read_db results/register_bank_global_routed.odb

# Load timing constraints and RC models
read_sdc constraints/register_bank.sdc
source "$platform/setRC.tcl"

# Configure routing layers
set_routing_layers \
    -signal metal2-metal10 \
    -clock metal4-metal10

# Detailed routing
detailed_route \
    -output_drc reports/detailed_route_drc.rpt

# Save routed design
write_db results/register_bank_detailed_routed.odb
write_def results/register_bank_detailed_routed.def

puts "Detailed Routing completed successfully."
