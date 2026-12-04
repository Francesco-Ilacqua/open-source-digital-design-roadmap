# Open-Source Digital Design & VLSI Roadmap

## Goal

Build a practical understanding of digital hardware design and verification using open-source tools, progressing from RTL simulation to synthesis, formal verification, physical design, and final GDSII generation.

The roadmap is organized into progressive phases. Each phase introduces new concepts and tools while extending the same practical hardware projects.

---

## Phase 1 — RTL Design Fundamentals

**Goal:** Understand how digital hardware is described using Verilog and SystemVerilog.

### Topics
- Combinational logic
- Sequential logic
- Registers and flip-flops
- Counters and finite state machines (FSMs)
- Clock and reset signals
- Blocking (`=`) vs non-blocking (`<=`) assignments
- Parameters and local parameters
- Verilog/SystemVerilog modules and hierarchy

### Tools
- Verilog / SystemVerilog
- Icarus Verilog
- GTKWave

### Practical projects
- Counter
- Up/down counter
- Register
- Shift register
- Finite State Machine

**Milestone:** Design and simulate small RTL modules independently.

---

## Phase 2 — Simulation and Hardware Verification with Cocotb

**Goal:** Learn how to verify RTL designs using Python.

### Topics
- Cocotb architecture
- DUT (Design Under Test)
- Accessing HDL signals from Python
- Reading and writing signal values
- `async` and `await`
- Cocotb triggers:
  - `Timer`
  - `RisingEdge`
  - `FallingEdge`
  - `ReadOnly`
- Clock generation
- Reset procedures
- Concurrent coroutines
- Test discovery and execution
- Assertions and self-checking tests
- Test filtering
- Logging and debugging
- Regression testing
- Waveform generation and inspection

### Tools
- Cocotb
- Icarus Verilog
- GTKWave
- Surfer
- Python

### Practical projects
- Counter testbench
- Register verification
- FSM verification
- ALU verification

**Milestone:** Build a reusable Cocotb testbench capable of automatically checking RTL functionality.

---

## Phase 3 — Project Organization and Automation

**Goal:** Create maintainable and reproducible hardware projects.

### Topics
- Makefile structure
- Simulation targets
- Test selection and filtering
- Regression targets
- Waveform management
- FST and VCD formats
- Python virtual environments
- Requirements management
- Git and GitHub
- README documentation
- Project directory organization

### Tools
- GNU Make
- Git
- GitHub
- Python `venv`
- OSS CAD Suite

### Practical projects
- Organize the counter project as a reusable repository
- Create a Cocotb cookbook
- Add documentation and waveform examples
- Automate simulation and regression execution

**Milestone:** Publish a documented and reproducible hardware verification project on GitHub.

---

## Phase 4 — Logic Synthesis

**Goal:** Understand how RTL code is transformed into a gate-level netlist.

### Topics
- What synthesis does
- RTL elaboration
- Process conversion
- Logic optimization
- Boolean logic optimization
- Technology-independent synthesis
- Technology mapping
- Standard-cell libraries
- Liberty (`.lib`) files
- Gate-level netlists
- Synthesis reports and statistics

### Tools
- Yosys
- ABC

### Practical projects
- Synthesize the counter
- Inspect the generated netlist
- Compare RTL and gate-level representations
- Experiment with synthesis optimization
- Map a design to a standard-cell library

**Milestone:** Generate and understand a synthesized gate-level netlist.

---

## Phase 5 — Formal Verification

**Goal:** Verify hardware properties mathematically, without relying only on simulation test cases.

### Topics
- Simulation vs formal verification
- Assertions and properties
- Combinational equivalence checking
- Sequential equivalence checking
- Bounded model checking
- State-space exploration
- Counterexample analysis
- Formal assumptions and constraints

### Tools
- SymbiYosys (SBY)
- Yosys
- ABC
- SMT solvers:
  - Z3
  - Boolector
  - Bitwuzla

### Practical projects
- Verify counter properties
- Prove reset behavior
- Check counter overflow behavior
- Verify equivalence between two RTL implementations

**Milestone:** Prove selected design properties using formal verification.

---

## Phase 6 — Static Timing Analysis

**Goal:** Understand timing constraints and evaluate whether a design can operate at the target clock frequency.

### Topics
- Clock period and frequency
- Setup time
- Hold time
- Clock uncertainty
- Input and output delays
- Critical paths
- Propagation delay
- Slack
- Timing constraints (SDC)
- Timing reports

### Tools
- OpenSTA
- Yosys
- Standard-cell Liberty libraries

### Practical projects
- Create an SDC file
- Analyze a synthesized counter
- Inspect critical paths
- Experiment with different clock constraints

