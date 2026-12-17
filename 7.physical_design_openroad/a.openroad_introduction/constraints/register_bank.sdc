# ============================================================
# Timing constraints - register_bank
# Time unit: ns (Nangate45 Liberty)
# ============================================================

# Main clock: 100 MHz
create_clock -name core_clock -period 10.0 [get_ports clk]

# Clock uncertainty and transition
set_clock_uncertainty 0.1 [get_clocks core_clock]
set_clock_transition 0.1 [get_clocks core_clock]

# Input timing constraints
set_input_delay -max 1.0 -clock core_clock \
    [get_ports {rst en addr[*] data_in[*]}]

set_input_delay -min 0.0 -clock core_clock \
    [get_ports {rst en addr[*] data_in[*]}]

# Input signal transition
set_input_transition 0.1 \
    [get_ports {rst en addr[*] data_in[*]}]

# Output timing constraints
set_output_delay -max 1.0 -clock core_clock \
    [get_ports {data_out[*]}]

set_output_delay -min 0.0 -clock core_clock \
    [get_ports {data_out[*]}]

# Output capacitive load (fF)
set_load 5.0 [get_ports {data_out[*]}]
