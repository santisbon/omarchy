#!/bin/bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/base-test.sh"

stub_dir=$(mktemp -d)
trap 'rm -rf "$stub_dir"' EXIT
export TEST_LOG="$stub_dir/log"

for cmd in sudo omarchy-pkg-repo-add omarchy-pkg-add omarchy-pkg-drop omarchy-pkg-repo-remove uwsm-app omarchy-restart-browser; do
  printf '#!/bin/bash\nprintf "%s %%s\\n" "$*" >>"$TEST_LOG"\n' "$cmd" >"$stub_dir/$cmd"
done
printf '#!/bin/bash\nexit 1\n' >"$stub_dir/omarchy-cmd-missing"
# No browser running: the installer restarts it quietly so the extension loads.
printf '#!/bin/bash\nexit 1\n' >"$stub_dir/omarchy-runs-browser"
chmod +x "$stub_dir"/*

chromium_file=/usr/share/chromium/extensions/aeblfdkhhhdcdjpifhhbdiojplfjncoa.json
chrome_file=/usr/share/google-chrome/extensions/aeblfdkhhhdcdjpifhhbdiojplfjncoa.json
PATH="$stub_dir:$PATH" bash "$ROOT/bin/omarchy-install-service-1password" >/dev/null
grep -qx "sudo tee $chromium_file" "$TEST_LOG" || fail "the install writes Chromium's external-extension file for 1Password" "$(cat "$TEST_LOG")"
grep -qx "sudo tee $chrome_file" "$TEST_LOG" || fail "the install writes Chrome's external-extension file for 1Password" "$(cat "$TEST_LOG")"
grep -qx "omarchy-restart-browser --quiet" "$TEST_LOG" || fail "the install restarts a browser that is not running so the extension loads" "$(cat "$TEST_LOG")"

: >"$TEST_LOG"
# The removal deletes 1Password's local data under $HOME, so it runs against a
# home of its own: the real one must never be touched.
fake_home="$stub_dir/home"
mkdir -p "$fake_home/.config/1Password" "$fake_home/.1password" "$fake_home/.config/op"
HOME="$fake_home" PATH="$stub_dir:$PATH" bash "$ROOT/bin/omarchy-remove-service-1password" >/dev/null
grep -q "^sudo rm -f .*$chromium_file" "$TEST_LOG" || fail "the removal deletes Chromium's extension file"
grep -q "^sudo rm -f .*$chrome_file" "$TEST_LOG" || fail "the removal deletes Chrome's extension file"
[[ ! -e $fake_home/.config/1Password && ! -e $fake_home/.1password && ! -e $fake_home/.config/op ]] ||
  fail "the removal deletes 1Password's local data"

pass "1Password's install and removal add and remove its Chromium extension"
