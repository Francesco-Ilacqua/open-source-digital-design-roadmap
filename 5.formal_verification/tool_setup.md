# OSS CAD Suite – Installation and Setup Guide

## Overview

This guide explains how to download, install and configure OSS CAD Suite for open-source formal verification.

The installation was performed on **EndeavourOS (Arch Linux-based)** using the Linux x64 release.

OSS CAD Suite provides a collection of open-source digital design tools, including:

- Yosys – RTL synthesis and formal verification support.
- SymbiYosys (SBY) – Formal verification orchestration.
- Boolector – SMT solver.
- Z3 – SMT solver.
- Bitwuzla – SMT solver.

## 1. System Requirements

The installation environment used:

| Component | Version / Configuration |
|---|---|
| Operating System | EndeavourOS |
| Architecture | Linux x86_64 |
| Shell | Zsh |
| Python | 3.14.10 |
| OSS CAD Suite | 2026-12-06 |

Check the system architecture:

```bash
uname -m
```

Expected output:

```text
x86_64
```

## 2. Download OSS CAD Suite

Open the official GitHub releases page:

https://github.com/YosysHQ/oss-cad-suite-build/releases

Select the Linux x64 archive:

```text
oss-cad-suite-linux-x64-20261206.tgz
```

Direct download:

https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-12-06/oss-cad-suite-linux-x64-20261206.tgz

The archive is approximately 722 MB.

### Download using the terminal

```bash
mkdir -p ~/tools
cd ~/tools

curl -LO https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-12-06/oss-cad-suite-linux-x64-20261206.tgz
```

## 3. Verify the Download

Verify the SHA256 checksum to ensure that the downloaded archive matches the official release.

```bash
echo "887e88efc5dce62d18823d8a0a9d68c4c822c5a69fd81fe47072bdc4048cfdf5  oss-cad-suite-linux-x64-20261206.tgz" | sha256sum -c -
```

Expected output:

```text
oss-cad-suite-linux-x64-20261206.tgz: OK
```

## 4. Extract the Archive

Create the installation directory:

```bash
mkdir -p ~/tools
```

Extract the archive:

```bash
tar -xzf ~/tools/oss-cad-suite-linux-x64-20261206.tgz -C ~/tools
```

The resulting installation directory should be:

```text
~/tools/oss-cad-suite/
```

## 5. Activate OSS CAD Suite

OSS CAD Suite provides an environment script that configures the required environment variables and executable paths.

For Zsh, activate it using:

```bash
source ~/tools/oss-cad-suite/environment
```

This adds the OSS CAD Suite binaries to the PATH of the current terminal session.

No system-wide installation or removal of the existing Yosys installation is required.

**Note:** The environment must be activated again whenever a new terminal session is opened.

## 6. Verify the Installation

Check the executable locations:

```bash
which yosys
which sby
```

Expected paths:

```text
/home/USER/tools/oss-cad-suite/bin/yosys
/home/USER/tools/oss-cad-suite/bin/sby
```

Check the versions:

```bash
yosys -V
sby --version
```

Example output from the installation:

```text
Yosys 0.71+211
SBY v0.71-7-gb21f778
```

## 7. Verify SMT Solvers

Check the availability of the installed solvers:

```bash
which boolector
which z3
which bitwuzla
```

All three executables should point to:

```text
~/tools/oss-cad-suite/bin/
```

These solvers are used by formal verification engines to solve the mathematical problems generated during formal analysis.

## 8. Final Installation Checklist

- [x] Downloaded the Linux x64 OSS CAD Suite archive.
- [x] Extracted the archive into `~/tools/oss-cad-suite/`.
- [x] Activated the environment.
- [x] Verified Yosys.
- [x] Verified SymbiYosys.
- [x] Verified Boolector.
- [x] Verified Z3.
- [x] Verified Bitwuzla.

## 9. Official Resources

- OSS CAD Suite: https://github.com/YosysHQ/oss-cad-suite-build
- OSS CAD Suite Releases: https://github.com/YosysHQ/oss-cad-suite-build/releases
- Yosys Documentation: https://yosyshq.readthedocs.io/projects/yosys/en/latest/
- SymbiYosys Documentation: https://symbiyosys.readthedocs.io/

## Conclusion

The OSS CAD Suite installation provides a complete environment for the upcoming formal verification exercises.

The existing system Yosys installation is preserved, while the OSS CAD Suite environment provides its own versions of Yosys, SymbiYosys and the SMT solvers.

This environment will be used throughout Stage 5 – Formal Verification.