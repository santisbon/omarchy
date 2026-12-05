# Install OpenRazer on Razer laptops so the keyboard lighting follows the theme.
#
# Omarchy builds the OpenRazer modules into its own kernel. Ubuntu has them only
# as openrazer-driver-dkms, which builds them on the machine with DKMS. Under
# Secure Boot the kernel loads such a module only when it is signed with a
# Machine Owner Key, which this distro never asks for, so the driver is
# installed only when the firmware is not enforcing Secure Boot (the same rule
# as install/hardware/fix-bcm43xx.sh). Ubuntu's driver package gives the
# plugdev group the lighting controls (its razer_mount udev helper), which the
# installer already gives the first user.

if omarchy-hw-razer; then
  if mokutil --sb-state 2>/dev/null | grep -q 'SecureBoot enabled'; then
    echo "Razer laptop detected, but Secure Boot is enabled: OpenRazer's DKMS driver would not load, so it is not installed"
  else
    echo "Razer laptop detected"
    OMARCHY_PKG_DEFER=1 omarchy-pkg-add openrazer-driver-dkms

    if [[ -n ${OMARCHY_INSTALL_USER:-} ]]; then
      usermod -aG plugdev "$OMARCHY_INSTALL_USER"
    else
      mkdir -p /var/lib/omarchy/provisioning
      grep -qxF plugdev /var/lib/omarchy/provisioning/groups 2>/dev/null || echo plugdev >>/var/lib/omarchy/provisioning/groups
    fi
  fi
fi
