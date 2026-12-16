#!/bin/bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/base-test.sh"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export TEST_LOG="$work/log"
mkdir -p "$work/bin" "$work/root"

stub() { printf '#!/bin/bash\n%s\n' "$2" >"$work/bin/$1"; chmod +x "$work/bin/$1"; }
stub omarchy-pkg-add 'echo "pkg-add $*" >>"$TEST_LOG"'

# Run a hardware script with /etc/ moved under the work directory.
run() { sed "s#/etc/#$work/root/etc/#g" "$ROOT/install/hardware/$1" | PATH="$work/bin:$PATH" bash; }

stub omarchy-hw-asus-expertbook-b9406 'exit 0'
stub omarchy-hw-asus-zenbook-ux5406aa 'exit 1'
run asus/fix-asus-ptl-display-backlight.sh
run asus/fix-asus-ptl-b9406-display.sh
grep -qx 'options xe enable_dpcd_backlight=1' "$work/root/etc/modprobe.d/omarchy-asus-ptl-display-backlight.conf" || fail "B9406 gets DPCD backlight"
grep -qx 'options xe enable_panel_replay=0' "$work/root/etc/modprobe.d/omarchy-asus-expertbook-b9406-display.conf" || fail "B9406 gets Panel Replay off"

rm -rf "$work/root/etc"
stub omarchy-hw-asus-expertbook-b9406 'exit 1'
run asus/fix-asus-ptl-display-backlight.sh
run asus/fix-asus-ptl-b9406-display.sh
[[ ! -e $work/root/etc/modprobe.d ]] || fail "other machines get no xe options"

# omarchy-hw-pci reads sysfs; here it answers from the stubbed lspci instead: an
# exact [vendor:device] id, or for vendor:* (only Intel's 8086 is used) any Intel line.
stub omarchy-hw-pci '[[ ${1:-} == --class ]] && shift 2
out=$(lspci -nn)
for id in "$@"; do
  if [[ $id == 8086:\* ]]; then grep -qi intel <<<"$out" && exit 0
  else grep -qi "\[$id\]" <<<"$out" && exit 0; fi
done
exit 1'
stub lspci 'echo "00:02.0 VGA compatible controller: Intel Corporation Arrow Lake-S [Intel Graphics] (rev 06) Iris Xe"'
run intel/video-acceleration.sh
grep -qx 'pkg-add intel-media-va-driver-non-free libvpl2 libmfx-gen1.2' "$TEST_LOG" || fail "current Intel GPUs get the Quick Sync runtime" "$(cat "$TEST_LOG")"
: >"$TEST_LOG"
stub lspci 'echo "00:02.0 VGA compatible controller: Intel Corporation Mobile GM965/GL960 Integrated Graphics Controller (primary) (rev 0c) GMA X3100"'
run intel/video-acceleration.sh
grep -qx 'pkg-add i965-va-driver' "$TEST_LOG" || fail "GMA-era Intel GPUs get the i965 driver"

: >"$TEST_LOG"
stub lspci 'echo "02:00.0 Network controller [0280]: Broadcom Inc. and subsidiaries BCM4331 802.11a/b/g/n [14e4:4331] (rev 02)"'
run fix-bcm43xx.sh >/dev/null
grep -qx 'pkg-add firmware-b43-installer' "$TEST_LOG" || fail "BCM4331 gets b43's firmware"
: >"$TEST_LOG"
stub lspci 'echo "03:00.0 Network controller [0280]: Broadcom Inc. and subsidiaries BCM4360 802.11ac Dual Band Wireless Network Adapter [14e4:43a0] (rev 03)"'
mkdir -p "$work/dmi"
run_vendor() { sed "s#/sys/class/dmi/id/#$work/dmi/#g" "$ROOT/install/hardware/fix-bcm43xx.sh" | PATH="$work/bin:$PATH" bash; }
echo "Apple Inc." >"$work/dmi/sys_vendor"
stub mokutil 'echo "This system doesn'"'"'t support Secure Boot"'
run_vendor >/dev/null
grep -qx 'pkg-add broadcom-sta-dkms' "$TEST_LOG" || fail "a Mac's BCM4360 gets wl when the firmware has no Secure Boot" "$(cat "$TEST_LOG")"
: >"$TEST_LOG"
stub mokutil 'echo "SecureBoot disabled"'
run_vendor >/dev/null
grep -qx 'pkg-add broadcom-sta-dkms' "$TEST_LOG" || fail "a Mac's BCM4360 gets wl when Secure Boot is off"
: >"$TEST_LOG"
stub mokutil 'echo "SecureBoot enabled"'
run_vendor >/dev/null
grep -qx 'pkg-add broadcom-sta-dkms' "$TEST_LOG" || fail "a Mac's BCM4360 gets wl under Secure Boot too: the first login guides the key enrollment" "$(cat "$TEST_LOG")"
: >"$TEST_LOG"
echo "Micro-Star International Co., Ltd." >"$work/dmi/sys_vendor"
stub mokutil 'echo "SecureBoot disabled"'
run_vendor >/dev/null
[[ ! -s $TEST_LOG ]] || fail "a BCM4360 outside a Mac gets nothing"
rm -f "$work/bin/mokutil" "$work/dmi/sys_vendor"

