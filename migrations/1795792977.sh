echo "Install OpenRazer on Razer laptops so the keyboard lighting follows the theme"

# See install/hardware/razer.sh, which installs nothing under Secure Boot.
omarchy-hw-razer || exit 0
omarchy-pkg-present openrazer-driver-dkms && exit 0

sudo env PATH="$PATH" OMARCHY_PATH="$OMARCHY_PATH" OMARCHY_INSTALL_USER="$USER" bash -euo pipefail -c '
  source "$OMARCHY_PATH/install/hardware/razer.sh"
'

# Only lands now if this session already holds the group; otherwise at the first theme change after a reboot.
omarchy-theme-set-keyboard-razer
