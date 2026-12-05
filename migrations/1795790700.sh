echo "Protect desktop session file cache"

# Wait until the memory drop-ins have been installed.
for req in \
  /etc/systemd/system/user.slice.d/10-omarchy-memory.conf \
  /etc/systemd/system/user-.slice.d/10-omarchy-memory.conf \
  /etc/systemd/system/user@.service.d/20-omarchy-memory.conf; do
  if [[ ! -f $req ]]; then
    echo "Waiting for the omarchy-settings package that ships $req" >&2
    exit 75
  fi
done

uid=$(id -u)
system_reload_needed=0
for unit in user.slice "user-$uid.slice" "user@$uid.service"; do
  cur_low=$(systemctl show -p MemoryLow --value "$unit" 2>/dev/null || true)
  if [[ $cur_low != "805306368" ]]; then
    system_reload_needed=1
    break
  fi
done

if (( system_reload_needed == 1 )); then
  sudo systemctl daemon-reload
fi

if systemctl --user show-environment >/dev/null 2>&1; then
  cur_session_low=$(systemctl --user show -p MemoryLow --value session.slice 2>/dev/null || true)
  if [[ $cur_session_low != "805306368" ]]; then
    systemctl --user daemon-reload
  fi
fi
