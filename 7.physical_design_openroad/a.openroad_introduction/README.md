# Stage 7A–7E: OpenROAD Physical Design Introduction

## Overview

This stage introduces the physical implementation of a digital design using **OpenROAD**, an open-source RTL-to-GDSII physical design tool.

The objective is to understand how a synthesized RTL design is transformed into a physical layout containing standard cells, clock distribution networks, and routed metal interconnections.

The implementation uses:

- **OpenROAD** – Physical design and implementation.
- **Yosys** – RTL synthesis and technology mapping.
- **Nangate45** – Standard-cell library and technology platform.
- **Podman** – Containerized execution environment.
- **SystemVerilog** – RTL description.
- **SDC** – Timing constraints.

The project uses the Nangate45 platform distributed with OpenROAD-flow-scripts.

---

## 1. Background: From RTL to Physical Design

RTL synthesis transforms a hardware description into a network of logic gates and sequential cells.

However, a synthesized netlist is not yet a physical chip.

Physical design assigns physical locations to cells, creates the clock distribution network, and connects the cells using metal interconnects.

A simplified digital implementation flow is:

```text
SystemVerilog RTL
       |
       v
   Synthesis
       |
       v
 Technology Mapping
       |
       v
   Floorplanning
       |
       v
    Placement
       |
       v
 Clock Tree Synthesis
       |
       v
   Global Routing
       |
       v
  Detailed Routing
       |
       v
 Final Reports and GDSII
```

### 1.1 Main Physical Design Stages

**Floorplanning**

Defines the dimensions of the chip and core, establishes the placement area, and assigns locations to I/O pins.

**Placement**

Determines the physical locations of standard cells while considering density, wire length, and timing.

**Clock Tree Synthesis (CTS)**

Builds a clock distribution network to deliver the clock signal to all sequential elements with controlled skew and transition times.

**Global Routing**

Determines approximate routing paths and assigns routing resources to the connections.

**Detailed Routing**

Creates the actual metal geometries and vias, respecting the technology's design rules.

**Final Reports and GDSII**

Collects implementation metrics and exports the physical layout in GDSII format.

---

## 2. Design Under Test

The design used throughout this stage is a small register bank.

### Architecture

- Four registers.
- Eight bits per register.
- 32 storage bits in total.
- Synchronous active-high reset.
- Write enable.
- Two-bit address.
- Combinational read output.

### RTL implementation

File: `rtl/register_bank.sv`

```systemverilog
module register_bank (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    input  logic [1:0] addr,
    input  logic [7:0] data_in,
    output logic [7:0] data_out
);
    logic [7:0] registers [0:3];

    always_ff @(posedge clk) begin
        if (rst) begin
            registers[0] <= 8'b0;
            registers[1] <= 8'b0;
            registers[2] <= 8'b0;
            registers[3] <= 8'b0;
        end else if (en) begin
            registers[addr] <= data_in;
        end
    end

    always_comb data_out = registers[addr];
endmodule
```

This design is useful for learning physical implementation because it contains sequential cells, combinational logic, clock connections, and multiple data paths, while remaining small enough to analyze.

---

## 3. Environment and Technology Platform

### 3.1 OpenROAD execution environment

OpenROAD is executed inside an Ubuntu 24.04 container using Podman.

The host system provides the project files and OpenROAD-flow-scripts installation through mounted directories.

The container is named:

```text
openroad-ubuntu
```

The OpenROAD version used in this project is:

```text
26Q2-1164-g08f67ee5ec
```

The main project paths inside the container are:

```text
/workspace/roadmap
/opt/OpenROAD-flow-scripts
/opt/pdk/Nangate45
```

To start the container:

```bash
podman start openroad-ubuntu
```

To open an interactive OpenROAD session:

```bash
podman exec -it \
  -w /workspace/roadmap/7.physical_design_openroad/a.openroad_introduction \
  openroad-ubuntu \
  openroad -no_init
```

To execute an OpenROAD Tcl script:

```bash
podman exec \
  -w /workspace/roadmap/7.physical_design_openroad/a.openroad_introduction \
  openroad-ubuntu \
  openroad -exit scripts/script_name.tcl
```

### 3.2 Nangate45 platform

The Nangate45 platform provides the technology information required for physical implementation.

Important files include:

| File | Purpose |
|---|---|
| `NangateOpenCellLibrary_typical.lib` | Timing and electrical characteristics of standard cells |
| `NangateOpenCellLibrary.tech.lef` | Technology layers and routing rules |
| `NangateOpenCellLibrary.macro.mod.lef` | Standard-cell physical abstracts |
| `setRC.tcl` | Wire resistance and capacitance configuration |
| `fastroute.tcl` | Global routing configuration |

The platform is loaded from:

```text
/opt/OpenROAD-flow-scripts/flow/platforms/nangate45
```

