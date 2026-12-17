# Stage 7 – Physical Design with OpenROAD

## Overview

This stage introduces physical design implementation using **OpenROAD** and **OpenROAD Flow Scripts (ORFS)**.

The objective is to transform a synthesized gate-level netlist into a physical layout, progressing through:

1. Floorplanning
2. Placement
3. Clock Tree Synthesis (CTS)
4. Global and detailed routing
5. Timing analysis and physical verification
6. Final layout generation (GDSII)

### Hardware and software environment

| Component | Configuration |
|---|---|
| Host OS | EndeavourOS (Arch Linux) |
| Container runtime | Podman |
| Container OS | Ubuntu 24.04 LTS |
| Physical design tool | OpenROAD 26Q2 |
| Flow automation | OpenROAD Flow Scripts (ORFS) |
| Technology platform | Nangate45 |
| Synthesis tool | Yosys |
| Timing analysis | OpenSTA |

OpenROAD is executed inside an Ubuntu container to avoid incompatibilities between Ubuntu precompiled binaries and Arch Linux system libraries.

---

# 1. Install Podman

Install Podman from the official Arch Linux repositories:

```bash
sudo pacman -S podman
```

Verify the installation:

```bash
podman --version
```

Test that containers work correctly:

```bash
podman run --rm docker.io/library/hello-world
```

Expected output:

```text
Hello from Docker!
This message shows that your installation appears to be working correctly.
```

---

# 2. Download Ubuntu 24.04

Download the official Ubuntu 24.04 container image:

```bash
podman pull docker.io/library/ubuntu:24.04
```

Verify the downloaded image:

```bash
podman images
```

Ubuntu 24.04 provides the runtime environment required by the precompiled OpenROAD package.

---

# 3. Download precompiled OpenROAD

Download the precompiled OpenROAD Debian package for Ubuntu 24.04.

Package used in this setup:

```text
openroad_26Q2-1164-g08f67ee5ec_amd64-ubuntu-24.04.deb
```

The package is stored on the host at:

```text
/home/fx/Scaricati/openroad_26Q2-1164-g08f67ee5ec_amd64-ubuntu-24.04.deb
```

The package is not installed directly on EndeavourOS.

It is installed inside the Ubuntu container instead.

---

# 4. Create the initial Ubuntu container

Create a persistent container:

```bash
podman run -d \
  --name openroad-ubuntu \
  --hostname openroad \
  docker.io/library/ubuntu:24.04 \
  sleep infinity
```

Verify:

```bash
podman ps
```

Update Ubuntu package repositories:

```bash
podman exec openroad-ubuntu apt-get update
```

---

# 5. Install missing dependencies

The precompiled OpenROAD binary requires libraries that are not necessarily available in a minimal Ubuntu installation.

Install the required packages:

```bash
podman exec openroad-ubuntu apt-get install -y \
  ca-certificates \
  libqt5charts5 \
  libyaml-cpp0.8 \
  python3.12 \
  tcl-tclreadline
```

### Dependency mapping

| Required library | Ubuntu package |
|---|---|
| libtclreadline-2.3.8.so | tcl-tclreadline |
| libQt5Charts.so.5 | libqt5charts5 |
| libyaml-cpp.so.0.8 | libyaml-cpp0.8 |
| Python 3.12 runtime | python3.12 |

Additional dependencies, including OR-Tools and Abseil libraries, are supplied by the precompiled package or resolved through its installation dependencies.

**Important:** The correct Ubuntu package name is `tcl-tclreadline`, not `libtclreadline2`.

---

# 6. Copy and install OpenROAD

Copy the downloaded Debian package into the container:

```bash
podman cp \
  /home/fx/Scaricati/openroad_26Q2-1164-g08f67ee5ec_amd64-ubuntu-24.04.deb \
  openroad-ubuntu:/tmp/openroad.deb
```

Install the package:

```bash
podman exec openroad-ubuntu \
  apt-get install -y /tmp/openroad.deb
```

Verify the package installation:

```bash
podman exec openroad-ubuntu \
  dpkg -l | grep openroad
```

Expected result:

```text
ii  openroad  26Q2-1164-g08f67ee5ec  amd64
```

---

# 7. Verify OpenROAD

Check the installed version:

```bash
podman exec openroad-ubuntu openroad -version
```

Expected output:

```text
26Q2-1164-g08f67ee5ec
```

Test the executable:

```bash
podman exec openroad-ubuntu openroad -exit
```

Expected startup information:

```text
OpenROAD 26Q2-1164-g08f67ee5ec
Features included (+) or not (-): +GPU +GUI +Python
```

---

# 8. Save the configured Ubuntu image

Save the container as a reusable image:

```bash
podman commit openroad-ubuntu openroad-ubuntu:configured
```

This preserves the installed OpenROAD package and its dependencies.

Stop and remove the original container:

```bash
podman stop openroad-ubuntu
podman rm openroad-ubuntu
```

The configured image remains available locally.

---

# 9. Connect ORFS, Nangate45 and the project repository

The container needs access to the files stored on the EndeavourOS host.

The following directories are shared using Podman bind mounts.

### Host directories

| Component | Host path |
|---|---|
| ORFS | `/home/fx/tools/OpenROAD-flow-scripts` |
| Roadmap repository | `/home/fx/Projects/verilog_1/open-source-digital-design-roadmap` |
| Nangate45 PDK | `/home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45` |

### Container directories

| Component | Container path |
|---|---|
| ORFS | `/opt/OpenROAD-flow-scripts` |
| Roadmap | `/workspace/roadmap` |
| Nangate45 PDK | `/opt/pdk/Nangate45` |

Create the final container:

