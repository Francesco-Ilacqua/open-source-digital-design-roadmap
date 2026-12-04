
SIM = icarus
TOPLEVEL_LANG = verilog

TOPLEVEL = half_adder
COCOTB_TEST_MODULES = test_half_adder

VERILOG_SOURCES = $(abspath ../rtl/half_adder.sv)

# Python testbench location
export PYTHONPATH := $(abspath ../testbench):$(PYTHONPATH)

WAVES = 1

include $(shell cocotb-config --makefiles)/Makefile.sim

wave:
	gtkwave sim_build/half_adder.fst
