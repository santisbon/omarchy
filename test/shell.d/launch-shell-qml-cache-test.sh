#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

# The launcher's cache check, taken from it alone: the rest of the launcher
# starts Quickshell.
eval "$(sed -n '/^clear_stale_qml_cache() {$/,/^}$/p' "$ROOT/bin/omarchy-launch-shell")"
declare -F clear_stale_qml_cache >/dev/null || fail "omarchy-launch-shell defines clear_stale_qml_cache"

export HOME=$test_tmp/home
export OMARCHY_PATH=$test_tmp/share
mkdir -p "$OMARCHY_PATH"
cache=$HOME/.cache/quickshell
stamp=$cache/omarchy-version

fill_cache() {
  mkdir -p "$cache/qmlcache"
  touch "$cache/qmlcache/Shell.qmlc"
}

# No stamp yet: the cache predates the check, so it goes once and the stamp is written.
printf '4.6.0+git1\n' >"$OMARCHY_PATH/version"
fill_cache
clear_stale_qml_cache
[[ ! -e $cache/qmlcache ]] || fail "a cache without a stamp is cleared"
[[ $(<"$stamp") == "4.6.0+git1" ]] || fail "the stamp records the installed version" "$(cat "$stamp" 2>/dev/null)"
pass "a cache without a stamp is cleared once and stamped"

# Same version: the cache stays.
fill_cache
clear_stale_qml_cache
[[ -e $cache/qmlcache/Shell.qmlc ]] || fail "the cache stays while the version is unchanged"
pass "the cache stays while the installed version is unchanged"

# New version: the cache goes and the stamp follows.
printf '4.6.0+git2\n' >"$OMARCHY_PATH/version"
clear_stale_qml_cache
[[ ! -e $cache/qmlcache ]] || fail "a version change clears the cache"
[[ $(<"$stamp") == "4.6.0+git2" ]] || fail "the stamp follows the new version"
pass "a version change clears the cache and updates the stamp"

# XDG_CACHE_HOME is honored.
export XDG_CACHE_HOME=$test_tmp/xdg-cache
mkdir -p "$XDG_CACHE_HOME/quickshell/qmlcache"
printf '4.6.0+git3\n' >"$OMARCHY_PATH/version"
clear_stale_qml_cache
[[ ! -e $XDG_CACHE_HOME/quickshell/qmlcache ]] || fail "XDG_CACHE_HOME's cache is the one cleared"
[[ -e $XDG_CACHE_HOME/quickshell/omarchy-version ]] || fail "the stamp lives in XDG_CACHE_HOME"
unset XDG_CACHE_HOME
pass "the cache under XDG_CACHE_HOME is the one checked"

# No version file: nothing is touched.
rm -f "$OMARCHY_PATH/version"
fill_cache
clear_stale_qml_cache
[[ -e $cache/qmlcache/Shell.qmlc ]] || fail "without a version file the cache is left alone"
pass "without a version file the cache is left alone"
