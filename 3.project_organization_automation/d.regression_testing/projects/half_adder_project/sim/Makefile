
SIM = icarus
TOPLEVEL_LANG = verilog

TOPLEVEL = half_adder

COCOTB_TEST_MODULES = test_functional,test_exhaustive

VERILOG_SOURCES = $(abspath ../rtl/half_adder.sv)

export PYTHONPATH := $(abspath ../testbench):$(PYTHONPATH)

WAVES = 1

include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: wave

wave:
	gtkwave sim_build/half_adder.fst
