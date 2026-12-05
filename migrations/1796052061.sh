echo "Enable nvidia-powerd Dynamic Boost on supported NVIDIA laptops"

if omarchy-hw-aarch64-n1x || ! omarchy-hw-nvidia-gsp || ! omarchy-battery-present ||
  ! compgen -G "/sys/bus/acpi/devices/NVDA0820:*" >/dev/null; then
  exit 0
fi

# Ubuntu's nvidia-kernel-common package ships the unit in /lib/systemd/system and
# enables it when it is installed, so this usually finds it enabled already.
if [[ ! -f /usr/lib/systemd/system/nvidia-powerd.service && ! -f /lib/systemd/system/nvidia-powerd.service ]]; then
  exit 0
fi

state=$(systemctl is-enabled nvidia-powerd.service 2>/dev/null || true)
case $state in
  enabled | enabled-runtime | masked | masked-runtime) exit 0 ;;
esac

sudo systemctl enable --now nvidia-powerd.service
