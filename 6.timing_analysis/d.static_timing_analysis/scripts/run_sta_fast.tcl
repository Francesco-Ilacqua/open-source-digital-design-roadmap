
# Load standard-cell library
read_liberty /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

# Load synthesized netlist
read_verilog 6.timing_analysis/d.static_timing_analysis/netlist/critical_path_sequential_mapped.v

# Select top-level design
link_design critical_path_sequential

# Load timing constraints
read_sdc 6.timing_analysis/d.static_timing_analysis/constraints/critical_path_fast.sdc

# Report clocks
report_clock_properties

# Report maximum-delay timing paths
report_checks -path_delay max

report_checks \
    -from [all_registers -clock_pins] \
    -to [all_registers -data_pins] \
    -path_delay max \
    -format full_clock_expanded \
    -group_path_count 10