**Milestone:** Understand basic timing reports and identify timing violations.

---

## Phase 7 — Physical Design

**Goal:** Transform a synthesized netlist into a physical chip layout.

### Topics
- ASIC physical design flow
- Floorplanning
- Die and core dimensions
- I/O placement
- Power distribution network (PDN)
- Placement
- Clock Tree Synthesis (CTS)
- Global routing
- Detailed routing
- Parasitic extraction
- Physical design optimization

### Tools
- OpenROAD
- OpenLane / LibreLane
- OpenSTA
- OpenRCX

### Practical projects
- Create a basic ASIC design configuration
- Run floorplanning
- Inspect standard-cell placement
- Generate a clock tree
- Perform routing
- Analyze physical timing results

**Milestone:** Complete a basic RTL-to-physical-design flow.

---

## Phase 8 — Layout Inspection and Physical Verification

**Goal:** Inspect the generated layout and verify its physical correctness.

### Topics
- GDSII format
- Layout layers
- Standard-cell layout
- Design Rule Checking (DRC)
- Layout Versus Schematic (LVS)
- Parasitic extraction
- Physical verification reports

### Tools
- KLayout
- Magic
- Netgen
- OpenRCX

### Practical projects
- Open the generated GDSII layout
- Inspect metal and diffusion layers
- Run DRC checks
- Run LVS checks
- Inspect extracted parasitics

**Milestone:** Generate and inspect a physically verified layout.

---

## Phase 9 — FPGA Design and Implementation

**Goal:** Explore FPGA implementation as a complementary hardware development path.

### Topics
- FPGA architecture
- LUTs and flip-flops
- FPGA technology mapping
- Place and route
- Bitstream generation
- FPGA programming
- Hardware debugging

### Tools
- Yosys
- nextpnr
- Project IceStorm
- Project Trellis
- openFPGALoader

### Practical projects
- Synthesize the counter for an FPGA
- Run place and route
- Generate a bitstream
- Program a supported FPGA board

**Milestone:** Implement and test a hardware design on an FPGA.

---

## Phase 10 — Advanced Digital Design and Verification

**Goal:** Apply the acquired skills to more complex hardware architectures.

### Topics
- Advanced FSM design
- Pipelining
- FIFOs
- Memory interfaces
- Bus protocols
- Parameterized RTL
- Coverage-driven verification
- Constrained-random testing
- Reusable verification components
- Regression automation
- Continuous integration (CI)

### Tools
- SystemVerilog
- Cocotb
- Verilator
- Icarus Verilog
- Yosys
- GitHub Actions

### Practical projects
- FIFO controller
- UART
- SPI controller
- Simple bus interface
- Small ALU
- Mini processor

**Milestone:** Design and verify a modular digital system with automated regression tests.

---

# Main Open-Source Toolset

| Category | Tools |
|---|---|
| RTL Design | Verilog, SystemVerilog |
| Simulation | Icarus Verilog, Verilator |
| Verification | Cocotb |
| Waveform Viewing | GTKWave, Surfer |
| Synthesis | Yosys |
| Logic Optimization | ABC |
| Formal Verification | SymbiYosys, Z3, Boolector |
| Static Timing Analysis | OpenSTA |
| Physical Design | OpenROAD |
| RTL-to-GDSII Flow | OpenLane, LibreLane |
| Layout Inspection | KLayout, Magic |
| Physical Verification | Netgen |
| Parasitic Extraction | OpenRCX |
| FPGA Place and Route | nextpnr |
| FPGA Programming | openFPGALoader |
| Tool Distribution | OSS CAD Suite |
| Project Management | Git, GitHub, GNU Make |

---

# Recommended Learning Strategy

The roadmap should be followed incrementally, using practical projects rather than studying every tool independently.

1. Start with the existing counter project.
2. Improve the Cocotb testbench and make it fully self-checking.
3. Publish the project as a documented GitHub repository.
4. Add an ALU project and verify it with Cocotb.
5. Synthesize both designs with Yosys and inspect the results.
6. Introduce formal verification with SymbiYosys.
7. Learn timing analysis with OpenSTA.
8. Move to physical design using OpenROAD and LibreLane.
9. Inspect the final layout using KLayout.
10. Explore FPGA implementation with Yosys and nextpnr.

## Final Objective

Build a complete understanding of the open-source digital hardware development ecosystem:

**RTL Design → Simulation → Verification → Synthesis → Formal Verification → Timing Analysis → Physical Design → Layout → GDSII**

The final objective is to independently design, verify, synthesize, and implement a small digital ASIC project using open-source tools.