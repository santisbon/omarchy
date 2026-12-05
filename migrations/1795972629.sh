echo "Generate themed shutdown icon for the current theme"

[[ ! -f /var/lib/omarchy/login/shutdown.png ]] || exit 0

if [[ ! -x /usr/bin/omarchy-theme-set-shutdown-icon || ! -x /usr/bin/omarchy-theme-set-splash-icon ]]; then
  echo "Waiting for omarchy update with omarchy-theme-set-shutdown-icon"
  exit 75
fi

omarchy-theme-set-shutdown-icon
