# Broadcom 720p FaceTime HD (PCI 14e4:1570) on Intel Macs. There is no in-tree driver, and Apple's license forbids
# redistributing the camera's firmware, so facetimehd-firmware-fetcher downloads it from Apple on the Mac itself.
#
# The driver (github.com/patjak/facetimehd) is built on the machine with DKMS (facetimehd-dkms, from the desktop's
# own apt repository). Under Secure Boot the kernel loads such a module only when it is signed with a Machine Owner
# Key, which this distro never asks for, so nothing is installed when the firmware is enforcing Secure Boot (the same
# rule as install/hardware/fix-bcm43xx.sh).

if omarchy-hw-facetimehd; then
  if mokutil --sb-state 2>/dev/null | grep -q 'SecureBoot enabled'; then
    echo "FaceTime HD camera detected, but Secure Boot is enabled: its DKMS driver would not load, so it is not installed"
  else
    echo "Detected FaceTime HD camera"

    packages=()
    omarchy-pkg-present facetimehd-dkms || packages+=(facetimehd-dkms)
    omarchy-pkg-present facetimehd-firmware-fetcher || packages+=(facetimehd-firmware-fetcher)
    (( ${#packages[@]} == 0 )) || omarchy-pkg-add "${packages[@]}"

    # An install with no network fetches on the first boot that has one.
    if omarchy-pkg-present facetimehd-firmware-fetcher; then
      sudo systemctl enable facetimehd-firmware-fetcher.service

      # An image's first boot runs this after boot queued its units, so the fetch starts now rather than at the next boot.
      if [[ ${OMARCHY_IMAGE_DEFERRED_HARDWARE:-} == "1" ]]; then
        sudo systemctl start --no-block facetimehd-firmware-fetcher.service || true
      fi
    fi

    # The driver hangs hibernation, so every hibernating sleep is guarded.
    for unit in systemd-hibernate systemd-hybrid-sleep systemd-suspend-then-hibernate; do
      sudo install -Dm644 "$OMARCHY_PATH/default/systemd/system/omarchy-facetimehd-hibernate.conf" \
        "/etc/systemd/system/$unit.service.d/omarchy-facetimehd.conf"
    done
    sudo systemctl daemon-reload
  fi
fi
