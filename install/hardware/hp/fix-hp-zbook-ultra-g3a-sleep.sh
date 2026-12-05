# Waking from sleep on the HP ZBook Ultra G3a 16 (Ryzen AI Max+ PRO 495).

# Every resume freezes the machine for about 80 seconds, and a long sleep
# often never comes back. Powering the SSD back on runs HP's Opal drive-unlock
# SMI (BIOS Y86 01.01.07, the latest as of November 2026). The SMI handler
# has the SSD DMA into a buffer in ACPI NVS that the IOMMU doesn't map, so
# the command never completes and every core waits in SMM until the handler
# times out. The kernel logs it as an nvme IO_PAGE_FAULT at 0x49319000 on
# each resume. With the IOMMU in passthrough the buffer is reachable and
# resume takes under a second. Thunderbolt and other external devices are
# still translated. Reported to AMD and HP; drop this once a BIOS fixes it.
# The 14 inch G3a reports another product name and has not been tested.
#
# iommu.passthrough is a core kernel parameter, not a module option, so it goes
# in a GRUB drop-in, which grub-mkconfig reads after /etc/default/grub; the
# installer writes GRUB's menu after this step, and a migration runs update-grub.
if omarchy-hw-x86 && omarchy-hw-match "ZBook Ultra G3a 16"; then
  mkdir -p /etc/default/grub.d
  cat >/etc/default/grub.d/omarchy-hp-zbook-ultra-g3a.cfg <<'EOF2'
# IOMMU passthrough so resume does not freeze the HP ZBook Ultra G3a 16 (install/hardware/hp/fix-hp-zbook-ultra-g3a-sleep.sh).
GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT iommu.passthrough=1"
EOF2
fi
