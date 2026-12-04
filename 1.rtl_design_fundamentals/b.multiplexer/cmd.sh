
iverilog -g2012 -s tb_mux2to1 -o mux2to1.out mux2to1.sv tb_mux2to1.sv

vvp mux2to1.out

gtkwave mux2to1.vcd

