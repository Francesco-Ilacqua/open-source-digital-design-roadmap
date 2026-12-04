
SIM = icarus
TOPLEVEL_LANG = verilog
WAVES = 1

# CIRCUIT ?= mux2to1
CIRCUIT ?= half_adder

# Circuit selection
ifeq ($(CIRCUIT),mux2to1)
    VERILOG_SOURCES = $(PWD)/mux2to1.sv
    TOPLEVEL = mux2to1
    COCOTB_TEST_MODULES = test_mux2to1
    SIM_BUILD = sim_build_mux2to1

else ifeq ($(CIRCUIT),half_adder)
    VERILOG_SOURCES = $(PWD)/half_adder.sv
    TOPLEVEL = half_adder
    COCOTB_TEST_MODULES = test_half_adder
    SIM_BUILD = sim_build_half_adder

else
    $(error Invalid CIRCUIT. Use CIRCUIT=mux2to1 or CIRCUIT=half_adder)
endif

include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: wave

wave:
	gtkwave $(SIM_BUILD)/$(TOPLEVEL).fst
