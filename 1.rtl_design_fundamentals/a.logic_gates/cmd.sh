#iverilog -g2012 -s logic_gates -o logic_gates.out logic_gates.sv

iverilog -g2012 -s tb_logic_gates -o logic_gates.out logic_gates.sv tb_logic_gates.sv

vvp logic_gates.out

gtkwave logic_gates.vcd