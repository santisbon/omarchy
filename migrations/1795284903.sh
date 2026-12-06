echo "Install the FaceTime HD camera driver on Intel Macs that have one"

# Fresh installs get this from install/hardware/apple/fix-facetimehd.sh.
# Existing Macs only pick it up on update via this migration.
if omarchy-hw-facetimehd; then
  packages=()
  source "$OMARCHY_PATH/install/hardware/apple/fix-facetimehd.sh"

  # The module only loads at boot, so the camera stays missing until then.
  (( ${#packages[@]} == 0 )) || omarchy-state set reboot-required

  # Under Secure Boot the driver loads once its signing key is enrolled at that restart.
  if omarchy-setup-secure-boot-key --check; then
    omarchy-setup-secure-boot-key --no-restart
  fi

  # The leaf only enables the fetch for the next boot; on a running system it can start now.
  if omarchy-pkg-present facetimehd-firmware-fetcher; then
    sudo systemctl start --no-block facetimehd-firmware-fetcher.service
  fi
fi