rm -rf "$work/root/etc"
stub lspci 'case "$*" in *-nn*) echo "00:14.3 Network controller [0280]: Intel Corporation Wi-Fi 7(802.11be) AX1775*/AX1790*/BE20*/BE401/BE1750* 2x2 [8086:272b] (rev 1a)" ;; *) echo "00:02.0 VGA compatible controller: Intel Corporation Raptor Lake-S UHD Graphics (rev 04)" ;; esac'
run intel/fix-wifi7-eht.sh
grep -qx 'options iwlwifi disable_11be=Y' "$work/root/etc/modprobe.d/iwlwifi-disable-eht.conf" || fail "a BE200 gets Wi-Fi 7 off"
rm -rf "$work/root/etc"
stub lspci 'echo "00:14.3 Network controller [0280]: Intel Corporation Wi-Fi 6E AX210 [8086:2725]"'
run intel/fix-wifi7-eht.sh
[[ ! -e $work/root/etc/modprobe.d/iwlwifi-disable-eht.conf ]] || fail "another Intel card keeps its settings"

# Run a generated initramfs hook with a force_load that prints the module.
run_hook() { sed "s#/usr/share/initramfs-tools/hook-functions#$work/hook-functions#" "$1" | sh; }
echo 'force_load() { echo "force_load $1"; }' >"$work/hook-functions"

rm -rf "$work/root/etc"; mkdir -p "$work/root/etc"
ln -s /usr/share/zoneinfo/America/Mexico_City "$work/root/etc/localtime"
run set-wireless-regdom.sh
grep -qx 'options cfg80211 ieee80211_regdom=MX' "$work/root/etc/modprobe.d/omarchy-wireless-regdom.conf" || fail "the timezone's country becomes cfg80211's regulatory domain"

rm -rf "$work/root/etc"
stub omarchy-hw-surface 'exit 0'
run fix-surface-keyboard.sh >/dev/null
hook="$work/root/etc/initramfs-tools/hooks/omarchy-surface-keyboard"
[[ -x $hook ]] || fail "a Surface gets an executable initramfs hook"
[[ $(run_hook "$hook") == "force_load surface_aggregator_hub" ]] ||
  fail "the Surface hook loads the one keyboard module Ubuntu's initramfs lacks" "$(run_hook "$hook")"

mkdir -p "$work/dmi"; echo "MacBook8,1" >"$work/dmi/product_name"
run_dmi() { sed "s#/sys/class/dmi/id/#$work/dmi/#g; s#/etc/#$work/root/etc/#g" "$ROOT/install/hardware/$1" | PATH="$work/bin:$PATH" bash; }
run_dmi apple/fix-spi-keyboard.sh >/dev/null
[[ $(run_hook "$work/root/etc/initramfs-tools/hooks/omarchy-macbook-spi-keyboard") == "force_load spi_pxa2xx_pci" ]] ||
  fail "a MacBook8,1 loads spi_pxa2xx_pci, the module Ubuntu's initramfs lacks"
rm -f "$work/root/etc/initramfs-tools/hooks/omarchy-macbook-spi-keyboard"
echo "MacBookPro13,1" >"$work/dmi/product_name"
run_dmi apple/fix-spi-keyboard.sh >/dev/null
[[ ! -e $work/root/etc/initramfs-tools/hooks/omarchy-macbook-spi-keyboard ]] || fail "other MacBooks need no hook"

: >"$TEST_LOG"
mkdir -p "$work/acpi/INT3472:00"; echo OVTI08F4 >"$work/acpi/INT3472:00/hid"
sed "s#/sys/bus/acpi/devices/#$work/acpi/#" "$ROOT/install/hardware/intel/ipu7-camera.sh" | PATH="$work/bin:$PATH" bash
grep -qx 'pkg-add libcamera0.7 libcamera-ipa gstreamer1.0-libcamera libspa-0.2-libcamera' "$TEST_LOG" || fail "an OV08X40 camera gets libcamera"

