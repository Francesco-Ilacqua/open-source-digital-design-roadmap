SIM = icarus
TOPLEVEL_LANG = verilog
WAVES = 1

# Circuit selection
ifeq ($(CIRCUIT),and)
    VERILOG_SOURCES = $(PWD)/and_gate.sv
    TOPLEVEL = and_gate
    COCOTB_TEST_MODULES = test_and_gate
	SIM_BUILD=sim_build_and
else ifeq ($(CIRCUIT),xor)
    VERILOG_SOURCES = $(PWD)/xor_gate.sv
    TOPLEVEL = xor_gate
    COCOTB_TEST_MODULES = test_xor_gate
	SIM_BUILD=sim_build_xor
else
    $(error Invalid CIRCUIT. Use CIRCUIT=and or CIRCUIT=xor)
endif

# Simulation and waveform
include $(shell cocotb-config --makefiles)/Makefile.sim

wave:
	make
	gtkwave $(SIM_BUILD)/$(TOPLEVEL).fst