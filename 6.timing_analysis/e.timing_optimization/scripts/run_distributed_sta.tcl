
read_liberty /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

read_verilog 6.timing_analysis/e.timing_optimization/netlist/timing_optimization_distributed.v

link_design timing_optimization_demo

read_sdc 6.timing_analysis/e.timing_optimization/constraints_reference.sdc

report_clock_properties

report_checks \
    -from [all_registers -clock_pins] \
    -to [all_registers -data_pins] \
    -path_delay max \
    -format full_clock_expanded \
    -group_path_count 10
