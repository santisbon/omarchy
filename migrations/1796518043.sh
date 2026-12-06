echo "Install the BCM4360 Wi-Fi driver on Macs that have one"

# Fresh installs get this from install/hardware/fix-bcm43xx.sh. Existing Macs whose firmware
# enforces Secure Boot were skipped before the guided key enrollment, so they pick it up here.
if [[ $(cat /sys/class/dmi/id/sys_vendor 2>/dev/null) == Apple* ]] && lspci -nn | grep -q "14e4:43a0" &&
  omarchy-pkg-missing broadcom-sta-dkms; then
  omarchy-pkg-add broadcom-sta-dkms
  omarchy-state set reboot-required

  # Under Secure Boot the driver loads once its signing key is enrolled at the next restart.
  if omarchy-setup-secure-boot-key --check; then
    omarchy-setup-secure-boot-key --no-restart
  fi
fi
