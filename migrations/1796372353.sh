echo "Install intel-lpmd wake-boost sleep hook on laptops with LP-E core confinement"

# Omarchy copies the hook into /usr/lib/systemd/system-sleep here. The desktop's
# config package ships it there instead, and the hook checks the CPU model and
# intel_lpmd itself, so there is nothing to install.
exit 0
