echo "Wake from sleep without an 80 second freeze on the HP ZBook Ultra G3a 16"

# See install/hardware/hp/fix-hp-zbook-ultra-g3a-sleep.sh, which writes a GRUB
# drop-in. A marker, written only after update-grub succeeds, records the
# machine-wide change: another user's run does not repeat it, while a missing
# marker retries a failed update-grub.
marker="${OMARCHY_GRUB_UPDATE_MARKER:-/var/lib/omarchy/migrations/1794929085}"

if ! omarchy-hw-x86 || ! omarchy-hw-match "ZBook Ultra G3a 16"; then
  exit 0
fi

if [[ ! -e $marker ]]; then
  sudo env PATH="$PATH" OMARCHY_PATH="$OMARCHY_PATH" bash -euo pipefail -c '
    source "$OMARCHY_PATH/install/hardware/hp/fix-hp-zbook-ultra-g3a-sleep.sh"
  '

  if ! sudo update-grub; then
    echo "GRUB's menu was not rewritten. Fix the error above, then run omarchy-migrate again before rebooting." >&2
    exit 1
  fi

  sudo install -Dm644 /dev/null "$marker"
  omarchy-state set reboot-required
fi
