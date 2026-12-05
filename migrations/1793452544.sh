echo "Install Intel hardware video decoding on GPUs named only \"[Intel Graphics]\", such as Wildcat Lake"

# Hardware setup missed these GPUs, so video was decoded on the CPU.
# See install/hardware/intel/video-acceleration.sh, whose Ubuntu package names
# these are.
if lspci | grep -iE 'vga|3d|display' | grep -qi '\[intel graphics'; then
  omarchy-pkg-add intel-media-va-driver-non-free libvpl2 libmfx-gen1.2
fi
