# ============================================================
# Stage 7B - Floorplanning
# Platform: Nangate45
# ============================================================

set platform "/opt/OpenROAD-flow-scripts/flow/platforms/nangate45"

# Load the mapped design and technology libraries
source scripts/load_design.tcl

# Create die and core.
# 30% target utilization, square core, 5 um core-to-die margin.
initialize_floorplan \
    -utilization 30 \
    -aspect_ratio 1.0 \
    -core_space 5.0 \
    -site FreePDK45_38x28_10R_NP_162NW_34O

# Create routing tracks using the platform definition
source "$platform/make_tracks.tcl"

# Place signal pins on routing layers
place_pins -hor_layers metal3 -ver_layers metal2

# Export floorplanned design
write_def results/register_bank_floorplan.def
write_db results/register_bank_floorplan.odb

puts "Floorplanning completed successfully."
