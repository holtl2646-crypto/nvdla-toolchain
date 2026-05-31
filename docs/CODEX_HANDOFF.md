# Codex Handoff: NVDLA Toolchain

This file is the handoff summary for future Codex sessions in this workspace.

## User Goal

The user is learning the NVIDIA NVDLA toolchain on Windows using WSL2. The
current objective is to continue learning and operating the NVDLA hardware
build/simulation flow through a desktop-friendly VS Code + WSL setup.

## Workspace

Windows workspace:

```text
C:\Users\12434\Documents\nvdla toolchain
```

Repositories originally cloned on Windows:

```text
C:\Users\12434\Documents\nvdla toolchain\hw
C:\Users\12434\Documents\nvdla toolchain\sw
```

WSL working copy used for actual builds:

```text
/home/nvdla/nvdla-toolchain/hw
/home/nvdla/nvdla-toolchain/sw
```

Use the WSL copy for builds. Avoid building from `/mnt/c/...`.

## WSL Environment

Dedicated WSL distro:

```text
Ubuntu-NVDLA
```

Default user:

```text
nvdla
```

If the account still uses an initial temporary password, the user should change
it with:

```bash
passwd
```

Known versions:

```text
Ubuntu 24.04.1 LTS
gcc/g++ 13.3.0
cmake 3.28.3
Python 3.12.3
Perl 5.38.2
OpenJDK 21.0.11
Verilator 5.020
GTKWave 3.3.116
SystemC 2.3.4
```

More detail is in:

```text
docs/NVDLA_WSL_ENV.md
```

## VS Code Setup

VS Code is installed and usable from WSL with:

```bash
cd /home/nvdla/nvdla-toolchain
code .
```

Installed VS Code extensions:

```text
ms-vscode-remote.remote-wsl
ms-vscode.cpptools
ms-vscode.makefile-tools
mshr-h.veriloghdl
```

Workspace tasks are defined in:

```text
.vscode/tasks.json
```

Task meanings:

- `NVDLA: check WSL environment`: checks WSL/tool versions and runs `sanity0`.
- `NVDLA: run sanity0 in WSL`: runs the minimal Verilator test.
- `NVDLA: open WSL shell`: opens the `Ubuntu-NVDLA` shell.

## Build/Simulation Status

The NVDLA hardware tree has been generated under:

```text
/home/nvdla/nvdla-toolchain/hw/outdir/nv_full
```

Generated Verilator simulator:

```text
/home/nvdla/nvdla-toolchain/hw/outdir/nv_full/verilator/VNV_nvdla
```

Observed simulator size:

```text
92M
```

The smoke test has passed:

```bash
cd /home/nvdla/nvdla-toolchain/hw/verif/verilator
make run TEST=sanity0
```

Expected result:

```text
*** PASS
```

## Important Notes

The default NVDLA `./tools/bin/tmake` flow still tries to build the legacy VCS
simulation target and references:

```text
/home/tools/vcs/mx-2015.09-SP2-9-T0426/bin/vcs
```

Synopsys VCS is not installed. That is expected. Use the Verilator flow for
open-source simulation.

The WSL copy had CRLF line endings converted to LF after copying from Windows.

The Verilator 5.020 flow needed compatibility arguments:

```bash
--timing -Wno-TIMESCALEMOD -Wno-IMPLICITSTATIC -Wno-fatal
```

The C++ build should use GCC/G++ rather than clang++ because clang++ failed with
GCC 13 coroutine headers in this environment.

## Useful Commands

Open WSL:

```powershell
wsl -d Ubuntu-NVDLA
```

Open VS Code in WSL:

```bash
cd /home/nvdla/nvdla-toolchain
code .
```

Run environment check from Windows workspace:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\check-nvdla-wsl.ps1
```

Run minimal simulation from WSL:

```bash
cd /home/nvdla/nvdla-toolchain/hw/verif/verilator
make run TEST=sanity0
```

Inspect the minimal trace:

```bash
cd /home/nvdla/nvdla-toolchain/hw
cat verif/traces/traceplayer/sanity0/input.txn
```

## Suggested Next Teaching Step

Continue teaching from the smallest hardware simulation loop:

```text
input.txn -> trace.bin -> Verilator testbench -> RTL -> PASS/FAIL
```

Start with:

```bash
cd /home/nvdla/nvdla-toolchain/hw
cat verif/traces/traceplayer/sanity0/input.txn
cd verif/verilator
make run TEST=sanity0
```

Then explain:

- `read_reg`
- `write_reg`
- how `input_txn_to_verilator.pl` converts `input.txn` to `trace.bin`
- how `nvdla.cpp` drives the Verilated `NV_nvdla`
- where the top RTL lives under `outdir/nv_full/vmod/nvdla/top`

## Prompt For New Codex Window

Paste this into a new Codex window:

```text
请读取当前工作区的 docs/CODEX_HANDOFF.md 和 docs/NVDLA_WSL_ENV.md。
我正在 Windows + WSL2 的 Ubuntu-NVDLA 环境里学习 NVDLA 工具链。
请接着当前进度，优先用 VS Code + WSL 的方式指导我学习：
1. 从 sanity0/input.txn 开始解释 trace 流程；
2. 说明 input.txn 如何变成 trace.bin；
3. 说明 Verilator testbench 如何驱动 RTL；
4. 后续逐步带我跑 sanity1、sanity2、sdp_relu_int16。
如果需要操作环境，请优先使用 WSL 发行版 Ubuntu-NVDLA。
```
