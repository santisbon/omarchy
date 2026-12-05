# Expose the Elgato Cam Link 4K as a 16:9-only virtual camera.
# Browsers ask it for 640x480, which it fills by cropping, and the 4:3 frame
# then gets stretched into a 16:9 tile. The raw node is hidden from users and
# v4l2-relayd re-exposes it at 1280x720 under the same name.
#
# Omarchy builds v4l2loopback with DKMS or into its own kernel. Ubuntu publishes
# it prebuilt and signed for its kernel (linux-modules-v4l2loopback-generic), so
# it loads under Secure Boot. Ubuntu's v4l2-relayd already loads v4l2loopback at
# boot with exclusive_caps=1 (/etc/modprobe.d/v4l2-relayd.conf), and its systemd
# generator starts one relay for each file in /etc/v4l2-relayd.d.

if omarchy-hw-elgato-camlink-4k; then
  OMARCHY_PKG_DEFER=1 omarchy-pkg-add linux-modules-v4l2loopback-generic v4l2loopback-utils v4l2-relayd

  sudo install -Dm644 "$OMARCHY_PATH/default/udev/elgato-camlink-4k.rules" /etc/udev/rules.d/71-elgato-camlink-4k.rules
  sudo install -Dm644 "$OMARCHY_PATH/default/v4l2-relayd/camlink.conf" /etc/v4l2-relayd.d/camlink.conf
  sudo install -Dm644 "$OMARCHY_PATH/default/systemd/system/camlink-4k-loopback.service" /etc/systemd/system/camlink-4k-loopback.service
  sudo install -Dm644 "$OMARCHY_PATH/default/systemd/system/v4l2-relayd@camlink.service.d/camlink.conf" "/etc/systemd/system/v4l2-relayd@camlink.service.d/camlink.conf"
fi
