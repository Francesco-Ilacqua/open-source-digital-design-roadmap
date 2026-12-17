# Stage 7 – Physical Design Environment Setup

## 1. Overview

This document describes the local development environment prepared for **Stage 7 – Physical Design with OpenROAD**.

The setup uses EndeavourOS as the host operating system and an Ubuntu 24.04 container managed by Podman to run the precompiled OpenROAD binary.

The main objective is to maintain a clean separation between:

- Host operating system and development tools.
- Containerized physical design environment.
- OpenROAD Flow Scripts (ORFS).
- Nangate45 technology platform.
- Digital design roadmap repository.

## 2. System Architecture

```text
+------------------------------------------------------+
|                  HOST: EndeavourOS                   |
|                                                      |
|  /usr/bin/podman                                     |
|                                                      |
|  ~/tools/                                            |
|    +-- OpenROAD-flow-scripts/                        |
|    +-- oss-cad-suite/                                |
|    +-- OpenSTA/                                      |
|                                                      |
|  ~/pdk/                                              |
|    +-- NanGate45-Synopsys-Enablement/NanGate45/      |
|                                                      |
|  ~/Projects/verilog_1/                               |
|    +-- open-source-digital-design-roadmap/           |
|                                                      |
|                 Podman Container                     |
|                         |                            |
|                         v                            |
|  +------------------------------------------------+  |
|  |              Ubuntu 24.04 LTS                  |  |
|  |                                                |  |
|  |  /usr/bin/openroad                             |  |
|  |                                                |  |
|  |  /opt/OpenROAD-flow-scripts                    |  |
|  |  /opt/pdk/Nangate45                            |  |
|  |  /workspace/roadmap                            |  |
|  +------------------------------------------------+  |
+------------------------------------------------------+
```

## 3. Host Environment – EndeavourOS

The host system is responsible for managing the container and storing the development repositories and technology files.

| Component | Installation path |
|---|---|
| Operating system | EndeavourOS (Arch Linux) |
| Podman | `/usr/bin/podman` |
| OpenROAD Flow Scripts | `~/tools/OpenROAD-flow-scripts` |
| OSS CAD Suite | `~/tools/oss-cad-suite` |
| OpenSTA | `~/tools/OpenSTA` |
| Nangate45 PDK | `~/pdk/NanGate45-Synopsys-Enablement/NanGate45` |
| Roadmap repository | `~/Projects/verilog_1/open-source-digital-design-roadmap` |

### Installed host tools

**Podman**

Installed through the Arch Linux package manager:

```bash
sudo pacman -S podman
```

Verify:

```bash
podman --version
```

**Yosys**

Available through OSS CAD Suite:

```bash
source ~/tools/oss-cad-suite/environment
yosys -V
```

Executable:

```text
~/tools/oss-cad-suite/bin/yosys
```

**OpenSTA**

Locally compiled and installed under:

```text
~/tools/OpenSTA/
```

Executable:

```text
~/tools/OpenSTA/build/sta
```

**OpenROAD Flow Scripts**

Repository cloned from:

https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts

Local path:

```text
~/tools/OpenROAD-flow-scripts/
```

The Nangate45 platform configuration is available at:

```text
~/tools/OpenROAD-flow-scripts/flow/platforms/nangate45/
```

## 4. Container Environment – Ubuntu 24.04

OpenROAD is installed inside a dedicated Ubuntu 24.04 container.

### Container information

| Property | Value |
|---|---|
| Container name | `openroad-ubuntu` |
| Hostname | `openroad` |
| Operating system | Ubuntu 24.04 LTS |
| Container image | `openroad-ubuntu:configured` |
| OpenROAD version | `26Q2-1164-g08f67ee5ec` |
| OpenROAD executable | `/usr/bin/openroad` |

OpenROAD was installed from a precompiled Ubuntu Debian package:

```text
openroad_26Q2-1164-g08f67ee5ec_amd64-ubuntu-24.04.deb
```

### Installed dependencies

The following Ubuntu packages were installed:

```bash
apt-get install -y \
  ca-certificates \
  libqt5charts5 \
  libyaml-cpp0.8 \
  python3.12 \
  tcl-tclreadline
```

The container was committed into a reusable image:

```text
openroad-ubuntu:configured
```

### Verify OpenROAD

