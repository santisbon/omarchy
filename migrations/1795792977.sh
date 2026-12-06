echo "Install OpenRazer on Razer laptops so the keyboard lighting follows the theme"

# See install/hardware/razer.sh.
omarchy-hw-razer || exit 0
omarchy-pkg-present openrazer-driver-dkms && exit 0

sudo env PATH="$PATH" OMARCHY_PATH="$OMARCHY_PATH" OMARCHY_INSTALL_USER="$USER" bash -euo pipefail -c '
  source "$OMARCHY_PATH/install/hardware/razer.sh"
'

# Under Secure Boot the driver loads once its signing key is enrolled at the next restart.
if omarchy-setup-secure-boot-key --check; then
  omarchy-setup-secure-boot-key --no-restart
fi

# Only lands now if this session already holds the group; otherwise at the first theme change after a reboot.
omarchy-theme-set-keyboard-razer
