
# Load standard-cell library
read_liberty /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

# Load synthesized netlist
read_verilog 6.timing_analysis/d.static_timing_analysis/netlist/critical_path_sequential_mapped.v

# Select top-level design
link_design critical_path_sequential

# Load timing constraints
read_sdc 6.timing_analysis/d.static_timing_analysis/constraints/critical_path_sequential.sdc

# Report clocks
report_clock_properties

# Report maximum-delay timing paths
report_checks -path_delay max