```bash
podman exec openroad-ubuntu openroad -version
```

Expected version:

```text
26Q2-1164-g08f67ee5ec
```

## 5. Shared Directories (Bind Mounts)

The container accesses host directories through Podman bind mounts.

| Host directory | Container directory | Purpose |
|---|---|---|
| `~/tools/OpenROAD-flow-scripts` | `/opt/OpenROAD-flow-scripts` | ORFS scripts and platform files |
| `~/pdk/NanGate45-Synopsys-Enablement/NanGate45` | `/opt/pdk/Nangate45` | Nangate45 technology files |
| `~/Projects/verilog_1/open-source-digital-design-roadmap` | `/workspace/roadmap` | Lab exercises and project files |

These are shared directories, not independent copies. Changes made from the host are visible inside the container and vice versa.

### Container creation command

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

The `:Z` option requests a private SELinux label for each mounted directory.

**Note:** ORFS already contains its own Nangate45 platform files. The separately mounted PDK is retained for reference and direct access.

## 6. Container Management

The container runs in the background.

### Check container status

```bash
podman ps -a
```

### Start container

```bash
podman start openroad-ubuntu
```

### Stop container

```bash
podman stop openroad-ubuntu
```

### Enter Ubuntu shell

```bash
podman exec -it openroad-ubuntu bash
```

### Start interactive OpenROAD

```bash
podman exec -it openroad-ubuntu openroad
```

### Execute a Tcl script

```bash
podman exec openroad-ubuntu \
  openroad -exit /workspace/roadmap/7.physical_design_openroad/a.openroad_introduction/scripts/intro.tcl
```

## 7. Current Tool Distribution

The tools are currently distributed between the host and the container.

| Tool | Location | Status |
|---|---|---|
| Podman | Host | Installed |
| Yosys | Host | Installed |
| OpenSTA | Host | Installed |
| OpenROAD | Ubuntu container | Installed |
| ORFS | Host, shared with container | Cloned |
| Nangate45 PDK | Host, shared with container | Available |

**Important:** OpenROAD is available inside Ubuntu, but Yosys and OpenSTA are currently installed on the host. Their integration into the container-based ORFS execution environment remains a configuration task.

The presence of the ORFS repository does not by itself mean that all ORFS tools and dependencies have been built or configured.

## 8. Stage 7 Project Structure

The physical design exercises are organized as follows:

```text
7.physical_design_openroad/
│
├── README.md
├── TOOL_SETUP.md
│
├── a.openroad_introduction/
├── b.floorplanning/
├── c.placement/
├── d.clock_tree_synthesis/
├── e.routing/
└── f.final_reports_and_gds/
```

### Planned learning objectives

| Exercise | Description |
|---|---|
| A | OpenROAD introduction and design loading |
| B | Floorplanning and IO placement |
| C | Standard-cell placement |
| D | Clock Tree Synthesis |
| E | Global and detailed routing |
| F | Final timing, area reports and GDSII generation |

## 9. Environment Verification Checklist

Run these commands from the EndeavourOS host.

```bash
# Podman
podman --version

# Container
podman ps -a

# OpenROAD
podman exec openroad-ubuntu openroad -version

# ORFS
podman exec openroad-ubuntu \
  ls /opt/OpenROAD-flow-scripts/flow/platforms/nangate45

# PDK
podman exec openroad-ubuntu ls /opt/pdk/Nangate45

# Roadmap
podman exec openroad-ubuntu \
  ls /workspace/roadmap/7.physical_design_openroad

# Yosys (host)
source ~/tools/oss-cad-suite/environment
yosys -V

# OpenSTA (host)
/home/fx/tools/OpenSTA/build/sta
```

## 10. References

- OpenROAD: https://github.com/The-OpenROAD-Project/OpenROAD
- OpenROAD Flow Scripts: https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts
- Podman: https://podman.io/
- Nangate45 platform: `flow/platforms/nangate45/` inside ORFS
- Digital Design Roadmap: https://github.com/Francesco-Ilacqua/open-source-digital-design-roadmap

---

**Setup summary:** EndeavourOS manages the development environment through Podman. Ubuntu 24.04 hosts the precompiled OpenROAD executable. ORFS, Nangate45 and the roadmap repository are shared with the container through bind mounts.