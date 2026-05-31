$ErrorActionPreference = "Stop"

$Distro = "Ubuntu-NVDLA"

Write-Host "== WSL distributions =="
wsl -l -v

Write-Host ""
Write-Host "== NVDLA WSL environment =="
wsl -d $Distro --% bash -lc "echo user=`whoami`; grep PRETTY_NAME /etc/os-release; gcc --version | head -n1; g++ --version | head -n1; cmake --version | head -n1; python3 --version; perl -v | head -n2 | tail -n1; java -version 2>&1 | head -n1; verilator --version; gtkwave --version 2>&1 | head -n1; pkg-config --modversion systemc; ls -lh /home/nvdla/nvdla-toolchain/hw/outdir/nv_full/verilator/VNV_nvdla"

Write-Host ""
Write-Host "== Sanity smoke test =="
wsl -d $Distro --% bash -lc "cd /home/nvdla/nvdla-toolchain/hw/verif/verilator && make run TEST=sanity0"
