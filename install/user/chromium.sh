# Chromium is preinstalled, but by name rather than as a dependency, so the user
# can remove it from the menu; the Chromium native messaging hosts only make
# sense while Chromium is on the machine. Without this gate the two installers
# below would run against a browser that is not there.
if omarchy-cmd-missing chromium; then
  exit 0
fi

# Fresh installs mark every migration as already applied, so a Chromium that
# was put on the machine by hand gets its native messaging hosts from here.
# Without them the bundled extensions load but have nothing to talk to.
omarchy-install-chromium-copy-url
omarchy-install-chromium-ytdlp

# Its first profile starts on the system title bar, for Omarchy's titlebar when
# it floats. A lock left in the profile directory by the image build reads as a
# running browser, so the next login gets the retry.
omarchy-install-chromium-system-title-bar >/dev/null ||
  omarchy-provision-next-boot add omarchy-install-chromium-system-title-bar
