# Broadcom 720p FaceTime HD (PCI 14e4:1570) on Intel Macs. There is no in-tree driver, and Apple's license forbids
# redistributing the camera's firmware, so facetimehd-firmware-fetcher downloads it from Apple on the Mac itself.
#
# The driver (github.com/patjak/facetimehd) is built on the machine with DKMS (facetimehd-dkms, from the desktop's
# own apt repository). Under Secure Boot the kernel loads it only once the key Ubuntu's dkms signs it with is
# enrolled; with no terminal at install time, the first login invites the guided enrollment
# (omarchy-setup-secure-boot-key).

if omarchy-hw-facetimehd; then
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
