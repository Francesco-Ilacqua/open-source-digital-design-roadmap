
# Load Nangate45 standard-cell library
read_liberty /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

# Load mapped reference netlist
read_verilog 6.timing_analysis/e.timing_optimization/netlist/timing_optimization_reference.v

# Link top-level design
link_design timing_optimization_demo

# Load timing constraints
read_sdc 6.timing_analysis/e.timing_optimization/constraints_reference.sdc

# Report clock information
report_clock_properties

# Report register-to-register maximum-delay paths
report_checks \
    -from [all_registers -clock_pins] \
    -to [all_registers -data_pins] \
    -path_delay max \
    -format full_clock_expanded \
    -group_path_count 10
