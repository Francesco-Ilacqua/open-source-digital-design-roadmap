# ============================================================
# Stage 7A - RTL synthesis for OpenROAD
# Target library: Nangate45
# Run from a.openroad_introduction:
#   yosys -c scripts/synth.tcl
# ============================================================

set top "register_bank"

set liberty "$::env(HOME)/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib"

# Read and elaborate RTL
read_verilog -sv rtl/register_bank.sv
hierarchy -check -top $top

# Generic synthesis, leaving technology mapping to explicit steps
synth -top $top -noabc

# Map sequential cells
dfflibmap -liberty $liberty

# Map combinational cells
abc -liberty $liberty

# Cleanup
clean

# Technology-mapped statistics
tee -o reports/synthesis_stat.txt stat -liberty $liberty

# Export the mapped netlist
write_verilog -noattr netlist/register_bank_mapped.v

puts "Synthesis completed: $top"
