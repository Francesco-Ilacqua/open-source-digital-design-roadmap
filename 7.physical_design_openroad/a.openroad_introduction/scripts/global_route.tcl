
# Stage 7E - Global Routing
# Nangate45 platform

set platform "/opt/OpenROAD-flow-scripts/flow/platforms/nangate45"

# Load technology
read_lef "$platform/lef/NangateOpenCellLibrary.tech.lef"
read_lef "$platform/lef/NangateOpenCellLibrary.macro.mod.lef"
read_liberty "$platform/lib/NangateOpenCellLibrary_typical.lib"

# Load hold-repaired design
read_db results/register_bank_hold_repaired.odb

# Load timing constraints and RC models
read_sdc constraints/register_bank.sdc
source "$platform/setRC.tcl"

# Configure routing layers
set_routing_layers \
    -signal metal2-metal10 \
    -clock metal4-metal10

# Configure routing capacity adjustments
set_global_routing_layer_adjustment metal2-metal3 0.5
set_global_routing_layer_adjustment metal4-metal10 0.25

# Run global routing
global_route \
    -guide_file results/register_bank_global_route.guide

# Save global routing results
write_db results/register_bank_global_routed.odb
write_def results/register_bank_global_routed.def

puts "Global Routing completed successfully."
