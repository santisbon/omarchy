echo "Install ROCm's GPU tools for AMD GPUs, so btop shows the GPU"

if ! omarchy-hw-x86 || ! omarchy-hw-pci --class 03 '1002:*'; then
  exit 0
fi

# Ubuntu's names, from the archive's universe: rocminfo, amd-smi (source amdsmi)
# and rocm-smi (source rocm-smi-lib, whose librocm-smi64 library btop reads).
omarchy-pkg-add rocminfo amd-smi rocm-smi
