# Install the LV2 plugins that shipped speaker tunings need.
#
# Every tuning ends in a lookahead limiter, which is an LV2 plugin. Without it
# the filter-chain graph fails to instantiate and the tuning sink silently never
# appears, so the package is a hard requirement wherever a tuning applies. It is
# only pulled in on machines that have one.

# The installer's hardware setup runs as root without HOME, which omarchy-audio-tuning reads
# under set -u; match needs no user files.
if HOME=${HOME:-/root} omarchy-audio-tuning match >/dev/null; then
  OMARCHY_PKG_DEFER=1 omarchy-pkg-add lsp-plugins-lv2
fi
