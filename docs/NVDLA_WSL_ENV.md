# NVDLA WSL2 Environment

This workspace uses a dedicated WSL2 distribution for NVDLA hardware build and
open-source Verilator simulation.

## Windows Workspace

- Workspace: `C:\Users\12434\Documents\nvdla toolchain`
- Original Windows checkouts:
  - `C:\Users\12434\Documents\nvdla toolchain\hw`
  - `C:\Users\12434\Documents\nvdla toolchain\sw`
- WSL imported distribution root:
  - `C:\Users\12434\Documents\nvdla toolchain\wsl\Ubuntu-NVDLA`

## WSL Distribution

- Distribution name: `Ubuntu-NVDLA`
- WSL version: `2`
- Default user: `nvdla`
- Temporary password initially set during setup: `nvdla`
- Ubuntu version observed: `Ubuntu 24.04.1 LTS`

Enter the environment from PowerShell:

```powershell
wsl -d Ubuntu-NVDLA
```

Change the temporary password inside WSL:

```bash
passwd
```

## WSL Code Location

The NVDLA repositories were copied into WSL ext4 storage for faster and safer
Linux builds:

```bash
/home/nvdla/nvdla-toolchain/hw
/home/nvdla/nvdla-toolchain/sw
```

Use these WSL paths for build and simulation work. Avoid building directly under
`/mnt/c/...` because Windows filesystem access is slower and path spaces can
break older scripts.

## Installed Tool Versions

Observed after setup:

```text
gcc/g++ 13.3.0
cmake 3.28.3
Python 3.12.3
Perl 5.38.2
OpenJDK 21.0.11
Verilator 5.020
GTKWave 3.3.116
SystemC 2.3.4
```

Installed package groups included:

```bash
build-essential cmake git gcc-multilib g++-multilib
python3 python3-pip python3-venv
libprotobuf-dev protobuf-compiler
libboost-all-dev libgoogle-glog-dev libjsoncpp-dev
libprotobuf-c-dev libprotobuf-c1
perl libyaml-perl libio-tee-perl
java-common default-jre
gtkwave verilator libsystemc-dev pkg-config clang
```

## NVDLA Hardware Build Notes

The WSL copy had CRLF line endings converted to LF after copying from the
Windows checkout.

Generated hardware config:

```bash
cd /home/nvdla/nvdla-toolchain/hw
cat tree.make
```

Important generated output:

```bash
/home/nvdla/nvdla-toolchain/hw/outdir/nv_full
```

The default `./tools/bin/tmake` flow still tries to build the legacy VCS
testbench:

```text
/home/tools/vcs/mx-2015.09-SP2-9-T0426/bin/vcs
```

That Synopsys VCS path is not installed. This is expected for an open-source
WSL setup. Use the Verilator flow below for open-source simulation.

## Verilator Simulation

Generated simulator:

```bash
/home/nvdla/nvdla-toolchain/hw/outdir/nv_full/verilator/VNV_nvdla
```

Observed size:

```text
92M
```

Known-good smoke test:

```bash
cd /home/nvdla/nvdla-toolchain/hw/verif/verilator
make run TEST=sanity0
```

Expected final result:

```text
*** PASS
```

## Rebuild Commands

If generated files already exist:

```bash
cd /home/nvdla/nvdla-toolchain/hw/verif/verilator
make run TEST=sanity0
```

If Verilator code needs to be regenerated with Ubuntu 24.04 / Verilator 5.020:

```bash
cd /home/nvdla/nvdla-toolchain/hw/verif/verilator
rm -rf ../../outdir/nv_full/verilator
mkdir -p ../../outdir/nv_full/verilator
verilator --cc --exe -f verilator.f \
  --Mdir ../../outdir/nv_full/verilator/ \
  nvdla.cpp \
  --compiler clang \
  --output-split 250000000 \
  --timing \
  -Wno-TIMESCALEMOD \
  -Wno-IMPLICITSTATIC \
  -Wno-fatal
cp nvdla.cpp ../../outdir/nv_full/verilator/nvdla.cpp
make -C ../../outdir/nv_full/verilator \
  -f VNV_nvdla.mk \
  CC=/usr/bin/gcc \
  CXX=/usr/bin/g++ \
  VM_PARALLEL_BUILDS=1
```

Reason for GCC during C++ build: `clang++` in this environment failed with
GCC 13 coroutine headers when compiling Verilator timing support.

## Quick Checks

From PowerShell:

```powershell
wsl -l -v
wsl -d Ubuntu-NVDLA -- bash -lc "whoami; cmake --version | head -n1; verilator --version"
```

Inside WSL:

```bash
cd /home/nvdla/nvdla-toolchain/hw
git branch --show-current
git rev-parse --short HEAD
ls -lh outdir/nv_full/verilator/VNV_nvdla
```