: >"$TEST_LOG"
stub omarchy-hw-dell-xps-haptic-touchpad 'exit 0'
run dell-xps-touchpad-haptics.sh
grep -qx 'pkg-add dell-xps-touchpad-haptics' "$TEST_LOG" || fail "an XPS with the haptic touchpad gets its package"
: >"$TEST_LOG"
stub omarchy-hw-dell-xps-haptic-touchpad 'exit 1'
run dell-xps-touchpad-haptics.sh
[[ ! -s $TEST_LOG ]] || fail "other machines do not get the haptics package"

for case in "asus-rog.sh omarchy-hw-asus-rog asusctl" "framework16.sh omarchy-hw-framework16 qmk-hid"; do
  read -r script detector package <<<"$case"
  : >"$TEST_LOG"; stub "$detector" 'exit 0'; run "$script"
  grep -qx "pkg-add $package" "$TEST_LOG" || fail "$script installs $package on its machine"
  : >"$TEST_LOG"; stub "$detector" 'exit 1'; run "$script"
  [[ ! -s $TEST_LOG ]] || fail "$script installs nothing elsewhere"
done

grep -qx 'fs.inotify.max_user_watches=524288' "$ROOT/etc/sysctl.d/90-omarchy-file-watchers.conf" || fail "the inotify limit ships"
grep -qx 'fs.inotify.max_user_instances=1024' "$ROOT/etc/sysctl.d/90-omarchy-file-watchers.conf" || fail "the inotify instance limit ships"

# The HP ZBook Ultra G3a 16: an amdgpu module option and a GRUB drop-in, nothing elsewhere.
rm -rf "$work/root/etc"
stub omarchy-hw-x86 'exit 0'
stub omarchy-hw-match 'exit 0'
run hp/fix-hp-zbook-ultra-g3a-display.sh
run hp/fix-hp-zbook-ultra-g3a-sleep.sh
grep -qx 'options amdgpu dcdebugmask=0x2' "$work/root/etc/modprobe.d/omarchy-hp-zbook-ultra-g3a-display.conf" || fail "the ZBook gets memory stutter off"
grep -qx 'GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT iommu.passthrough=1"' "$work/root/etc/default/grub.d/omarchy-hp-zbook-ultra-g3a.cfg" || fail "the ZBook gets IOMMU passthrough through GRUB"
rm -rf "$work/root/etc"
stub omarchy-hw-match 'exit 1'
run hp/fix-hp-zbook-ultra-g3a-display.sh
run hp/fix-hp-zbook-ultra-g3a-sleep.sh
[[ ! -e $work/root/etc ]] || fail "other machines get no ZBook settings"

# OpenRazer and FaceTime HD are DKMS: installed whether or not Secure Boot is on; under Secure Boot
# the first login guides the key enrollment (omarchy-setup-secure-boot-key).
stub sudo '"$@"'
stub systemctl 'exit 0'
stub usermod 'echo "usermod $*" >>"$TEST_LOG"'
stub omarchy-pkg-present 'exit 1'
export OMARCHY_PATH="$ROOT" OMARCHY_INSTALL_USER=tester
stub omarchy-hw-razer 'exit 0'
stub omarchy-hw-facetimehd 'exit 0'
: >"$TEST_LOG"; stub mokutil 'echo "SecureBoot enabled"'
run razer.sh >/dev/null
run apple/fix-facetimehd.sh >/dev/null
grep -qx 'pkg-add openrazer-driver-dkms' "$TEST_LOG" || fail "a Razer laptop gets OpenRazer under Secure Boot too" "$(cat "$TEST_LOG")"
grep -qx 'pkg-add facetimehd-dkms facetimehd-firmware-fetcher' "$TEST_LOG" || fail "a FaceTime HD Mac gets the driver and fetcher under Secure Boot too" "$(cat "$TEST_LOG")"
: >"$TEST_LOG"; stub mokutil 'echo "SecureBoot disabled"'
run razer.sh >/dev/null
grep -qx 'pkg-add openrazer-driver-dkms' "$TEST_LOG" || fail "a Razer laptop gets OpenRazer when Secure Boot is off" "$(cat "$TEST_LOG")"
grep -qx 'usermod -aG plugdev tester' "$TEST_LOG" || fail "the install user joins plugdev, which owns the lighting controls"
: >"$TEST_LOG"
run apple/fix-facetimehd.sh >/dev/null
grep -qx 'pkg-add facetimehd-dkms facetimehd-firmware-fetcher' "$TEST_LOG" || fail "a FaceTime HD Mac gets the driver and fetcher when Secure Boot is off" "$(cat "$TEST_LOG")"
[[ -f $work/root/etc/systemd/system/systemd-hibernate.service.d/omarchy-facetimehd.conf ]] || fail "FaceTime HD guards hibernation"
stub omarchy-hw-razer 'exit 1'
stub omarchy-hw-facetimehd 'exit 1'
: >"$TEST_LOG"
run razer.sh >/dev/null
run apple/fix-facetimehd.sh >/dev/null
[[ ! -s $TEST_LOG ]] || fail "other machines get neither driver"
rm -f "$work/bin/mokutil"