The routing configuration specifies:

- Signal routing: metal2 through metal10.
- Clock routing: metal4 through metal10.
- Global routing capacity adjustments:
  - metal2–metal3: 50%.
  - metal4–metal10: 25%.

The actual detailed routing in this design used metal2 through metal5.

---

# 4. Stage 7A – OpenROAD Introduction

## 4.1 RTL synthesis

The first step was to synthesize the register bank using Yosys and map the design to Nangate45 standard cells.

Script:

```text
scripts/synth.ys
```

Main operations:

```yosys
read_verilog -sv rtl/register_bank.sv
hierarchy -check -top register_bank
synth -top register_bank -noabc

dfflibmap -liberty /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

abc -liberty /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib

clean
```

The script also generates a synthesis statistics report and writes the mapped netlist.

Run from the project directory on the host:

```bash
source ~/tools/oss-cad-suite/environment

yosys -s scripts/synth.ys \
  2>&1 | tee reports/synthesis.log
```

Generated files:

```text
netlist/register_bank_mapped.v
reports/synthesis.log
reports/synthesis_stat.txt
```

The mapped netlist is the input to the physical design flow.

## 4.2 Loading the design into OpenROAD

Script:

```text
scripts/load_design.tcl
```

The script loads:

1. Nangate45 technology LEF.
2. Nangate45 standard-cell LEF.
3. Nangate45 Liberty library.
4. Synthesized Verilog netlist.

The design is then linked:

```tcl
read_verilog netlist/register_bank_mapped.v
link_design register_bank
```

A cell usage report is generated:

```tcl
report_cell_usage -file reports/openroad_cell_usage.rpt
```

The linked design is saved as:

```text
results/register_bank_linked.odb
```

### Initial cell statistics

| Cell category | Count |
|---|---:|
| Inverters | 44 |
| Sequential cells | 32 |
| Multi-input combinational cells | 97 |
| **Total** | **173** |

Total instance area:

```text
274.25 µm²
```

This confirms that the RTL was synthesized, mapped, and successfully loaded into OpenROAD.

---

# 5. Stage 7B – Floorplanning

Script:

```text
scripts/floorplan.tcl
```

Floorplanning establishes the physical dimensions of the design.

The main operation is:

```tcl
initialize_floorplan \
    -utilization 30 \
    -aspect_ratio 1.0 \
    -core_space 5.0 \
    -site FreePDK45_38x28_10R_NP_162NW_34O
```

The target utilization is 30%.

The aspect ratio is 1.0, resulting in a square floorplan.

The core margin is 5 µm.

The platform routing tracks are created using:

```tcl
source "$platform/make_tracks.tcl"
```

I/O pins are assigned using:

```tcl
place_pins -hor_layers metal3 -ver_layers metal2
```

### Floorplan results

| Metric | Result |
|---|---:|
| Die dimensions | 40.235 × 40.235 µm |
| Core area | 882.588 µm² |
| Instance area | 274.246 µm² |
| Effective utilization | 31.1% |
| Placement rows | 21 |
| I/O pins | 21 |

The effective utilization is slightly above the initial target because the floorplan must respect the technology's placement-site grid.

Generated files:

```text
results/register_bank_floorplan.def
results/register_bank_floorplan.odb
```

The DEF file describes the physical floorplan, while the ODB file stores the OpenROAD database.

---

# 6. Stage 7C – Placement

Script:

```text
scripts/placement.tcl
```

Placement assigns physical positions to the standard cells.

The main operations are:

```tcl
global_placement -density 0.30

detailed_placement

check_placement -verbose
```

RC configuration is loaded before estimating parasitics:

```tcl
source "$platform/setRC.tcl"
```

This is important because placement-based parasitic estimation requires wire resistance and capacitance information.

After placement:

```tcl
estimate_parasitics -placement
```

The design is saved:

```text
results/register_bank_placed.def
results/register_bank_placed.odb
```

### Placement results

| Metric | Result |
|---|---:|
| Placed cell area | 299.78 µm² |
| Instance area | 274.25 µm² |
| Available core area | 882.59 µm² |
| Effective utilization | 31.1% |
| Placement failures | 0 |
| Cells successfully legalized | 173 / 173 |

The requested global placement density was 0.30, but OpenROAD reported a minimum feasible density of approximately 0.34 and adjusted accordingly.

The detailed placer successfully legalized all 173 instances.

The placement phase completed without failures.

---

# 7. Stage 7D – Clock Tree Synthesis

Script:

```text
scripts/cts.tcl
```

Clock Tree Synthesis builds a physical network to distribute the clock signal to all sequential cells.

The timing constraints are loaded from:

```text
constraints/register_bank.sdc
```

The clock tree is created using:

