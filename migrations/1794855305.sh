echo "Let integrated AMD and Intel GPUs map all of RAM but 8 GiB, not half"

# See omarchy-apply-gpu-memory. The cap is ttm's pages_limit module option, so
# the initramfs is rebuilt to carry it and it applies from the next boot. A
# machine-wide marker, written only after the rebuild, records that this one is
# done, so a retry after a failed rebuild writes and rebuilds again and a second
# user's run does nothing.
done_marker=/var/lib/omarchy/migrations/1794855305-done
if [[ -e $done_marker ]]; then
  exit 0
fi

output=$(sudo env PATH="$PATH" omarchy-apply-gpu-memory) || exit 1
[[ -n $output ]] && echo "$output"

# No integrated GPU it covers, or 16 GB or less where the kernel's default is
# as high: nothing was written.
if [[ ! -f /etc/modprobe.d/omarchy-gpu-memory.conf ]]; then
  exit 0
fi

if ! sudo update-initramfs -u; then
  echo "The initramfs was not rebuilt. Fix the error above, then run omarchy-migrate again before rebooting." >&2
  exit 1
fi

sudo install -Dm644 /dev/null "$done_marker"
omarchy-state set reboot-required