# The Elgato Cam Link 4K: Ubuntu's signed v4l2loopback and the relay.
rm -rf "$work/root/etc"
: >"$TEST_LOG"
stub omarchy-hw-elgato-camlink-4k 'exit 0'
run fix-elgato-camlink-4k.sh
grep -qx 'pkg-add linux-modules-v4l2loopback-generic v4l2loopback-utils v4l2-relayd' "$TEST_LOG" || fail "the Cam Link gets Ubuntu's signed v4l2loopback and the relay" "$(cat "$TEST_LOG")"
[[ -f $work/root/etc/v4l2-relayd.d/camlink.conf && -f $work/root/etc/udev/rules.d/71-elgato-camlink-4k.rules ]] || fail "the Cam Link's relay config and udev rule are installed"
grep -q 'dkms' "$TEST_LOG" && fail "the Cam Link installs no DKMS module"
: >"$TEST_LOG"; rm -rf "$work/root/etc"
stub omarchy-hw-elgato-camlink-4k 'exit 1'
run fix-elgato-camlink-4k.sh
[[ ! -s $TEST_LOG && ! -e $work/root/etc ]] || fail "machines without a Cam Link get nothing"

# Integrated GPUs map all of RAM but 8 GiB through ttm's module option, from 17 GB up.
mkdir -p "$work/pci/0000:c4:00.0"
printf '0x030000\n' >"$work/pci/0000:c4:00.0/class"
printf '0x1002\n' >"$work/pci/0000:c4:00.0/vendor"
# amdgpu labels in1 vddnb only on an APU.
mkdir -p "$work/pci/0000:c4:00.0/hwmon/hwmon1"
printf 'vddnb\n' >"$work/pci/0000:c4:00.0/hwmon/hwmon1/in1_label"
printf 'MemTotal:       65536000 kB\n' >"$work/meminfo"
gpu_memory() {
  OMARCHY_GPU_MEMORY_CONF="$work/root/etc/modprobe.d/omarchy-gpu-memory.conf" OMARCHY_PCI_DEVICES_PATH="$work/pci" \
    OMARCHY_MEMINFO="$work/meminfo" "$ROOT/bin/omarchy-apply-gpu-memory"
}
rm -rf "$work/root/etc"
[[ $(gpu_memory) == "Letting the GPU map"* ]] || fail "an AMD APU with 64 GB gets a raised cap"
pages=$(( (65536000 - 8 * 1024 * 1024) / ($(getconf PAGESIZE) / 1024) ))
grep -qx "options ttm pages_limit=$pages" "$work/root/etc/modprobe.d/omarchy-gpu-memory.conf" || fail "the cap is ttm's pages_limit option"
[[ $(gpu_memory) == "The GPU can already map"* ]] || fail "a second run changes nothing"
rm -rf "$work/root/etc"
printf 'MemTotal:       16000000 kB\n' >"$work/meminfo"
gpu_memory >/dev/null
[[ ! -e $work/root/etc ]] || fail "16 GB or less keeps the kernel's default"
# The cap is shared, so a discrete AMD card beside the APU means no raise.
printf 'MemTotal:       65536000 kB\n' >"$work/meminfo"
mkdir -p "$work/pci/0000:03:00.0/hwmon/hwmon1"
printf '0x030000\n' >"$work/pci/0000:03:00.0/class"
printf '0x1002\n' >"$work/pci/0000:03:00.0/vendor"
printf 'vddgfx\n' >"$work/pci/0000:03:00.0/hwmon/hwmon1/in0_label"
gpu_memory >/dev/null
[[ ! -e $work/root/etc ]] || fail "a discrete AMD card keeps the kernel's default"

pass "hardware fixes apply on their own machines only"