```tcl
clock_tree_synthesis \
    -root_buf CLKBUF_X3 \
    -buf_list {CLKBUF_X3} \
    -wire_unit 20
```

The clock tree uses Nangate45 clock buffers.

### SDC constraints

The design uses a 10 ns clock period, corresponding to 100 MHz.

Important constraints include:

```tcl
create_clock -name core_clock -period 10.0 [get_ports clk]

set_clock_uncertainty 0.1 [get_clocks core_clock]
set_clock_transition 0.1 [get_clocks core_clock]
```

Input and output delays are also specified, along with input transitions and output capacitive loads.

These constraints provide OpenSTA with the timing requirements needed for setup and hold analysis.

### CTS results

| Metric | Result |
|---|---:|
| Clock sinks | 32 |
| Clock buffers created | 5 |
| Clock nets created | 5 |
| Clock tree topology | H-tree |
| Clock tree depth | 2 |
| Average sink wire length | 42.30 µm |
| Reported setup skew | 0.10 ns |

The clock tree was successfully constructed.

## 7.1 Hold timing repair

After CTS, the clock is physically distributed and timing analysis can identify hold violations caused by differences in clock arrival times and data-path delays.

The initial post-CTS analysis identified a hold violation.

The repair was performed using:

```tcl
repair_timing -hold
```

The inserted delay cells were then legalized:

```tcl
detailed_placement
```

Parasitics were re-estimated and setup and hold reports were generated.

### Final timing results after repair

| Timing metric | Result |
|---|---:|
| Worst hold slack | +0.01 ns |
| Setup slack | +8.45 ns |

Both checks reported positive slack.

This means the analyzed paths meet their specified setup and hold requirements under the current constraints and parasitic estimation model.

The repaired design was saved as:

```text
results/register_bank_hold_repaired.odb
results/register_bank_hold_repaired.def
```

---

# 8. Stage 7E – Routing

Routing connects the placed standard cells using the available metal layers.

The process is divided into two stages.

## 8.1 Global Routing

Script:

```text
scripts/global_route.tcl
```

Global Routing estimates routing paths and allocates routing resources.

The routing layers are configured using:

```tcl
set_routing_layers \
    -signal metal2-metal10 \
    -clock metal4-metal10
```

Capacity adjustments:

```tcl
set_global_routing_layer_adjustment metal2-metal3 0.5
set_global_routing_layer_adjustment metal4-metal10 0.25
```

The global router is executed with:

```tcl
global_route \
    -guide_file results/register_bank_global_route.guide
```

Generated files:

```text
results/register_bank_global_route.guide
results/register_bank_global_routed.odb
results/register_bank_global_routed.def
```

The routing guide is approximately 52 KB.

It contains the routing guidance generated by the global router and is used by the detailed router.

## 8.2 Detailed Routing

Script:

```text
scripts/detailed_route.tcl
```

Detailed Routing converts the global routing guidance into actual metal geometries and vias.

The routing layers are configured before execution:

```tcl
set_routing_layers \
    -signal metal2-metal10 \
    -clock metal4-metal10
```

The router is executed using:

```tcl
detailed_route \
    -output_drc reports/detailed_route_drc.rpt
```

The final database is saved as:

```text
results/register_bank_detailed_routed.odb
results/register_bank_detailed_routed.def
```

### Detailed Routing results

| Metric | Result |
|---|---:|
| Total wire length | 1,924 µm |
| Total number of vias | 1,375 |
| Detailed routing final DRC violations | 0 |
| Metal layers used | metal2–metal5 |

### Wire length by layer

| Layer | Wire length | Percentage |
|---|---:|---:|
| metal2 | 796.78 µm | 41% |
| metal3 | 983.88 µm | 51% |
| metal4 | 44.52 µm | 2% |
| metal5 | 98.28 µm | 5% |

The detailed router initially encountered routing violations during its iterations.

It progressively repaired them and completed with zero remaining violations.

The DRC report:

```text
reports/detailed_route_drc.rpt
```

contains zero lines.

## 8.3 Post-routing checks

The final routed database was inspected using an interactive OpenROAD session.

### Wire length report

```tcl
report_wire_length -detailed_route -summary
```

The reported wire lengths were consistent with the detailed routing log.

### Antenna checks

```tcl
check_antennas -report_violating_nets
```

Results:

```text
Found 0 net violations.
Found 0 pin violations.
```

No antenna violations were detected.

### Placement check

```tcl
check_placement -verbose
```

The command completed without reporting placement errors.

### DRC and antenna summary

| Check | Result |
|---|---|
| Detailed routing DRC | 0 violations |
| Antenna net violations | 0 |
| Antenna pin violations | 0 |
| Placement check | No errors reported |

These checks indicate a successful detailed routing result for this educational design.

They do not constitute a complete foundry sign-off verification.

---

# 9. Project Directory Structure

