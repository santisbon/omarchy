# Install OpenRazer on Razer laptops so the keyboard lighting follows the theme.
#
# Omarchy builds the OpenRazer modules into its own kernel. Ubuntu has them only
# as openrazer-driver-dkms, which builds them on the machine with DKMS. Under
# Secure Boot the kernel loads them only once the key Ubuntu's dkms signs them
# with is enrolled; with no terminal at install time, the first login invites
# the guided enrollment (omarchy-setup-secure-boot-key). Ubuntu's driver package gives the
# plugdev group the lighting controls (its razer_mount udev helper), which the
# installer already gives the first user.

if omarchy-hw-razer; then
  echo "Razer laptop detected"
  OMARCHY_PKG_DEFER=1 omarchy-pkg-add openrazer-driver-dkms

  if [[ -n ${OMARCHY_INSTALL_USER:-} ]]; then
    usermod -aG plugdev "$OMARCHY_INSTALL_USER"
  else
    mkdir -p /var/lib/omarchy/provisioning
    grep -qxF plugdev /var/lib/omarchy/provisioning/groups 2>/dev/null || echo plugdev >>/var/lib/omarchy/provisioning/groups
  fi
fi
