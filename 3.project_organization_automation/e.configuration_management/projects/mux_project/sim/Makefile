
SIM ?= icarus
TOPLEVEL_LANG ?= verilog
TOPLEVEL ?= mux2to1
COCOTB_TEST_MODULES ?= test_mux2to1

VERILOG_SOURCES = $(abspath ../rtl/mux2to1.sv)
export PYTHONPATH := $(abspath ../testbench):$(PYTHONPATH)

WAVES ?= 1

include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: wave

wave:
	gtkwave sim_build/mux2to1.fst