```bash
podman run -d \
  --name openroad-ubuntu \
  --hostname openroad \
  -v /home/fx/tools/OpenROAD-flow-scripts:/opt/OpenROAD-flow-scripts:Z \
  -v /home/fx/Projects/verilog_1/open-source-digital-design-roadmap:/workspace/roadmap:Z \
  -v /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45:/opt/pdk/Nangate45:Z \
  openroad-ubuntu:configured \
  sleep infinity
```

The `:Z` option requests a private SELinux label for the mounted directories.

These bind mounts allow the container to access the host files directly without duplicating the repositories.

**Note:** ORFS already contains its own Nangate45 platform configuration. The separately mounted PDK is available for reference and direct use; do not overwrite the ORFS platform directory.

---

# 10. Verify the complete environment

Check OpenROAD:

```bash
podman exec openroad-ubuntu openroad -version
```

Check ORFS:

```bash
podman exec openroad-ubuntu \
  ls /opt/OpenROAD-flow-scripts/flow/platforms/nangate45
```

Check the Nangate45 PDK:

```bash
podman exec openroad-ubuntu \
  ls /opt/pdk/Nangate45
```

Check the roadmap:

```bash
podman exec openroad-ubuntu \
  ls /workspace/roadmap/7.physical_design_openroad
```

---

# 11. Using OpenROAD

### Start the interactive OpenROAD shell

From EndeavourOS:

```bash
podman exec -it openroad-ubuntu openroad
```

The interactive prompt looks like:

```text
OpenROAD 26Q2-1164-g08f67ee5ec
openroad>
```

Execute a Tcl command:

```tcl
puts "Hello from OpenROAD!"
```

Exit:

```tcl
exit
```

### Execute a Tcl script

Example:

```bash
podman exec openroad-ubuntu \
  openroad -exit /workspace/roadmap/7.physical_design_openroad/a.openroad_introduction/scripts/intro.tcl
```

### Open an Ubuntu shell

```bash
podman exec -it openroad-ubuntu bash
```

---

# 12. Container management

| Operation | Command |
|---|---|
| Start container | `podman start openroad-ubuntu` |
| Stop container | `podman stop openroad-ubuntu` |
| Check status | `podman ps` |
| Open OpenROAD | `podman exec -it openroad-ubuntu openroad` |
| Open Ubuntu shell | `podman exec -it openroad-ubuntu bash` |
| Show images | `podman images` |
| Show containers | `podman ps -a` |

The container is persistent. Stopping or restarting it does not remove the installed software or the bind mounts.

---

# 13. Lab 7 directory structure

The Stage 7 exercises are organized as follows:

```text
7.physical_design_openroad/
│
├── README.md
├── TOOL_SETUP.md
│
├── a.openroad_introduction/
│   ├── README.md
│   ├── design/
│   │   └── rtl/
│   ├── scripts/
│   └── reports/
│
├── b.floorplanning/
│   ├── README.md
│   ├── config/
│   ├── scripts/
│   └── reports/
│
├── c.placement/
│   ├── README.md
│   ├── config/
│   ├── scripts/
│   └── reports/
│
├── d.clock_tree_synthesis/
│   ├── README.md
│   ├── config/
│   ├── scripts/
│   └── reports/
│
├── e.routing/
│   ├── README.md
│   ├── config/
│   ├── scripts/
│   └── reports/
│
└── f.final_reports_and_gds/
    ├── README.md
    ├── scripts/
    ├── reports/
    └── results/
```

### Planned exercises

| Exercise | Main topic | Expected deliverables |
|---|---|---|
| A | OpenROAD Introduction | Initial design loading and tool exploration |
| B | Floorplanning | Die/core area, utilization, IO placement |
| C | Placement | Standard-cell placement and optimization |
| D | Clock Tree Synthesis | Clock distribution and skew analysis |
| E | Routing | Global and detailed routing |
| F | Final Reports and GDS | Timing, area, wirelength, final layout |

### Important project files

The following files will be introduced progressively:

- `README.md`: exercise documentation.
- `config.mk`: design and platform configuration for ORFS.
- `*.tcl`: OpenROAD execution scripts.
- `*.v`: RTL and synthesized gate-level netlists.
- `*.sdc`: timing constraints.
- `*.lib`: standard-cell timing library (provided by the platform).
- `*.lef`: technology and cell physical abstracts (provided by the platform).
- `*.rpt`: generated timing and physical reports.
- `*.def`: physical design database.
- `*.gds`: final layout output.

Generated reports, temporary databases and large build outputs should be kept separate from source files and excluded from Git where appropriate.

---

# 14. Expected final results

At the end of Stage 7, the project should demonstrate the complete physical implementation flow:

```text
RTL
 |
 v
Yosys Synthesis
 |
 v
Gate-Level Netlist
 |
 v
OpenROAD / ORFS
 |
 +--> Floorplanning
 |
 +--> Placement
 |
 +--> Clock Tree Synthesis
 |
 +--> Routing
 |
 +--> Timing and Physical Verification
 |
 v
Final GDSII
```

The final deliverables should include:

- Synthesized gate-level netlist.
- Floorplan and placement results.
- Clock tree implementation.
- Routed physical design.
- Timing and area reports.
- Final DEF and GDSII files.

---

# References

- OpenROAD: https://github.com/The-OpenROAD-Project/OpenROAD
- OpenROAD Flow Scripts: https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts
- Podman: https://podman.io/
- Nangate45 platform: `flow/platforms/nangate45/` inside ORFS.

**Environment status:** OpenROAD 26Q2 is installed and running in Ubuntu 24.04 through Podman. ORFS, the Nangate45 platform and the roadmap repository are accessible through bind mounts.