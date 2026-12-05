echo "Stop horizontal-line display glitches on the HP ZBook Ultra G3a 16"

# See install/hardware/hp/fix-hp-zbook-ultra-g3a-display.sh, which writes an
# amdgpu module option. A marker, written only after the initramfs rebuild,
# records the machine-wide change: another user's run does not repeat it, while
# a missing marker retries a failed rebuild.
marker="${OMARCHY_INITRAMFS_REBUILD_MARKER:-/var/lib/omarchy/migrations/1795285870}"

if ! omarchy-hw-x86 || ! omarchy-hw-match "ZBook Ultra G3a 16"; then
  exit 0
fi

if [[ ! -e $marker ]]; then
  sudo env PATH="$PATH" OMARCHY_PATH="$OMARCHY_PATH" bash -euo pipefail -c '
    source "$OMARCHY_PATH/install/hardware/hp/fix-hp-zbook-ultra-g3a-display.sh"
  '

  if ! sudo update-initramfs -u; then
    echo "The initramfs was not rebuilt. Fix the error above, then run omarchy-migrate again before rebooting." >&2
    exit 1
  fi

  sudo install -Dm644 /dev/null "$marker"
  omarchy-state set reboot-required
fi
