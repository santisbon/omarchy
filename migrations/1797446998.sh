echo "Take the GPU memory raise back from machines with a discrete AMD GPU"

# See omarchy-apply-gpu-memory, which raised the cap for any AMD GPU and now
# raises it only when every AMD GPU is an APU. The cap is ttm's module option,
# which the initramfs carries, so taking it back rebuilds the initramfs and
# applies from the next boot.

# Written before the setting goes and removed only after the rebuild: once the
# file is gone, it no longer shows that a rebuild is owed, so a retry after a
# failed rebuild goes by this marker instead. The marker is machine-wide, so a
# second user's run finds nothing to do.
conf=/etc/modprobe.d/omarchy-gpu-memory.conf
owed_marker=/var/lib/omarchy/migrations/1797446998-owed

if [[ ! -e $owed_marker ]]; then
  [[ -f $conf ]] || exit 0

  # What the helper would write now, worked out without root in an empty
  # scratch directory. A raise it would still write stays.
  scratch=$(mktemp -d)
  trap 'rm -rf "$scratch"' EXIT
  OMARCHY_GPU_MEMORY_CONF=$scratch/omarchy-gpu-memory.conf omarchy-apply-gpu-memory >/dev/null
  if [[ -f $scratch/omarchy-gpu-memory.conf ]]; then
    exit 0
  fi

  sudo install -Dm644 /dev/null "$owed_marker"
fi

sudo rm -f "$conf"

if ! sudo update-initramfs -u; then
  echo "The initramfs was not rebuilt. Fix the error above, then run omarchy-migrate again before rebooting." >&2
  exit 1
fi

omarchy-state set reboot-required
sudo rm -f "$owed_marker"
