# AMD's counterparts of nvidia-smi: rocminfo, amd-smi, and rocm-smi, which btop's GPU panel reads AMD cards through.
# Ubuntu's names, from the archive's universe: rocminfo, amd-smi (source amdsmi) and rocm-smi
# (source rocm-smi-lib).
if omarchy-hw-x86 && omarchy-hw-pci --class 03 '1002:*'; then
  OMARCHY_PKG_DEFER=1 omarchy-pkg-add rocminfo amd-smi rocm-smi
fi
