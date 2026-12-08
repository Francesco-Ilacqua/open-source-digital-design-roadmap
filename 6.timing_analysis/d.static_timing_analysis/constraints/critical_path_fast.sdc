# Aggressive clock: 0.10 ns = 10 GHz
# create_clock -name core_clk -period 0.10 [get_ports clk]
create_clock -name core_clk -period 0.20 [get_ports clk]

# Clock uncertainty
set_clock_uncertainty 0.02 [get_clocks core_clk]

# Input delays
set_input_delay 0.01 -clock core_clk [get_ports {a b c d e f g h i}]

# Output delays
set_output_delay 0.01 -clock core_clk [get_ports {y_a y_b y_c}]

# Output loads
set_load 5.0 [get_ports {y_a y_b y_c}]