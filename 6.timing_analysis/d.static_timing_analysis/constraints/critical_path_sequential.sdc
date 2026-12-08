# Clock: period = 10 ns (100 MHz)
create_clock -name core_clk -period 10.0 [get_ports clk]

# Clock uncertainty
set_clock_uncertainty 0.2 [get_clocks core_clk]

# Input delays
set_input_delay 1.0 -clock core_clk [get_ports {a b c d e f g h i}]

# Output delays
set_output_delay 1.0 -clock core_clk [get_ports {y_a y_b y_c}]

# Output loads
set_load 5.0 [get_ports {y_a y_b y_c}]