The current structure is:

```text
a.openroad_introduction/
├── constraints/
│   └── register_bank.sdc
│
├── lib/
│
├── netlist/
│   └── register_bank_mapped.v
│
├── reports/
│   ├── synthesis.log
│   ├── synthesis_stat.txt
│   ├── openroad_load.log
│   ├── openroad_cell_usage.rpt
│   ├── pre_cts_timing.rpt
│   ├── hold_before_repair.rpt
│   ├── hold_after_repair.rpt
│   ├── setup_after_repair.rpt
│   ├── cts_report.rpt
│   ├── global_route.log
│   ├── detailed_route.log
│   └── detailed_route_drc.rpt
│
├── results/
│   ├── register_bank_linked.odb
│   ├── register_bank_floorplan.odb
│   ├── register_bank_floorplan.def
│   ├── register_bank_placed.odb
│   ├── register_bank_placed.def
│   ├── register_bank_cts.odb
│   ├── register_bank_cts.def
│   ├── register_bank_hold_repaired.odb
│   ├── register_bank_hold_repaired.def
│   ├── register_bank_global_route.guide
│   ├── register_bank_global_routed.odb
│   ├── register_bank_global_routed.def
│   ├── register_bank_detailed_routed.odb
│   └── register_bank_detailed_routed.def
│
├── rtl/
│   └── register_bank.sv
│
└── scripts/
    ├── synth.ys
    ├── load_design.tcl
    ├── floorplan.tcl
    ├── placement.tcl
    ├── cts.tcl
    ├── repair_hold.tcl
    ├── global_route.tcl
    └── detailed_route.tcl
```

The `lib/` directory is reserved for project-local library files if needed. The current implementation loads the Nangate45 platform libraries directly from OpenROAD-flow-scripts.

---

# 10. Important Concepts Learned

This stage introduced several important physical design concepts.

### Technology LEF versus Liberty

Liberty describes the logical and electrical characteristics of standard cells, including timing arcs, capacitance, and cell area.

Technology LEF describes the physical manufacturing layers, routing rules, vias, and placement sites.

Standard-cell LEF describes the physical dimensions and pin geometries of individual library cells.

All three types of information are necessary for physical implementation.

### Placement utilization

Utilization represents the proportion of the core area occupied by standard cells.

A higher utilization can reduce the die area but may increase congestion and make routing more difficult.

A lower utilization provides more routing resources but increases the physical area.

### Clock skew

Clock skew is the difference in clock arrival time between sequential elements.

CTS attempts to control skew by constructing a balanced clock distribution network.

### Setup and hold timing

Setup timing checks whether data arrives early enough before the active clock edge.

Hold timing checks whether data remains stable long enough after the active clock edge.

Both constraints must be satisfied for reliable sequential operation.

### Global versus detailed routing

Global Routing plans approximate paths and allocates routing resources.

Detailed Routing creates the actual physical wires and vias while enforcing detailed geometric design rules.

A successful global route does not guarantee a successful detailed route.

### DRC and antenna checks

Design Rule Checks identify geometric violations such as insufficient spacing, incorrect widths, or invalid via configurations.

Antenna checks identify potential manufacturing problems caused by charge accumulation on conductive structures.

These checks are important, but a complete manufacturing sign-off requires additional verification.

---

# 11. Current Status and Next Steps

Completed:

- [x] RTL synthesis and Nangate45 technology mapping
- [x] OpenROAD technology and design loading
- [x] Floorplanning
- [x] Global and detailed placement
- [x] Clock Tree Synthesis
- [x] Hold timing repair
- [x] Global Routing
- [x] Detailed Routing
- [x] Post-routing wire length inspection
- [x] Antenna checks
- [x] Placement checks
- [x] Zero final detailed-routing DRC violations

Next phase:

**Stage 7F – Final Reports and GDSII Export**

Planned activities:

1. Generate final timing and area reports.
2. Inspect the final physical database.
3. Prepare the required technology and cell data for GDS export.
4. Export the routed design to GDSII.
5. Inspect and validate the exported layout.
6. Document final implementation metrics.

The current detailed routed database is:

```text
results/register_bank_detailed_routed.odb
```

This is the starting point for the final reporting and GDSII export stage.

---

## Conclusion

The project successfully demonstrates the main stages of an open-source physical design flow using Yosys, OpenROAD, and the Nangate45 platform.

Starting from a SystemVerilog register bank, the design was synthesized, mapped to standard cells, floorplanned, placed, clocked, and routed.

The final detailed routing completed with zero DRC violations and zero antenna violations. The placement check also completed without reported errors.

The resulting OpenROAD database and DEF file provide the basis for the final reporting and GDSII export in Stage 7F.

This stage establishes the practical foundation for understanding how RTL logic becomes a physically implemented integrated circuit.
