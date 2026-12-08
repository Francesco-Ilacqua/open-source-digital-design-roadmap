read_liberty /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

read_verilog 6.timing_analysis/d.static_timing_analysis/netlist/critical_path_sequential_mapped.v

link_design critical_path_sequential

read_sdc 6.timing_analysis/d.static_timing_analysis/constraints/critical_path_sequential.sdc

report_checks \
    -from [all_registers -clock_pins] \
    -to [all_registers -data_pins] \
    -path_delay max \
    -format full_clock_expanded \
    -fields {slew cap fanout input nets} \
    -group_path_count 20

exit